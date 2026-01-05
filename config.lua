Config = {}

Config.Debug = false

Config.NPC = {
  {
  model = 'a_f_m_armtownfolk_01',
  hash = -1739261178, -- joaat('a_f_m_armtownfolk_01')
  coords = {x = -1775.92, y = -399.71, z = 156.46},
  heading = 276.33,
  town = 'Strawberry',
  name = 'Eleanor'
  },
  {
  model = 'a_f_m_armtownfolk_01',
  hash = -1739261178, -- joaat('a_f_m_armtownfolk_01')
  coords = {x = -813.46, y = -1328.44, z = 43.67},
  heading = 171.92,
  town = 'Blackwater',
  name = 'Margaret'
  },
  {
  model = 'a_f_m_armtownfolk_01',
  hash = -1739261178, -- joaat('a_f_m_armtownfolk_01')
  coords = {x = -305.03, y = 781.16, z = 118.76},
  heading = 2.06,
  town = 'Valentine',
  name = 'Clara'
  },
  {
  model = 'a_f_m_armtownfolk_01',
  hash = -1739261178, -- joaat('a_f_m_armtownfolk_01')
  coords = {x = 1337.34, y = -1299.59, z = 76.59},
  heading = 113.10,
  town = 'Rhodes',
  name = 'Beatrice'
  },
  {
  model = 'a_f_m_armtownfolk_01',
  hash = -1739261178, -- joaat('a_f_m_armtownfolk_01')
  coords = {x = 2751.94, y = -1386.13, z = 46.24},
  heading = 28.96,
  town = 'Saint Denis',
  name = 'Lillian'
  },
  {
  model = 'a_f_m_armtownfolk_01',
  hash = -1739261178, -- joaat('a_f_m_armtownfolk_01')
  coords = {x = 2969.69, y = 537.82, z = 43.53},
  heading = 76.49,
  town = 'Vanhorn',
  name = 'Agnes'
  },
  {
  model = 'a_f_m_armtownfolk_01',
  hash = -1739261178, -- joaat('a_f_m_armtownfolk_01')
  coords = {x = 2945.54, y = 1336.27, z = 44.11},
  heading = 63.74,
  town = 'Annsburg',
  name = 'Josephine'
  },
  {
  model = 'a_f_m_armtownfolk_01',
  hash = -1739261178, -- joaat('a_f_m_armtownfolk_01')
  coords = {x = -3657.52, y = -2600.42, z = -13.29},
  heading = 190.56,
  town = 'Armadillo',
  name = 'Edith'
  }
}

-- Guidance visuals
Config.Visuals = {
  -- Map blips for each step
  enableStepBlips = true,
  blipSprite = -839061276,  -- blip_mission_lower
  blipScale  = 0.8,

  -- Optional world marker/ring (best-effort on RedM; can toggle off)
  enableWorldMarker = true,
  markerDrawDistance = 45.0,
  markerType = 0x94FDAE17, -- ring-like on many builds (toggle off if ugly)
  markerScale = {x = 0.7, y = 0.7, z = 0.7},
  markerZOffset = 0.15,
}

-- Add chores here
Config.Chores = {
  sweeping = {
    label = 'Sweeping (Town Chore)',
    description = 'Sweep 3 spots around Strawberry.  Tedious, honest pay.',
    icon = 'fa-solid fa-broom',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Sweep Here',
    scenario = 'WORLD_HUMAN_BROOM_WORKING',
    scenarioList = {'WORLD_HUMAN_BROOM_WORKING'},
    stepDurationMs = 9000,

    town = 'Strawberry',

    locations = {
      { coords = {x = -1765.75, y = -388.79, z = 156.60}, heading = 60.73 },
      { coords = {x = -1808.59, y = -370.06, z = 161.62}, heading = 180.0 },
      { coords = {x = -1808.13, y = -426.02, z = 157.55}, heading = 90.0 },
   -- added extra location
   -- added extra location
    }
  },
  window_cleaning= {
    label = 'Clean Windows',
    description = 'Clean windows for the town.',
    icon = 'fa-solid fa-spray-can',

    anim = { dict = 'amb_work@world_human_bartender@pre_service@male_a@trans', clip = 'a_trans_over_a_return_glass' },

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Clean Window',
    scenario = 'WORLD_HUMAN_BARTENDER', -- fallback if anim fails
    stepDurationMs = 10000,

    town = 'Strawberry',

    locations = {
      { coords = {x = -1807.34, y = -353.19, z = 163.15}, heading = 72.90 },
      { coords = {x = -1808.58, y = -366.94, z = 161.84}, heading = 93.55 },
      { coords = {x = -1797.11, y = -383.84, z = 159.26}, heading = 244.56 },
      { coords = {x = -1780.43, y = -372.86, z = 158.91}, heading = 351.41 },
      { coords = {x = -1764.27, y = -387.89, z = 156.72}, heading = 335.54 },
    }
  },

  Armadillo_sweeping = {
    label = 'Sweeping (Armadillo)',
    description = 'Sweep 4 spots around Armadillo.',
    icon = 'fa-solid fa-broom',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Sweep Here',
    scenario = 'WORLD_HUMAN_BROOM_WORKING',
    scenarioList = {'WORLD_HUMAN_BROOM_WORKING'},
    stepDurationMs = 9000,

    town = 'Armadillo',

    locations = {
      { coords = {x = -3647.83, y = -2601.93, z = -14.16}, heading = 249.64 },
      { coords = {x = -3626.59, y = -2605.95, z = -14.35}, heading = 131.23 },
      { coords = {x = -3657.38, y = -2619.10, z = -14.35}, heading = 297.81 },
      { coords = {x = -3679.81, y = -2621.01, z = -14.43}, heading = 150.80 },
    }
  },
  armadillo_hay_raking = {
    label = 'Hay Raking (Armadillo)',
    description = 'Rake hay in the stable pen.',
    icon = 'fa-solid fa-seedling',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Rake Here',
    scenario = 'WORLD_HUMAN_FARMER_RAKE',
    scenarioList = {'WORLD_HUMAN_FARMER_RAKE'},
    stepDurationMs = 9000,

    carryProp = 'prop_rake_01',
    attachAfterFirstStep = false,

    town = 'Armadillo',

    locations = {
      { coords = {x = -3739.22, y = -2579.38, z = -15.04}, heading = 105.50 },
      { coords = {x = -3737.61, y = -2577.86, z = -14.94}, heading = 355.53 },
      { coords = {x = -3738.16, y = -2582.04, z = -15.06}, heading = 199.10 },
      { coords = {x = -3734.34, y = -2582.81, z = -14.61}, heading = 337.25 },
      { coords = {x = -3733.47, y = -2581.11, z = -13.85}, heading = 319.88 },
    }
  },
  blackwater_sweeping = {
    label = 'Sweeping (Blackwater)',
    description = 'Sweep random spots around Blackwater.',
    icon = 'fa-solid fa-broom',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Sweep Here',
    scenario = 'WORLD_HUMAN_BROOM_WORKING',
    scenarioList = {'WORLD_HUMAN_BROOM_WORKING'},
    stepDurationMs = 9000,

    random = true,
    minRandom = 3,
    maxRandom = 7,
    town = 'Blackwater',

    locations = {
      { coords = {x = -858.03, y = -1337.66, z = 43.49}, heading = 70.91 },
      { coords = {x = -868.67, y = -1330.00, z = 42.95}, heading = 1.23 },
      { coords = {x = -808.40, y = -1343.52, z = 42.67}, heading = 263.77 },
      { coords = {x = -806.45, y = -1313.72, z = 42.66}, heading = 6.75 },
      { coords = {x = -792.58, y = -1296.95, z = 42.64}, heading = 17.85 },
      { coords = {x = -808.37, y = -1260.87, z = 42.67}, heading = 114.38 },
      { coords = {x = -798.59, y = -1207.46, z = 42.73}, heading = 9.23 },
    }
  },
  blackwater_hoeing = {
    label = 'Hoeing (Blackwater)',
    description = 'Hoe the fields around Blackwater.',
    icon = 'fa-solid fa-seedling',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Hoe Here',
    scenario = 'WORLD_HUMAN_FARMER_RAKE', -- scenario for hoeing/raking
    scenarioList = {'WORLD_HUMAN_FARMER_RAKE'},
    stepDurationMs = 9000,

    carryProp = 'prop_rake_01', -- rake prop for raking scenario
    attachAfterFirstStep = false, -- attach prop immediately for raking

    town = 'Blackwater',

    locations = {
      { coords = {x = -834.46, y = -1357.93, z = 42.70}, heading = 192.05 },
      { coords = {x = -830.83, y = -1357.75, z = 42.70}, heading = 191.82 },
      { coords = {x = -837.62, y = -1357.92, z = 42.67}, heading = 4.28 },
      { coords = {x = -837.73, y = -1360.54, z = 42.69}, heading = 187.36 },
      { coords = {x = -836.34, y = -1360.38, z = 42.64}, heading = 260.53 },
      { coords = {x = -832.11, y = -1359.28, z = 42.75}, heading = 170.92 },
      { coords = {x = -836.24, y = -1355.80, z = 42.64}, heading = 45.06 },
      { coords = {x = -830.59, y = -1360.10, z = 42.76}, heading = 0.62 },
      { coords = {x = -832.06, y = -1356.52, z = 42.73}, heading = 14.00 },
    }
  },
  valentine_sweeping = {
    label = 'Sweeping (Valentine)',
    description = 'Sweep 7 spots around Valentine.',
    icon = 'fa-solid fa-broom',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Sweep Here',
    scenario = 'WORLD_HUMAN_BROOM_WORKING',
    scenarioList = {'WORLD_HUMAN_BROOM_WORKING'},
    stepDurationMs = 9000,

    town = 'Valentine',

    locations = {
      { coords = {x = -326.46, y = 778.07, z = 116.43}, heading = 102.16 },
      { coords = {x = -327.85, y = 794.31, z = 116.89}, heading = 252.02 },
      { coords = {x = -308.54, y = 796.11, z = 117.96}, heading = 280.62 },
      { coords = {x = -305.59, y = 782.27, z = 117.75}, heading = 298.53 },
      { coords = {x = -292.55, y = 784.73, z = 118.29}, heading = 273.80 },
      { coords = {x = -282.47, y = 786.06, z = 118.50}, heading = 275.86 },
      { coords = {x = -280.12, y = 798.26, z = 118.33}, heading = 349.00 },
    }
  },
  valentine_raking = {
    label = 'Raking (Valentine)',
    description = 'Rake the fields around Valentine.',
    icon = 'fa-solid fa-seedling',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Rake Here',
    scenario = 'WORLD_HUMAN_FARMER_RAKE', -- scenario for hoeing/raking
    scenarioList = {'WORLD_HUMAN_FARMER_RAKE'},
    stepDurationMs = 9000,

    carryProp = 'prop_rake_01', -- rake prop for raking scenario
    attachAfterFirstStep = false, -- attach prop immediately for raking

    town = 'Valentine',

    locations = {
      { coords = {x = -250.19, y = 650.28, z = 112.34}, heading = 131.64 },
      { coords = {x = -244.57, y = 650.85, z = 112.34}, heading = 15.56 },
      { coords = {x = -235.25, y = 638.77, z = 112.34}, heading = 127.17 },
      { coords = {x = -240.90, y = 636.89, z = 112.34}, heading = 33.77 },
      { coords = {x = -248.34, y = 642.66, z = 112.25}, heading = 49.80 },
      { coords = {x = -221.72, y = 660.03, z = 112.33}, heading = 298.79 },
      { coords = {x = -233.70, y = 668.28, z = 112.31}, heading = 234.15 },
      { coords = {x = -223.72, y = 675.96, z = 112.34}, heading = 357.82 },
    }
  },
  rhodes_sweeping = {
    label = 'Sweeping (Rhodes)',
    description = 'Sweep 4 spots around Rhodes.',
    icon = 'fa-solid fa-broom',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Sweep Here',
    scenario = 'WORLD_HUMAN_BROOM_WORKING',
    scenarioList = {'WORLD_HUMAN_BROOM_WORKING'},
    stepDurationMs = 9000,

    town = 'Rhodes',

    locations = {
      { coords = {x = 1297.80, y = -1296.94, z = 76.03}, heading = 51.10 },
      { coords = {x = 1324.68, y = -1295.96, z = 75.99}, heading = 325.06 },
      { coords = {x = 1326.54, y = -1316.07, z = 76.93}, heading = 169.16 },
      { coords = {x = 1358.62, y = -1308.22, z = 76.72}, heading = 352.85 },
    }
  },
  rhodes_window_cleaning = {
    label = 'Clean Windows (Rhodes)',
    description = 'Clean windows around Rhodes.',
    icon = 'fa-solid fa-spray-can',

    anim = { dict = 'amb_work@world_human_bartender@pre_service@male_a@trans', clip = 'a_trans_over_a_return_glass' },
    scenario = 'WORLD_HUMAN_BARTENDER', -- fallback

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Clean Window',
    stepDurationMs = 10000,

    town = 'Rhodes',

    locations = {
      { coords = {x = 1341.92, y = -1325.38, z = 76.29}, heading = 255.38, stepLabel = 'Clean Window' },
      { coords = {x = 1341.22, y = -1300.78, z = 76.43}, heading = 353.03, stepLabel = 'Clean Window' },
      { coords = {x = 1323.73, y = -1317.18, z = 76.94}, heading = 176.13, stepLabel = 'Clean Window' },
      { coords = {x = 1305.53, y = -1308.13, z = 75.79}, heading = 154.33, stepLabel = 'Clean Window' },
      { coords = {x = 1299.59, y = -1300.76, z = 76.03}, heading = 159.65, stepLabel = 'Clean Window' },
      { coords = {x = 1297.86, y = -1299.36, z = 76.03}, heading = 144.50, stepLabel = 'Clean Window' },
    }
  },
  saint_denis_hammer_rail_ties = {
    label = 'Hammer Rail Ties (Saint Denis)',
    description = 'Hammer rail ties along the tracks.',
    icon = 'fa-solid fa-hammer',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Hammer Here',
    anim = { dict = 'amb_work@world_human_hammer_kneel_stakes@male@male_a@idle_b', clip = 'idle_e' },
    scenario = 'WORLD_HUMAN_HAMMER_KNEELING',
    scenarioList = {'WORLD_HUMAN_HAMMER_KNEELING'},
    stepDurationMs = 7000,

    town = 'Saint Denis',

    locations = {
      { coords = {x = 2783.61, y = -1393.16, z = 45.05}, heading = 323.84 },
      { coords = {x = 2788.12, y = -1387.70, z = 45.07}, heading = 320.12 },
      { coords = {x = 2796.47, y = -1377.54, z = 45.08}, heading = 318.12 },
      { coords = {x = 2805.10, y = -1375.06, z = 45.08}, heading = 327.00 },
      { coords = {x = 2809.79, y = -1360.27, z = 45.08}, heading = 311.50 },
      { coords = {x = 2820.65, y = -1355.43, z = 45.06}, heading = 313.63 },
      { coords = {x = 2819.88, y = -1349.56, z = 45.05}, heading = 28.28 },
      { coords = {x = 2830.88, y = -1343.59, z = 45.01}, heading = 216.80 },
    }
  },
  saint_denis_sweeping = {
    label = 'Sweeping (Saint Denis)',
    description = 'Sweep various spots around Saint Denis.',
    icon = 'fa-solid fa-broom',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Sweep Here',
    scenario = 'WORLD_HUMAN_BROOM_WORKING',
    scenarioList = {'WORLD_HUMAN_BROOM_WORKING'},
    stepDurationMs = 9000,

    town = 'Saint Denis',

    locations = {
      { coords = {x = 2817.47, y = -1329.74, z = 45.52}, heading = 341.85 },
      { coords = {x = 2813.42, y = -1319.57, z = 45.62}, heading = 98.30 },
      { coords = {x = 2788.39, y = -1321.56, z = 45.35}, heading = 54.42 },
      { coords = {x = 2772.02, y = -1340.92, z = 45.34}, heading = 156.07 },
      { coords = {x = 2758.86, y = -1357.33, z = 45.31}, heading = 138.34 },
      { coords = {x = 2736.65, y = -1392.38, z = 46.22}, heading = 180.91 },
      { coords = {x = 2722.14, y = -1399.15, z = 46.29}, heading = 181.23 },
    }
  },
  vanhorn_sweeping = {
    label = 'Sweeping (Vanhorn)',
    description = 'Sweep 4 spots around Vanhorn.',
    icon = 'fa-solid fa-broom',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Sweep Here',
    scenario = 'WORLD_HUMAN_BROOM_WORKING',
    scenarioList = {'WORLD_HUMAN_BROOM_WORKING'},
    stepDurationMs = 9000,

    town = 'Vanhorn',

    locations = {
      { coords = {x = 2986.57, y = 567.16, z = 42.63}, heading = 59.07 },
      { coords = {x = 2957.06, y = 560.56, z = 42.90}, heading = 113.21 },
      { coords = {x = 2954.65, y = 544.47, z = 42.83}, heading = 166.19 },
      { coords = {x = 2955.85, y = 498.14, z = 42.86}, heading = 175.90 },
    }
  },
  vanhorn_dock_repair = {
    label = 'Repair Dock (Vanhorn)',
    description = 'Repair the dock by hammering at key locations.',
    icon = 'fa-solid fa-hammer',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Hammer Here',
    anim = { dict = 'amb_work@world_human_hammer_kneel_stakes@male@male_a@idle_b', clip = 'idle_e' },
    scenario = 'WORLD_HUMAN_HAMMER_KNEELING', -- fallback
    scenarioList = {'WORLD_HUMAN_HAMMER_KNEELING'},
    stepDurationMs = 7000,

    town = 'Vanhorn',

    locations = {
      { coords = {x = 2973.97, y = 519.97, z = 42.06}, heading = 285.89 },
      { coords = {x = 2982.78, y = 514.25, z = 41.77}, heading = 239.19 },
      { coords = {x = 2992.48, y = 514.18, z = 41.07}, heading = 338.81 },
    }
  },
  annsburg_sweeping = {
    label = 'Sweeping (Annsburg)',
    description = 'Sweep 4 spots around Annsburg.',
    icon = 'fa-solid fa-broom',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Sweep Here',
    scenario = 'WORLD_HUMAN_BROOM_WORKING',
    scenarioList = {'WORLD_HUMAN_BROOM_WORKING'},
    stepDurationMs = 9000,

    town = 'Annsburg',

    locations = {
      { coords = {x = 2950.19, y = 1354.55, z = 43.83}, heading = 167.70 },
      { coords = {x = 2925.35, y = 1346.41, z = 43.46}, heading = 166.70 },
      { coords = {x = 2916.68, y = 1322.41, z = 43.47}, heading = 159.54 },
      { coords = {x = 2926.77, y = 1285.39, z = 43.66}, heading = 239.29 },
    }
  },
  annsburg_empty_coal_cart = {
    label = 'Shovel Coal (Annsburg)',
    description = 'Shovel coal at the designated spots.',
    icon = 'fa-solid fa-shovel',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Shovel Coal',
    scenario = 'WORLD_HUMAN_FARMER_RAKE',
    scenarioList = {'WORLD_HUMAN_FARMER_RAKE'},
    carryProp = 'prop_rake_01',
    attachAfterFirstStep = false,
    stepDurationMs = 6000,

    town = 'Annsburg',

    locations = {
      { coords = {x = 2936.78, y = 1394.00, z = 43.95}, heading = 98.33 },
      { coords = {x = 2936.65, y = 1395.07, z = 44.27}, heading = 76.66 },
      { coords = {x = 2933.71, y = 1397.78, z = 44.64}, heading = 193.80 },
      { coords = {x = 2931.91, y = 1397.02, z = 44.74}, heading = 171.02 },
      { coords = {x = 2932.21, y = 1394.42, z = 44.84}, heading = 199.81 },
    }
  },
  annsburg_fix_rail_ties = {
    label = 'Fix Rail Ties (Annsburg)',
    description = 'Hammer rail ties along the tracks.',
    icon = 'fa-solid fa-hammer',

    payout = {min=7, max=10},
    cooldownSeconds = 3600,

    stepLabel = 'Hammer Here',
    anim = { dict = 'amb_work@world_human_hammer_kneel_stakes@male@male_a@idle_b', clip = 'idle_e' },
    scenario = 'WORLD_HUMAN_HAMMER_KNEELING',
    scenarioList = {'WORLD_HUMAN_HAMMER_KNEELING'},
    stepDurationMs = 7000,

    town = 'Annsburg',

    locations = {
      { coords = {x = 2938.78, y = 1372.03, z = 43.13}, heading = 286.43 },
      { coords = {x = 2935.52, y = 1359.92, z = 43.04}, heading = 157.12 },
      { coords = {x = 2936.71, y = 1347.66, z = 42.96}, heading = 160.09 },
      { coords = {x = 2927.55, y = 1335.82, z = 42.97}, heading = 157.58 },
      { coords = {x = 2930.84, y = 1328.92, z = 42.99}, heading = 197.79 },
    }
  },
}
