local RSGCore = exports['rsg-core']:GetCoreObject()

-- lastDone[citizenid][choreKey] = os.time()
local lastDone = {}
local pendingRewards = {}

local function AddPending(cid, amount)
  if amount <= 0 then return end
  pendingRewards[cid] = (pendingRewards[cid] or 0) + amount
end

local function TakePending(cid)
  local amt = pendingRewards[cid] or 0
  pendingRewards[cid] = 0
  return amt
end

local function Now() return os.time() end

local function GetCID(src)
  local Player = RSGCore.Functions.GetPlayer(src)
  if not Player then return nil end
  return Player.PlayerData.citizenid
end

RegisterNetEvent('strawberry_chores:server:requestStart', function(choreKey)
  local src = source
  local cid = GetCID(src)
  if not cid then return end

  local chore = Config.Chores[choreKey]
  if not chore then
    TriggerClientEvent('ox_lib:notify', src, { title='Chores', description='Invalid chore.', type='error' })
    return
  end

  -- Check town limit: only 2 towns per hour
  local now = Now()
  local recentTowns = {}
  for ck, time in pairs(lastDone[cid] or {}) do
    if now - time < 3600 then
      local ch = Config.Chores[ck]
      if ch and ch.town then
        recentTowns[ch.town] = true
      end
    end
  end
  local townCount = 0
  for _ in pairs(recentTowns) do townCount = townCount + 1 end
  if townCount >= 2 and not recentTowns[chore.town] then
    TriggerClientEvent('ox_lib:notify', src, { title='Chores', description='You can only do chores in 2 towns per hour.', type='error' })
    return
  end

  lastDone[cid] = lastDone[cid] or {}
  local last = lastDone[cid][choreKey] or 0
  local elapsed = Now() - last

  if elapsed < (chore.cooldownSeconds or 3600) then
    local remaining = (chore.cooldownSeconds or 3600) - elapsed
    TriggerClientEvent('ox_lib:notify', src, {
      title='Chores',
      description=('You already did that job. Come back in %d minutes.'):format(math.ceil(remaining / 60)),
      type='error'
    })
    return
  end

  TriggerClientEvent('strawberry_chores:client:startChore', src, choreKey)
end)

  RegisterNetEvent('strawberry_chores:server:complete', function(choreKey)
  local src = source
  local cid = GetCID(src)
  if not cid then return end

  local chore = Config.Chores[choreKey]
  if not chore then return end

  lastDone[cid] = lastDone[cid] or {}
  lastDone[cid][choreKey] = Now()

  local Player = RSGCore.Functions.GetPlayer(src)
  if not Player then return end

  local reward = (chore.payout.min and math.random(chore.payout.min, chore.payout.max)) or chore.payout or 0
  AddPending(cid, reward)

  TriggerClientEvent('ox_lib:notify', src, {
    title='Chore Complete',
    description=('Job done. Return to the chore boss to collect $%d.'):format(reward),
    type='inform'
  })
end)

RegisterNetEvent('strawberry_chores:server:collectPay', function()
  local src = source
  local cid = GetCID(src)
  if not cid then return end

  local amount = TakePending(cid)
  if amount <= 0 then
    TriggerClientEvent('ox_lib:notify', src, {
      title='Chores',
      description='No pending payment.',
      type='error'
    })
    return
  end

  local Player = RSGCore.Functions.GetPlayer(src)
  if not Player then return end

  Player.Functions.AddMoney('cash', amount, 'strawberry-chore-payout')

  TriggerClientEvent('ox_lib:notify', src, {
    title='Payment Collected',
    description=('You received $%d.'):format(amount),
    type='success'
  })
end)