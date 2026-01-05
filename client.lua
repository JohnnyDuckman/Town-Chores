local RSGCore = exports['rsg-core']:GetCoreObject()

local chorePed = {}
local activeProp = nil
local Active = { running = false, key = nil, allowed = {}, totalAllowed = 0 }
local completed = {}
local stepBlips = {}
local npcBlips = {}
local zonesBuilt = false
local spawnedNpcs = {}

-- Map and Blip APIs for GPS routes
MapAPI = {}

function MapAPI.setFOW(toggle)
    SetMinimapHideFow(toggle)
end

function MapAPI.DisplayRadar(toggle)
    DisplayRadar(toggle)
end

function MapAPI.StartGps(start, finish)
    StartGpsMultiRoute(6, true, true)
    AddPointToGpsMultiRoute(start.x, start.y, start.z)
    AddPointToGpsMultiRoute(finish.x, finish.y, finish.z)
    SetGpsMultiRouteRender(true)
end

function MapAPI.StopGps()
    ClearGpsMultiRoute()
end

BlipAPI = {}

function BlipAPI:SetBlip(name, sprite, scale, x, y, z, blipVector)
    local BlipClass = {}

    if not blipVector then
        BlipClass.rawblip = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, vector3(x, y, z))
        BlipClass.x = x
        BlipClass.y = y
        BlipClass.z = z
    else
        BlipClass.rawblip = Citizen.InvokeNative(0x554D9D53F696D002, 1664425300, blipVector)
        BlipClass.vector3 = blipVector
    end

    if type(sprite) == "string" then
        sprite = joaat(sprite)
    end
    SetBlipSprite(BlipClass.rawblip, sprite, true)
    SetBlipScale(BlipClass.rawblip, scale)
    Citizen.InvokeNative(0x9CB1A1623062F402, BlipClass.rawblip, name)

    function BlipClass:Get()
        return self.rawblip
    end

    function BlipClass:Remove()
        RemoveBlip(self.rawblip)
        self.rawblip = nil
    end

    return BlipClass
end

function BlipAPI:AddBlipModifier(blip, modifier)
    local ModifierClass = {}

    function ModifierClass:ApplyModifier()
        if blip and modifier then
            -- Ensure the modifier is in the correct format
            if type(modifier) == "string" then
                modifier = joaat(modifier)
            end
            -- Add the modifier to the blip
            Citizen.InvokeNative(0x662D364ABF16DE2F, blip:Get(), modifier)
        end
    end
end

local function dbg(... ) if Config.Debug then print('[StrawberryChores]', ...) end end

-- Model loader
local function LoadModel(model)
  local hash = type(model) == 'number' and model or joaat(model)
  dbg('Loading model', model, hash)
  RequestModel(hash)
  local timeout = GetGameTimer() + 10000
  while not HasModelLoaded(hash) do
    Wait(50)
    if GetGameTimer() > timeout then return nil end
  end
  return hash
end

local function DeleteActiveProp()
  if activeProp and DoesEntityExist(activeProp) then
    DeleteEntity(activeProp)
  end
  activeProp = nil
end

local function AttachProp(ped, coords, propModel, chore)
  local propHash = joaat(propModel)
  RequestModel(propHash)
  local timeout = GetGameTimer() + 8000
  while not HasModelLoaded(propHash) do
    Wait(50)
    if GetGameTimer() > timeout then return end
  end

  local pedCoords = GetEntityCoords(ped)
  local obj = CreateObject(propHash, pedCoords.x, pedCoords.y, pedCoords.z, true, true, false, false, true)
  if not DoesEntityExist(obj) then return end

  local bone = GetEntityBoneIndexByName(ped, chore.attachBone or 'SKEL_R_HAND')
  local offset = chore.attachOffset or {x = 0.1, y = 0.02, z = -0.05}
  local rotation = chore.attachRotation or {x = -90.0, y = 0.0, z = 90.0}

  if propModel == 'p_waterbucket01x' then
    -- Carry bucket in right hand, stable
    bone = GetEntityBoneIndexByName(ped, 'SKEL_R_HAND')
    AttachEntityToEntity(obj, ped, bone, 0.1, 0.0, 0.02, 180.0, -100.0, 0.0, false, true, true, false, 2, true, false, false)
  else
    AttachEntityToEntity(obj, ped, bone, offset.x, offset.y, offset.z, rotation.x, rotation.y, rotation.z, true, true, false, true, 1, true)
  end
  activeProp = obj
end

-- Soft-snap a coordinate to ground to avoid floating/falling when starting anims
local function SnapToGround(coords)
  local probeZ = coords.z + 1.0
  local found, groundZ = GetGroundZAndNormalFor_3dCoord(coords.x, coords.y, probeZ, 0.0)
  if not found then
    probeZ = coords.z + 10.0
    found, groundZ = GetGroundZAndNormalFor_3dCoord(coords.x, coords.y, probeZ, 0.0)
  end
  if found then
    return vector3(coords.x, coords.y, groundZ + 0.02)
  end
  return coords
end

-- Try multiple dict/clip pairs until one plays
local function TryPlayAnimVariants(ped, variants)
  for _, v in ipairs(variants) do
    if v.dict and v.clip then
      RequestAnimDict(v.dict)
      local timeout = GetGameTimer() + 8000
      while not HasAnimDictLoaded(v.dict) do
        Wait(50)
        if GetGameTimer() > timeout then break end
      end
      if HasAnimDictLoaded(v.dict) then
        TaskPlayAnim(ped, v.dict, v.clip, 4.0, -4.0, -1, v.flag or 1, 0.0, false, 0, false, 0, false)
        Wait(200)
        if IsEntityPlayingAnim(ped, v.dict, v.clip, 3) then
          dbg('Anim playing', v.dict, v.clip, 'flag', v.flag or 1)
          return true
        end
      end
    end
  end
  return false
end

-- -------------------- BLIPS --------------------
local function ClearStepBlips()
  for _, b in pairs(stepBlips) do
    if DoesBlipExist(b) then RemoveBlip(b) end
  end
  stepBlips = {}
  MapAPI.StopGps()
end

local function NextPendingIndex(chore)
  for i, loc in ipairs(chore.locations) do
    if Active.allowed[i] and not completed[i] then
      return i, loc
    end
  end
  return nil, nil
end

local function CreateStepBlips(chore)
  if not Config.Visuals.enableStepBlips then return end
  ClearStepBlips()

  local idx, loc = NextPendingIndex(chore)
  if not idx or not loc then
    MapAPI.StopGps()
    return
  end

  local label = ('%s %d/%d'):format(chore.label, idx, #chore.locations)

  local sprite = Config.Visuals.blipSprite
  if string.find(Active.key, 'saint_denis') or string.find(Active.key, 'annsburg') then
    sprite = 3077969003 -- blip_mission
  end

  local blip = Citizen.InvokeNative(0x554D9D53F696D002, sprite, loc.coords.x, loc.coords.y, loc.coords.z)
  Citizen.InvokeNative(0x9CB1A1623062F402, blip, label)
  Citizen.InvokeNative(0xD38744167B2FA257, blip, Config.Visuals.blipScale or 0.8)
  Citizen.InvokeNative(0xBE8BE4FEED5B9B2, blip, false) -- SetBlipAsShortRange false
  if Active.key == 'window_cleaning' or Active.key == 'rhodes_window_cleaning' then
    Citizen.InvokeNative(0x03D7FB09E75D6B7E, blip, 0) -- SetBlipColour white
  elseif string.find(Active.key, 'saint_denis') then
    Citizen.InvokeNative(0x03D7FB09E75D6B7E, blip, 1) -- SetBlipColour red
  elseif string.find(Active.key, 'annsburg') then
    Citizen.InvokeNative(0x03D7FB09E75D6B7E, blip, 2) -- SetBlipColour blue
  end

  stepBlips[idx] = blip
  dbg('Step blip created for', chore.label, 'step', idx)

  -- Start GPS route to the next location
  local ped = PlayerPedId()
  local pcoords = GetEntityCoords(ped)
  MapAPI.StartGps(pcoords, vector3(loc.coords.x, loc.coords.y, loc.coords.z))
end

local function RemoveStepBlip(i)
  if stepBlips[i] and DoesBlipExist(stepBlips[i]) then
    RemoveBlip(stepBlips[i])
    stepBlips[i] = nil
  end
end


-- -------------------- WORLD MARKERS (OPTIONAL) --------------------
CreateThread(function()
  while true do
    Wait(0)

    if not Config.Visuals.enableWorldMarker then goto continue end
    if not Active.running or not Active.key then goto continue end

    local chore = Config.Chores[Active.key]
    if not chore then goto continue end

    local ped = PlayerPedId()
    local pcoords = GetEntityCoords(ped)

    local nextIdx, nextLoc = NextPendingIndex(chore)
    if nextIdx and nextLoc then
      local dist = #(pcoords - vector3(nextLoc.coords.x, nextLoc.coords.y, nextLoc.coords.z))
      if dist <= (Config.Visuals.markerDrawDistance or 45.0) then
        local s = Config.Visuals.markerScale or vector3(0.7, 0.7, 0.7)
          DrawMarker(
            Config.Visuals.markerType,
            nextLoc.coords.x, nextLoc.coords.y, nextLoc.coords.z + (Config.Visuals.markerZOffset or 0.15),
            0.0, 0.0, 0.0,
            0.0, 0.0, 0.0,
            s.x, s.y, s.z,
            255, 255, 255, 120,
            false, false, 2, false, false, false
          )
      end
    end

    ::continue::
  end
end)

-- -------------------- CHORE FLOW --------------------
local function ResetCompleted(chore)
  completed = {}
  for i = 1, #chore.locations do completed[i] = false end
end

local function IsAllDone(chore)
  local done = 0
  for i = 1, #chore.locations do
    if Active.allowed[i] and completed[i] then done = done + 1 end
  end
  return done >= (Active.totalAllowed or 0)
end

local function DoScenarioStep(chore, index)
  if not Active.allowed[index] then
    lib.notify({ title = 'Chores', description = 'That spot is not assigned this run.', type = 'error' })
    return
  end
  if completed[index] then
    lib.notify({ title = chore.label, description = 'Already done.', type = 'inform' })
    return
  end

  if chore.ordered then
    local firstIncomplete = nil
    for i = 1, #chore.locations do
      if Active.allowed[i] and not completed[i] then
        firstIncomplete = i
        break
      end
    end
    if firstIncomplete and index ~= firstIncomplete then
      lib.notify({ title = chore.label, description = 'Do the steps in order.', type = 'error' })
      return
    end
  end

  local loc = chore.locations[index]
  local stepLabel = loc.stepLabel or chore.stepLabel or 'Working'
  local ground = SnapToGround(loc.coords)
  local ped = PlayerPedId()

  -- Move/align player to exact spot and heading (no vertical drop)
  SetEntityCoordsNoOffset(ped, ground.x, ground.y, ground.z, false, false, false)
  PlaceEntityOnGroundProperly(ped)
  SetEntityHeading(ped, loc.heading)
  ClearPedTasksImmediately(ped)
  Wait(100)

  DeleteActiveProp()

  local stepSucceeded = false

  local playedAnim = false

  if chore.anim then
    local variants = {
      chore.anim,
      { dict = chore.anim.dict and (chore.anim.dict .. '@base') or nil, clip = chore.anim.clip, flag = 1 },
    }

    playedAnim = TryPlayAnimVariants(ped, variants)
  end

  if not playedAnim then
    -- Special handling for raking chores
    if Active.key == 'blackwater_hoeing' then
      TaskStartScenarioInPlace(ped, joaat("WORLD_HUMAN_FARMER_RAKE"), -1, true, false, false, false)
      playedAnim = true
    else
      -- Try chore-specific scenarios (supports chore.scenarioList fallback)
      local scenarioList = chore.scenarioList or {
        chore.scenario or 'WORLD_HUMAN_BROOM',
        'WORLD_HUMAN_SWEEP',
        'WORLD_HUMAN_BROOM_WORKING'
      }

      for _, name in ipairs(scenarioList) do
        local shash = joaat(name)
        TaskStartScenarioAtPosition(
          ped, shash,
          ground.x, ground.y, ground.z,
          loc.heading,
          -1, false, true
        )
        Wait(300)
        if IsPedUsingAnyScenario(ped) then
          playedAnim = true
          break
        end
        TaskStartScenarioInPlace(ped, shash, -1, true, false, false, false)
        Wait(300)
        if IsPedUsingAnyScenario(ped) then
          playedAnim = true
          break
        end
        ClearPedTasksImmediately(ped)
      end
    end
  end

  if loc.prop then
    AttachProp(ped, ground, loc.prop)
  elseif chore.prop then
    AttachProp(ped, ground, chore.prop)
  end

  local ok = lib.progressCircle({
    duration = chore.stepDurationMs or 8000,
    position = 'bottom',
    canCancel = false,
    disable = { move = true, car = true, combat = true },
    label = ('%s (%d/%d)...'):format(stepLabel, index, #chore.locations),
  })

  ClearPedTasksImmediately(ped)
  DeleteActiveProp()

  if not ok then
    lib.notify({ title = chore.label, description = 'You stopped early.', type = 'error' })
    return
  end

  stepSucceeded = true

  if not stepSucceeded then
    return
  end

  completed[index] = true
  RemoveStepBlip(index)

  if Active.key == 'Armadillo_hay_unload' then
    if index % 2 == 1 then
      AttachProp(ped, ground, chore.carryProp, chore)
    else
      DeleteActiveProp()
    end
  elseif not IsAllDone(chore) and chore.carryProp then
    AttachProp(ped, ground, chore.carryProp, chore)
  end

  if Active.key ~= 'Armadillo_hay_unload' then
    lib.notify({ title = chore.label, description = ('Step %d of %d complete. '):format(index, #chore.locations), type = 'success' })
  end

  -- Refresh blip to the next pending step
  CreateStepBlips(chore)

  if IsAllDone(chore) then
    local doneKey = Active.key
    Active.running = false
    Active.key = nil
    ClearStepBlips()
    DeleteActiveProp()
    TriggerServerEvent('strawberry_chores:server:complete', doneKey)
    MapAPI.StopGps() -- Ensure GPS is stopped
  end
end

-- Build zones for all chores once. 
local function BuildAllChoreZones()
  if zonesBuilt then return end
  zonesBuilt = true

  for choreKey, chore in pairs(Config.Chores) do
    for i, loc in ipairs(chore.locations) do
      exports.ox_target:addSphereZone({
        coords = loc.coords,
        radius = 1.25,
        debug = Config.Debug,
        options = {
          {
            name = ('strawberry_chore_%s_%d'):format(choreKey, i),
            label = loc.stepLabel or chore.stepLabel or 'Do Task',
            icon = chore.icon or 'fa-solid fa-hand',
            distance = 1.5,
            onSelect = function()
              if not Active.running or Active.key ~= choreKey then
                lib.notify({ title = 'Chores', description = 'You are not assigned to this chore.', type = 'error' })
                return
              end
              if not Active.allowed[i] then
                lib.notify({ title = 'Chores', description = 'That spot is not assigned this run.', type = 'error' })
                return
              end
              DoScenarioStep(chore, i)
            end
          }
        }
      })
    end
  end

  dbg('Chore zones built.')
end

-- -------------------- NPC + MENU --------------------
local function OpenChoreMenu(npcIndex)
  local npc = Config.NPC[npcIndex]
  local town = npc.town or 'Town'
  local opts = {}

  for choreKey, chore in pairs(Config.Chores) do
    if not chore.town or chore.town == town then
      opts[#opts+1] = {
        title = chore.label,
        description = ('$%d-%d • %d steps • cooldown %d min\n%s'):format(
          chore.payout.min or 0,
          chore.payout.max or 0,
          #chore.locations,
          math.floor((chore.cooldownSeconds or 3600) / 60),
          chore.description or ''
        ),
        icon = chore.icon or 'fa-solid fa-list-check',
        onSelect = function()
          if Active.running then
            lib.notify({ title='Chores', description='Finish your current chore first.', type='error' })
            return
          end
          TriggerServerEvent('strawberry_chores:server:requestStart', choreKey)
        end
      }
    end
  end

  lib.registerContext({
    id = 'strawberry_chores_menu',
    title = npc.name .. "'s Chore List",
    options = opts
  })

  lib.showContext('strawberry_chores_menu')
end

local function spawnNpc(modelName, coords, heading)
    local model = joaat(modelName)
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(0) end

    -- Wait for collision around spawn (prevents hover)
    RequestCollisionAtCoord(coords.x, coords.y, coords.z)
    local t = GetGameTimer() + 3000
    while not HasCollisionLoadedAroundEntity(PlayerPedId()) and GetGameTimer() < t do
        Wait(0)
    end

    -- Find ground Z
    -- local found, groundZ = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z + 5.0, false)
    -- local z = found and (groundZ + 2.0) or coords.z
    -- local z = coords.z + 1.8
    local z = coords.z

    local ped = Citizen.InvokeNative(0xD49F9B0955C367DE, model, coords.x, coords.y, z, heading, true, false, false, false)
    SetModelAsNoLongerNeeded(model)

    -- Put it on the ground and unstick it
    -- PlaceEntityOnGroundProperly(ped)
    SetEntityCoordsNoOffset(ped, coords.x, coords.y, z, false, false, false)

    -- Now freeze
    FreezeEntityPosition(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)

    return ped
end

local function ensureNpc(i, npc)
    if spawnedNpcs[i] and DoesEntityExist(spawnedNpcs[i]) then
        return spawnedNpcs[i]
    end

    local ped = spawnNpc(npc.model, vector3(npc.coords.x, npc.coords.y, npc.coords.z), npc.heading)

    -- Lock appearance
    SetPedCanRagdoll(ped, false)
    SetEntityInvincible(ped, true)

    -- Important: stop ambient outfit/behavior swaps
    SetPedConfigFlag(ped, 305, true) -- prevents some ambient changes on many builds
    SetPedConfigFlag(ped, 130, true)

    -- Set ped name
    Citizen.InvokeNative(0x6F43C351, ped, npc.name)
    -- Apply default outfit (many RDR2 peds are invisible without this)
    Citizen.InvokeNative(0x283978A15512B2FE, ped, false)
    -- Increase culling radius if native exists
    if SetEntityDistanceCullingRadius then
      SetEntityDistanceCullingRadius(ped, 10000.0)
    end
    SetEntityLodDist(ped, 10000)

    SetEntityAsMissionEntity(ped, false, false)
    SetEntityVisible(ped, true)
    SetEntityAlpha(ped, 255, false)

    TaskStartScenarioInPlace(ped, joaat('WORLD_HUMAN_STAND_WAITING'), -1, true, false, false, false)

    exports.ox_target:addLocalEntity(ped, {
      {
        name = 'strawberry_chores_open',
        label = 'Ask for Work',
        icon = 'fa-solid fa-list-check',
        distance = 2.0,
        onSelect = function() OpenChoreMenu(i) end
      },
      {
        name = 'strawberry_chores_collect',
        label = 'Collect Payment',
        icon = 'fa-solid fa-sack-dollar',
        distance = 2.0,
        onSelect = function()
          TriggerServerEvent('strawberry_chores:server:collectPay')
        end
      }
    })

    -- Store the ped
    spawnedNpcs[i] = ped
    table.insert(chorePed, ped)

    -- Add map blip for the NPC
    local blip = Citizen.InvokeNative(0x554D9D53F696D002, 3077969003, npc.coords.x, npc.coords.y, npc.coords.z) -- blip_mission
    Citizen.InvokeNative(0x9CB1A1623062F402, blip, npc.name)
    Citizen.InvokeNative(0xD38744167B2FA257, blip, 1.0)
    Citizen.InvokeNative(0xBE8BE4FEED5B9B2, blip, false) -- SetBlipAsShortRange false
    table.insert(npcBlips, blip)

    return ped
end

local function SpawnChoreNPC()
  for i, npc in ipairs(Config.NPC) do
    ensureNpc(i, npc)
  end
end

-- -------------------- EVENTS --------------------
RegisterNetEvent('strawberry_chores:client:startChore', function(choreKey)
  local chore = Config.Chores[choreKey]
  if not chore then return end

  dbg('StartChore event', choreKey)

  Active.running = true
  Active.key = choreKey

  Active.allowed = {}
  local total = #chore.locations
  if chore.ordered then
    for i = 1, total do Active.allowed[i] = true end
    Active.totalAllowed = total
    dbg('Ordered chore, all steps required', total)
  elseif chore.random then
    local minRand = chore.minRandom or 3
    local maxRand = chore.maxRandom or math.min(5, total)
    local want = math.random(minRand, maxRand)
    local indices = {}
    for i = 1, total do indices[i] = i end
    for i = total, 2, -1 do
      local j = math.random(1, i)
      indices[i], indices[j] = indices[j], indices[i]
    end
    for i = 1, want do
      Active.allowed[indices[i]] = true
    end
    Active.totalAllowed = want
    dbg('Random chore, selected steps', want, 'of', total)
  else
    for i = 1, total do Active.allowed[i] = true end
    Active.totalAllowed = total
    dbg('Unordered chore, all steps required', total)
  end

  ResetCompleted(chore)
  CreateStepBlips(chore)

  if chore.carryProp and not chore.attachAfterFirstStep then
    AttachProp(PlayerPedId(), GetEntityCoords(PlayerPedId()), chore.carryProp, chore)
  end

  lib.notify({
    title = 'Chore Assigned',
    description = ('%s\nFollow the blips/markers and complete all steps. '):format(chore.label),
    type = 'inform'
  })
end)

-- -------------------- STARTUP/CLEANUP --------------------
CreateThread(function()
  Wait(1500)
  SpawnChoreNPC()
  BuildAllChoreZones()
end)

AddEventHandler('onResourceStop', function(res)
  if res ~= GetCurrentResourceName() then return end
  ClearStepBlips()
  for _, ped in ipairs(chorePed) do
    if DoesEntityExist(ped) then DeleteEntity(ped) end
  end
  for _, b in ipairs(npcBlips) do
    if DoesBlipExist(b) then RemoveBlip(b) end
  end
  DeleteActiveProp()
end)