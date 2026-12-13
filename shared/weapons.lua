-- Another resource's '@qb-core/shared/weapons.lua' include loads this file: kora_core has `provide 'qb-core'`,
-- and FXServer resolves @name/file includes through provide. There it runs kora_lib's qb-core
-- forwarder (compat/qb-core/shared/weapons.lua) instead of kora_core's own data, then stops.
if type(GetCurrentResourceName) == 'function' and GetCurrentResourceName() ~= 'kora_core' then
    local chunk = LoadResourceFile('kora_lib', 'compat/qb-core/shared/weapons.lua')
    assert(chunk, '[qb-core] could not read kora_lib/compat/qb-core/shared/weapons.lua -- is kora_lib present?')
    assert(load(chunk, '@@kora_lib/compat/qb-core/shared/weapons.lua'))()
    return
end

KoraCoreSeed = KoraCoreSeed or {}

local damageSettings = {
    weapon_unarmed = { modifier = 0.2, disableCriticalHits = true },
    weapon_dagger = { modifier = 0.6, disableCriticalHits = true },
    weapon_bat = { modifier = 0.4, disableCriticalHits = true },
    weapon_bottle = { modifier = 0.6, disableCriticalHits = true },
    weapon_crowbar = { modifier = 0.6, disableCriticalHits = true },
    weapon_flashlight = { modifier = 0.4, disableCriticalHits = true },
    weapon_hammer = { modifier = 0.4, disableCriticalHits = true },
    weapon_hatchet = { modifier = 0.5, disableCriticalHits = true },
    weapon_knuckle = { modifier = 0.4, disableCriticalHits = true },
    weapon_knife = { modifier = 0.4, disableCriticalHits = true },
    weapon_machete = { modifier = 0.5, disableCriticalHits = true },
    weapon_switchblade = { modifier = 0.5, disableCriticalHits = true },
    weapon_nightstick = { modifier = 0.4, disableCriticalHits = true },
    weapon_wrench = { modifier = 0.6, disableCriticalHits = true },
    weapon_pistol = { modifier = 0.8, disableCriticalHits = true },
    weapon_pistol_mk2 = { modifier = 0.9, disableCriticalHits = true },
    weapon_combatpistol = { modifier = 1.0, disableCriticalHits = true },
    weapon_appistol = { modifier = 0.4, disableCriticalHits = true },
    weapon_pistol50 = { modifier = 1.4, disableCriticalHits = true },
    weapon_snspistol = { modifier = 1.0, disableCriticalHits = true },
    weapon_heavypistol = { modifier = 0.1, disableCriticalHits = true },
    weapon_vintagepistol = { modifier = 0.8, disableCriticalHits = true },
    weapon_flaregun = { modifier = 0.1, disableCriticalHits = true },
    weapon_marksmanpistol = { modifier = 0.1, disableCriticalHits = true },
    weapon_revolver = { modifier = 0.5, disableCriticalHits = true },
    weapon_microsmg = { modifier = 0.5, disableCriticalHits = true },
    weapon_minismg = { modifier = 0.5, disableCriticalHits = true },
    weapon_smg = { modifier = 0.5, disableCriticalHits = true },
    weapon_smg_mk2 = { modifier = 0.1, disableCriticalHits = true },
    weapon_assaultsmg = { modifier = 1.0, disableCriticalHits = true },
    weapon_combatpdw = { modifier = 0.5, disableCriticalHits = true },
    weapon_machinepistol = { modifier = 0.5, disableCriticalHits = true },
    weapon_pumpshotgun = { modifier = 0.4, disableCriticalHits = true },
    weapon_pumpshotgun_mk2 = { modifier = 0.4, disableCriticalHits = true },
    weapon_dbshotgun = { modifier = 0.4, disableCriticalHits = true },
    weapon_assaultrifle = { modifier = 0.4, disableCriticalHits = true },
    weapon_carbinerifle_mk2 = { modifier = 0.6, disableCriticalHits = true },
    weapon_compactrifle = { modifier = 0.5, disableCriticalHits = true },
    weapon_mg = { modifier = 0.1, disableCriticalHits = true },
    weapon_combatmg = { modifier = 0.1, disableCriticalHits = true },
    weapon_combatmg_mk2 = { modifier = 0.1, disableCriticalHits = true },
    weapon_proxmine = { modifier = 1.5, disableCriticalHits = true },
    weapon_bzgas = { modifier = 0.1, disableCriticalHits = true },
    weapon_molotov = { modifier = 1.0, disableCriticalHits = true },
    weapon_smokegrenade = { modifier = 0.1, disableCriticalHits = true },
}

local function weapon(name, label, ammotype, weight, weapontype, options)
    options = options or {}
    return {
        name = name,
        label = label,
        ammotype = ammotype,
        weight = weight,
        type = 'weapon',
        weapontype = weapontype,
        unique = true,
        useable = true,
        description = options.description,
        image = options.image or name .. '.webp',
        gridWidth = options.gridWidth,
        gridHeight = options.gridHeight,
        shouldClose = true,
    }
end

KoraCoreSeed.weapons = {
    weapon(
        'weapon_unarmed',
        'Fists',
        nil,
        0,
        'Melee',
        { gridWidth = 1, gridHeight = 1, image = 'weapon_knuckle.webp', description = 'Fisticuffs' }
    ),
    weapon(
        'weapon_dagger',
        'Antique Cavalry Dagger',
        nil,
        400,
        'Melee',
        {
            gridWidth = 1,
            gridHeight = 1,
            description = 'A short knife with a pointed and edged blade, used as a weapon',
        }
    ),
    weapon(
        'weapon_bat',
        'Baseball Bat',
        nil,
        1200,
        'Melee',
        { gridWidth = 1, gridHeight = 1, description = 'Used for hitting a ball in sports (or other things)' }
    ),
    weapon(
        'weapon_bottle',
        'Broken Bottle',
        nil,
        400,
        'Melee',
        { gridWidth = 1, gridHeight = 1, description = 'A broken bottle' }
    ),
    weapon(
        'weapon_crowbar',
        'Crowbar',
        nil,
        2500,
        'Melee',
        { gridWidth = 1, gridHeight = 1, description = 'An iron bar with a flattened end, used as a lever' }
    ),
    weapon(
        'weapon_flashlight',
        'Flashlight',
        nil,
        450,
        'Melee',
        { gridWidth = 1, gridHeight = 1, description = 'A battery-operated portable light' }
    ),
    weapon(
        'weapon_golfclub',
        'Golf Club',
        nil,
        900,
        'Melee',
        { gridWidth = 1, gridHeight = 1, description = 'A club used to hit the ball in golf' }
    ),
    weapon(
        'weapon_hammer',
        'Hammer',
        nil,
        1200,
        'Melee',
        {
            gridWidth = 1,
            gridHeight = 1,
            description = 'Used for jobs such as breaking things (legs) and driving in nails',
        }
    ),
    weapon(
        'weapon_hatchet',
        'Hatchet',
        nil,
        1100,
        'Melee',
        { gridWidth = 1, gridHeight = 1, description = 'A small axe with a short handle for use in one hand' }
    ),
    weapon(
        'weapon_knuckle',
        'Knuckle Dusters',
        nil,
        300,
        'Melee',
        {
            gridWidth = 1,
            gridHeight = 1,
            description = 'A metal guard worn over the knuckles in fighting, especially to increase the effect of the blows',
        }
    ),
    weapon(
        'weapon_knife',
        'Knife',
        nil,
        500,
        'Melee',
        {
            gridWidth = 1,
            gridHeight = 1,
            description = 'An instrument composed of a blade fixed into a handle, used for cutting or as a weapon',
        }
    ),
    weapon(
        'weapon_machete',
        'Machete',
        nil,
        900,
        'Melee',
        { gridWidth = 1, gridHeight = 1, description = 'A broad, heavy knife used as a weapon' }
    ),
    weapon(
        'weapon_switchblade',
        'Switchblade',
        nil,
        300,
        'Melee',
        {
            gridWidth = 1,
            gridHeight = 1,
            description = 'A knife with a blade that springs out from the handle when a button is pressed',
        }
    ),
    weapon(
        'weapon_nightstick',
        'Nightstick',
        nil,
        850,
        'Melee',
        { gridWidth = 1, gridHeight = 1, description = "A police officer's club or billy" }
    ),
    weapon(
        'weapon_wrench',
        'Pipe Wrench',
        nil,
        1800,
        'Melee',
        { gridWidth = 1, gridHeight = 1, description = 'A tool used for gripping and turning nuts, bolts, pipes, etc' }
    ),
    weapon(
        'weapon_battleaxe',
        'Battle Axe',
        nil,
        2200,
        'Melee',
        { gridWidth = 1, gridHeight = 1, description = 'A large broad-bladed axe used in ancient warfare' }
    ),
    weapon(
        'weapon_poolcue',
        'Pool Cue',
        nil,
        800,
        'Melee',
        {
            gridWidth = 1,
            gridHeight = 1,
            description = 'A stick used to strike a ball, usually the cue ball (or other things)',
        }
    ),
    weapon(
        'weapon_stone_hatchet',
        'Stone Hatchet',
        nil,
        1300,
        'Melee',
        { gridWidth = 1, gridHeight = 1, description = 'Stone Hatchet' }
    ),
    weapon(
        'weapon_candycane',
        'Candy Cane',
        nil,
        250,
        'Melee',
        { gridWidth = 1, gridHeight = 1, description = 'Candy Cane' }
    ),

    weapon(
        'weapon_pistol',
        'Pistol',
        'AMMO_PISTOL',
        1100,
        'Pistol',
        { gridWidth = 2, gridHeight = 1, description = 'A small firearm designed to be held in one hand' }
    ),
    weapon(
        'weapon_pistol_mk2',
        'Pistol Mk II',
        'AMMO_PISTOL',
        1200,
        'Pistol',
        { gridWidth = 2, gridHeight = 1, description = 'An upgraded small firearm designed to be held in one hand' }
    ),
    weapon(
        'weapon_combatpistol',
        'Combat Pistol',
        'AMMO_PISTOL',
        1150,
        'Pistol',
        {
            gridWidth = 2,
            gridHeight = 1,
            description = 'A combat version small firearm designed to be held in one hand',
        }
    ),
    weapon(
        'weapon_appistol',
        'AP Pistol',
        'AMMO_PISTOL',
        1050,
        'Pistol',
        {
            gridWidth = 2,
            gridHeight = 1,
            description = 'A small firearm designed to be held in one hand that is automatic',
        }
    ),
    weapon(
        'weapon_stungun',
        'Stun Gun',
        'AMMO_STUNGUN',
        700,
        'Pistol',
        {
            gridWidth = 2,
            gridHeight = 1,
            description = 'A weapon firing barbs attached by wires to batteries, causing temporary paralysis',
        }
    ),
    weapon('weapon_stungun_mp', 'Stun Gun MP', 'AMMO_STUNGUN', 700, 'Pistol', { gridWidth = 2, gridHeight = 1 }),
    weapon(
        'weapon_pistol50',
        'Pistol .50',
        'AMMO_PISTOL',
        1350,
        'Pistol',
        { gridWidth = 2, gridHeight = 1, description = 'A .50 caliber firearm designed to be held with both hands' }
    ),
    weapon(
        'weapon_snspistol',
        'SNS Pistol',
        'AMMO_PISTOL',
        750,
        'Pistol',
        { gridWidth = 2, gridHeight = 1, description = 'A very small firearm designed to be easily concealed' }
    ),
    weapon(
        'weapon_snspistol_mk2',
        'SNS Pistol Mk II',
        'AMMO_PISTOL',
        850,
        'Pistol',
        { gridWidth = 2, gridHeight = 1, description = 'SNS Pistol MK2' }
    ),
    weapon(
        'weapon_heavypistol',
        'Heavy Pistol',
        'AMMO_PISTOL',
        1500,
        'Pistol',
        {
            gridWidth = 2,
            gridHeight = 1,
            description = 'A hefty firearm designed to be held in one hand (or attempted)',
        }
    ),
    weapon(
        'weapon_vintagepistol',
        'Vintage Pistol',
        'AMMO_PISTOL',
        900,
        'Pistol',
        { gridWidth = 2, gridHeight = 1, description = 'An antique firearm designed to be held in one hand' }
    ),
    weapon(
        'weapon_flaregun',
        'Flare Gun',
        'AMMO_FLARE',
        1000,
        'Pistol',
        { gridWidth = 4, gridHeight = 2, description = 'A handgun for firing signal rockets' }
    ),
    weapon(
        'weapon_marksmanpistol',
        'Marksman Pistol',
        'AMMO_PISTOL',
        1400,
        'Pistol',
        { gridWidth = 2, gridHeight = 1, description = 'A very accurate small firearm designed to be held in one hand' }
    ),
    weapon(
        'weapon_revolver',
        'Heavy Revolver',
        'AMMO_PISTOL',
        1700,
        'Pistol',
        {
            gridWidth = 2,
            gridHeight = 1,
            description = 'A pistol with revolving chambers enabling several shots to be fired without reloading',
        }
    ),
    weapon(
        'weapon_revolver_mk2',
        'Heavy Revolver Mk II',
        'AMMO_PISTOL',
        1800,
        'Pistol',
        { gridWidth = 2, gridHeight = 1, description = 'da Violence' }
    ),
    weapon(
        'weapon_doubleaction',
        'Double-Action Revolver',
        'AMMO_PISTOL',
        1550,
        'Pistol',
        { gridWidth = 2, gridHeight = 1, description = 'Double Action Revolver' }
    ),
    weapon(
        'weapon_raypistol',
        'Up-n-Atomizer',
        'AMMO_PISTOL',
        1250,
        'Pistol',
        { gridWidth = 2, gridHeight = 1, description = 'Weapon Raypistol' }
    ),
    weapon(
        'weapon_ceramicpistol',
        'Ceramic Pistol',
        'AMMO_PISTOL',
        850,
        'Pistol',
        { gridWidth = 2, gridHeight = 1, description = 'Weapon Ceramicpistol' }
    ),
    weapon(
        'weapon_navyrevolver',
        'Navy Revolver',
        'AMMO_PISTOL',
        1650,
        'Pistol',
        { gridWidth = 2, gridHeight = 1, description = 'Weapon Navyrevolver' }
    ),
    weapon(
        'weapon_gadgetpistol',
        'Perico Pistol',
        'AMMO_PISTOL',
        1000,
        'Pistol',
        { gridWidth = 2, gridHeight = 1, description = 'Weapon Gadgetpistol' }
    ),
    weapon(
        'weapon_pistolxm3',
        'WM 29 Pistol',
        'AMMO_PISTOL',
        1100,
        'Pistol',
        { gridWidth = 2, gridHeight = 1, description = 'Pistol XM3' }
    ),

    weapon(
        'weapon_microsmg',
        'Micro SMG',
        'AMMO_SMG',
        1800,
        'SMG',
        { gridWidth = 3, gridHeight = 1, description = 'A handheld light weight machine gun' }
    ),
    weapon(
        'weapon_smg',
        'SMG',
        'AMMO_SMG',
        2500,
        'SMG',
        { gridWidth = 3, gridHeight = 1, description = 'A handheld light weight machine gun' }
    ),
    weapon(
        'weapon_smg_mk2',
        'SMG Mk II',
        'AMMO_SMG',
        2700,
        'SMG',
        { gridWidth = 3, gridHeight = 1, description = 'SMG MK2' }
    ),
    weapon(
        'weapon_assaultsmg',
        'Assault SMG',
        'AMMO_SMG',
        3000,
        'SMG',
        { gridWidth = 3, gridHeight = 1, description = 'An assault version of a handheld light weight machine gun' }
    ),
    weapon(
        'weapon_combatpdw',
        'Combat PDW',
        'AMMO_SMG',
        3200,
        'SMG',
        { gridWidth = 3, gridHeight = 1, description = 'A combat version of a handheld light weight machine gun' }
    ),
    weapon(
        'weapon_machinepistol',
        'Machine Pistol',
        'AMMO_SMG',
        1600,
        'SMG',
        {
            gridWidth = 3,
            gridHeight = 1,
            description = 'A self-loading pistol capable of burst or fully automatic fire',
        }
    ),
    weapon(
        'weapon_minismg',
        'Mini SMG',
        'AMMO_SMG',
        1500,
        'SMG',
        { gridWidth = 3, gridHeight = 1, description = 'A mini handheld light weight machine gun' }
    ),
    weapon(
        'weapon_raycarbine',
        'Unholy Hellbringer',
        'AMMO_SMG',
        3900,
        'SMG',
        { gridWidth = 3, gridHeight = 1, description = 'Weapon Raycarbine' }
    ),
    weapon('weapon_tacticalsmg', 'Tactical SMG', 'AMMO_SMG', 1900, 'SMG', { gridWidth = 3, gridHeight = 1 }),

    weapon(
        'weapon_pumpshotgun',
        'Pump Shotgun',
        'AMMO_SHOTGUN',
        3600,
        'Shotgun',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'A pump-action smoothbore gun for firing small shot at short range',
        }
    ),
    weapon(
        'weapon_pumpshotgun_mk2',
        'Pump Shotgun Mk II',
        'AMMO_SHOTGUN',
        3900,
        'Shotgun',
        { gridWidth = 4, gridHeight = 2, description = 'Pumpshotgun MK2' }
    ),
    weapon(
        'weapon_sawnoffshotgun',
        'Sawed-Off Shotgun',
        'AMMO_SHOTGUN',
        2700,
        'Shotgun',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'A sawn-off smoothbore gun for firing small shot at short range',
        }
    ),
    weapon(
        'weapon_assaultshotgun',
        'Assault Shotgun',
        'AMMO_SHOTGUN',
        4400,
        'Shotgun',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'An assault version of asmoothbore gun for firing small shot at short range',
        }
    ),
    weapon(
        'weapon_bullpupshotgun',
        'Bullpup Shotgun',
        'AMMO_SHOTGUN',
        3500,
        'Shotgun',
        { gridWidth = 4, gridHeight = 2, description = 'A compact smoothbore gun for firing small shot at short range' }
    ),
    weapon(
        'weapon_musket',
        'Musket',
        'AMMO_MUSKET',
        4300,
        'Shotgun',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = "An infantryman's light gun with a long barrel, typically smooth-bored, muzzleloading, and fired from the shoulder",
        }
    ),
    weapon(
        'weapon_heavyshotgun',
        'Heavy Shotgun',
        'AMMO_SHOTGUN',
        5200,
        'Shotgun',
        { gridWidth = 4, gridHeight = 2, description = 'A large smoothbore gun for firing small shot at short range' }
    ),
    weapon(
        'weapon_dbshotgun',
        'Double Barrel Shotgun',
        'AMMO_SHOTGUN',
        3300,
        'Shotgun',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'A shotgun with two parallel barrels, allowing two single shots to be fired in quick succession',
        }
    ),
    weapon(
        'weapon_autoshotgun',
        'Sweeper Shotgun',
        'AMMO_SHOTGUN',
        4100,
        'Shotgun',
        { gridWidth = 4, gridHeight = 2, description = 'A shotgun capable of rapid continous fire' }
    ),
    weapon(
        'weapon_combatshotgun',
        'Combat Shotgun',
        'AMMO_SHOTGUN',
        4600,
        'Shotgun',
        { gridWidth = 4, gridHeight = 2, description = 'Weapon Combatshotgun' }
    ),

    weapon(
        'weapon_assaultrifle',
        'Assault Rifle',
        'AMMO_RIFLE',
        3800,
        'Rifle',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'A rapid-fire, magazine-fed automatic rifle designed for infantry use',
        }
    ),
    weapon(
        'weapon_assaultrifle_mk2',
        'Assault Rifle Mk II',
        'AMMO_RIFLE',
        4100,
        'Rifle',
        { gridWidth = 4, gridHeight = 2, description = 'Assault Rifle MK2' }
    ),
    weapon(
        'weapon_carbinerifle',
        'Carbine Rifle',
        'AMMO_RIFLE',
        3500,
        'Rifle',
        { gridWidth = 4, gridHeight = 2, description = 'A light weight automatic rifle' }
    ),
    weapon(
        'weapon_carbinerifle_mk2',
        'Carbine Rifle Mk II',
        'AMMO_RIFLE',
        3800,
        'Rifle',
        { gridWidth = 4, gridHeight = 2, description = 'Carbine Rifle MK2' }
    ),
    weapon(
        'weapon_advancedrifle',
        'Advanced Rifle',
        'AMMO_RIFLE',
        3600,
        'Rifle',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'An assault version of a rapid-fire, magazine-fed automatic rifle designed for infantry use',
        }
    ),
    weapon(
        'weapon_specialcarbine',
        'Special Carbine',
        'AMMO_RIFLE',
        3400,
        'Rifle',
        { gridWidth = 4, gridHeight = 2, description = 'An extremely versatile assault rifle for any combat situation' }
    ),
    weapon(
        'weapon_specialcarbine_mk2',
        'Special Carbine Mk II',
        'AMMO_RIFLE',
        3700,
        'Rifle',
        { gridWidth = 4, gridHeight = 2, description = 'Weapon Wpecialcarbine MK2' }
    ),
    weapon(
        'weapon_bullpuprifle',
        'Bullpup Rifle',
        'AMMO_RIFLE',
        3400,
        'Rifle',
        { gridWidth = 4, gridHeight = 2, description = 'A compact automatic assault rifle' }
    ),
    weapon(
        'weapon_bullpuprifle_mk2',
        'Bullpup Rifle Mk II',
        'AMMO_RIFLE',
        3700,
        'Rifle',
        { gridWidth = 4, gridHeight = 2, description = 'Bull Puprifle MK2' }
    ),
    weapon(
        'weapon_compactrifle',
        'Compact Rifle',
        'AMMO_RIFLE',
        2800,
        'Rifle',
        { gridWidth = 4, gridHeight = 2, description = 'A compact version of an assault rifle' }
    ),
    weapon(
        'weapon_militaryrifle',
        'Military Rifle',
        'AMMO_RIFLE',
        4000,
        'Rifle',
        { gridWidth = 4, gridHeight = 2, description = 'Weapon Militaryrifle' }
    ),
    weapon('weapon_heavyrifle', 'Heavy Rifle', 'AMMO_RIFLE', 4600, 'Rifle', { gridWidth = 4, gridHeight = 2 }),
    weapon('weapon_tacticalrifle', 'Service Carbine', 'AMMO_RIFLE', 3900, 'Rifle', { gridWidth = 4, gridHeight = 2 }),
    weapon('weapon_battlerifle', 'Battle Rifle', 'AMMO_RIFLE', 4400, 'Rifle', { gridWidth = 4, gridHeight = 2 }),

    weapon(
        'weapon_mg',
        'MG',
        'AMMO_MG',
        7000,
        'LMG',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'An automatic gun that fires bullets in rapid succession for as long as the trigger is pressed',
        }
    ),
    weapon(
        'weapon_combatmg',
        'Combat MG',
        'AMMO_MG',
        7800,
        'LMG',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'A combat version of an automatic gun that fires bullets in rapid succession for as long as the trigger is pressed',
        }
    ),
    weapon(
        'weapon_combatmg_mk2',
        'Combat MG Mk II',
        'AMMO_MG',
        8200,
        'LMG',
        { gridWidth = 4, gridHeight = 2, description = 'Weapon Combatmg MK2' }
    ),
    weapon(
        'weapon_gusenberg',
        'Gusenberg Sweeper',
        'AMMO_MG',
        6500,
        'LMG',
        { gridWidth = 4, gridHeight = 2, description = 'An automatic rifle commonly referred to as a tommy gun' }
    ),

    weapon(
        'weapon_sniperrifle',
        'Sniper Rifle',
        'AMMO_SNIPER',
        5800,
        'Sniper',
        { gridWidth = 4, gridHeight = 2, description = 'A high-precision, long-range rifle' }
    ),
    weapon(
        'weapon_heavysniper',
        'Heavy Sniper',
        'AMMO_SNIPER',
        7600,
        'Sniper',
        { gridWidth = 4, gridHeight = 2, description = 'An upgraded high-precision, long-range rifle' }
    ),
    weapon(
        'weapon_heavysniper_mk2',
        'Heavy Sniper Mk II',
        'AMMO_SNIPER',
        8200,
        'Sniper',
        { gridWidth = 4, gridHeight = 2, description = 'Weapon Heavysniper MK2' }
    ),
    weapon(
        'weapon_marksmanrifle',
        'Marksman Rifle',
        'AMMO_SNIPER',
        5200,
        'Sniper',
        { gridWidth = 4, gridHeight = 2, description = 'A very accurate single-fire rifle' }
    ),
    weapon(
        'weapon_marksmanrifle_mk2',
        'Marksman Rifle Mk II',
        'AMMO_SNIPER',
        5500,
        'Sniper',
        { gridWidth = 4, gridHeight = 2, description = 'Weapon Marksmanrifle MK2' }
    ),
    weapon(
        'weapon_precisionrifle',
        'Precision Rifle',
        'AMMO_SNIPER',
        6000,
        'Sniper',
        { gridWidth = 4, gridHeight = 2 }
    ),

    weapon(
        'weapon_rpg',
        'Rocket Launcher',
        'AMMO_RPG',
        8500,
        'Heavy',
        { gridWidth = 4, gridHeight = 2, description = 'A rocket-propelled grenade launcher' }
    ),
    weapon(
        'weapon_grenadelauncher',
        'Grenade Launcher',
        'AMMO_GRENADELAUNCHER',
        7800,
        'Heavy',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'A weapon that fires a specially-designed large-caliber projectile, often with an explosive, smoke or gas warhead',
        }
    ),
    weapon(
        'weapon_grenadelauncher_smoke',
        'Smoke Grenade Launcher',
        'AMMO_GRENADELAUNCHER_SMOKE',
        7600,
        'Heavy',
        { gridWidth = 4, gridHeight = 2, description = 'A bomb that produces a lot of smoke when it explodes' }
    ),
    weapon(
        'weapon_minigun',
        'Minigun',
        'AMMO_MINIGUN',
        22000,
        'Heavy',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'A portable machine gun consisting of a rotating cluster of six barrels and capable of variable rates of fire of up to 6,000 rounds per minute',
        }
    ),
    weapon(
        'weapon_firework',
        'Firework Launcher',
        'AMMO_FIREWORK',
        5000,
        'Heavy',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'A device containing gunpowder and other combustible chemicals that causes a spectacular explosion when ignited',
        }
    ),
    weapon(
        'weapon_railgun',
        'Railgun',
        'AMMO_RAILGUN',
        9000,
        'Heavy',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'A weapon that uses electromagnetic force to launch high velocity projectiles',
        }
    ),
    weapon(
        'weapon_hominglauncher',
        'Homing Launcher',
        'AMMO_HOMINGLAUNCHER',
        9000,
        'Heavy',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'A weapon fitted with an electronic device that enables it to find and hit a target',
        }
    ),
    weapon(
        'weapon_compactlauncher',
        'Compact Grenade Launcher',
        'AMMO_GRENADELAUNCHER',
        6400,
        'Heavy',
        { gridWidth = 4, gridHeight = 2, description = 'A compact grenade launcher' }
    ),
    weapon(
        'weapon_rayminigun',
        'Widowmaker',
        'AMMO_MINIGUN',
        8500,
        'Heavy',
        { gridWidth = 4, gridHeight = 2, description = 'Weapon Rayminigun' }
    ),
    weapon(
        'weapon_railgunxm3',
        'Railgun XM3',
        'AMMO_RAILGUN',
        9500,
        'Heavy',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'A weapon that uses electromagnetic force to launch high velocity projectiles',
        }
    ),
    weapon('weapon_emplauncher', 'EMP Launcher', 'AMMO_EMPLAUNCHER', 7000, 'Heavy', { gridWidth = 4, gridHeight = 2 }),

    weapon(
        'weapon_grenade',
        'Grenade',
        'AMMO_GRENADE',
        400,
        'Throwable',
        { gridWidth = 1, gridHeight = 1, description = 'A handheld throwable bomb' }
    ),
    weapon(
        'weapon_bzgas',
        'BZ Gas',
        'AMMO_BZGAS',
        350,
        'Throwable',
        { gridWidth = 1, gridHeight = 1, description = 'A cannister of gas that causes extreme pain' }
    ),
    weapon(
        'weapon_molotov',
        'Molotov Cocktail',
        'AMMO_MOLOTOV',
        600,
        'Throwable',
        {
            gridWidth = 1,
            gridHeight = 1,
            description = 'A crude bomb made of a bottle filled with a flammable liquid and fitted with a wick for lighting',
        }
    ),
    weapon(
        'weapon_stickybomb',
        'Sticky Bomb',
        'AMMO_STICKYBOMB',
        700,
        'Throwable',
        {
            gridWidth = 1,
            gridHeight = 1,
            description = 'An explosive charge covered with an adhesive that when thrown against an object sticks until it explodes',
        }
    ),
    weapon(
        'weapon_proxmine',
        'Proximity Mine',
        'AMMO_PROXMINE',
        750,
        'Throwable',
        {
            gridWidth = 1,
            gridHeight = 1,
            description = 'A bomb placed on the ground that detonates when going within its proximity',
        }
    ),
    weapon(
        'weapon_snowball',
        'Snowball',
        'AMMO_SNOWBALL',
        100,
        'Throwable',
        {
            gridWidth = 1,
            gridHeight = 1,
            description = 'A ball of packed snow, especially one made for throwing at other people for fun',
        }
    ),
    weapon(
        'weapon_pipebomb',
        'Pipe Bomb',
        'AMMO_PIPEBOMB',
        650,
        'Throwable',
        {
            gridWidth = 1,
            gridHeight = 1,
            description = 'A homemade bomb, the components of which are contained in a pipe',
        }
    ),
    weapon(
        'weapon_ball',
        'Ball',
        'AMMO_BALL',
        250,
        'Throwable',
        {
            gridWidth = 1,
            gridHeight = 1,
            description = 'A solid or hollow spherical or egg-shaped object that is kicked, thrown, or hit in a game',
        }
    ),
    weapon(
        'weapon_smokegrenade',
        'Tear Gas',
        'AMMO_SMOKEGRENADE',
        400,
        'Throwable',
        { gridWidth = 1, gridHeight = 1, description = 'An explosive charge that can be remotely detonated' }
    ),
    weapon(
        'weapon_flare',
        'Flare',
        'AMMO_FLARE',
        150,
        'Throwable',
        {
            gridWidth = 1,
            gridHeight = 1,
            description = 'A small pyrotechnic devices used for illumination and signalling',
        }
    ),
    weapon(
        'weapon_acidpackage',
        'Acid Package',
        'AMMO_ACIDPACKAGE',
        500,
        'Throwable',
        { gridWidth = 1, gridHeight = 1 }
    ),

    weapon(
        'weapon_petrolcan',
        'Jerry Can',
        'AMMO_PETROLCAN',
        1800,
        'Equipment',
        { gridWidth = 4, gridHeight = 2, description = 'A robust liquid container made from pressed steel' }
    ),
    weapon(
        'weapon_fireextinguisher',
        'Fire Extinguisher',
        'AMMO_FIREEXTINGUISHER',
        6000,
        'Equipment',
        {
            gridWidth = 4,
            gridHeight = 2,
            description = 'A portable device that discharges a jet of water, foam, gas, or other material to extinguish a fire',
        }
    ),
    weapon(
        'weapon_hazardcan',
        'Hazardous Jerry Can',
        'AMMO_HAZARDCAN',
        1800,
        'Equipment',
        { gridWidth = 4, gridHeight = 2, description = 'Weapon Hazardcan' }
    ),
    weapon(
        'weapon_fertilizercan',
        'Fertilizer Can',
        'AMMO_FERTILIZERCAN',
        1800,
        'Equipment',
        { gridWidth = 4, gridHeight = 2 }
    ),
    weapon(
        'weapon_parachute',
        'Parachute',
        nil,
        1000,
        'Equipment',
        { gridWidth = 1, gridHeight = 1, image = 'parachute.webp' }
    ),

    {
        name = 'weapon_bread',
        label = 'Baguette',
        weight = 1000,
        type = 'weapon',
        gridWidth = 1,
        gridHeight = 1,
        ammotype = nil,
        image = 'weapon_bread.webp',
        unique = true,
        useable = false,
        description = 'Bread...?',
    },
    {
        name = 'weapon_briefcase',
        label = 'Briefcase',
        weight = 1000,
        type = 'weapon',
        gridWidth = 1,
        gridHeight = 1,
        ammotype = nil,
        image = 'weapon_briefcase.webp',
        unique = true,
        useable = false,
        description = 'A briefcase for storing important documents',
    },
    {
        name = 'weapon_briefcase_02',
        label = 'Suitcase',
        weight = 1000,
        type = 'weapon',
        gridWidth = 1,
        gridHeight = 1,
        ammotype = nil,
        image = 'weapon_briefcase_02.webp',
        unique = true,
        useable = false,
        description = 'Wonderfull for nice vacation to Liberty City',
    },
    {
        name = 'weapon_garbagebag',
        label = 'Garbage Bag',
        weight = 1000,
        type = 'weapon',
        gridWidth = 1,
        gridHeight = 1,
        ammotype = nil,
        image = 'weapon_garbagebag.webp',
        unique = true,
        useable = false,
        description = 'A garbage bag',
    },
    {
        name = 'weapon_handcuffs',
        label = 'Handcuffs',
        weight = 1000,
        type = 'weapon',
        gridWidth = 1,
        gridHeight = 1,
        ammotype = nil,
        image = 'weapon_handcuffs.webp',
        unique = true,
        useable = false,
        description = "A pair of lockable linked metal rings for securing a prisoner's wrists",
    },
    {
        name = 'weapon_remotesniper',
        label = 'Remote Sniper',
        weight = 1000,
        type = 'weapon',
        gridWidth = 4,
        gridHeight = 2,
        ammotype = 'AMMO_SNIPER_REMOTE',
        image = 'weapon_sniperrifle.webp',
        unique = true,
        useable = false,
        description = 'A portable high-precision, long-range rifle',
    },
}

do
    local ammoItems = KoraCoreSeed.ammoItems or {}
    for _, record in ipairs(KoraCoreSeed.weapons) do
        if record.useable == true then
            local damage = damageSettings[record.name] or {}
            if record.ammoItem == nil then
                record.ammoItem = ammoItems[record.ammotype]
            end
            if record.damageModifier == nil then
                record.damageModifier = damage.modifier or 1.0
            end
            if record.disableCriticalHits == nil then
                record.disableCriticalHits = damage.disableCriticalHits == true
            end
        end
    end
end

KoraCoreSeed.legacyWeaponMetadata = {
    gadget_parachute = {
        name = 'gadget_parachute',
        label = 'Parachute',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Died',
    },
    weapon_advancedrifle = {
        name = 'weapon_advancedrifle',
        label = 'Advanced Rifle',
        weapontype = 'Assault Rifle',
        ammotype = 'AMMO_RIFLE',
        damagereason = 'Ended / Rifled / Shot down / Floored',
    },
    weapon_animal = {
        name = 'weapon_animal',
        label = 'Animal',
        weapontype = 'Animals',
        ammotype = nil,
        damagereason = 'Mauled',
    },
    weapon_appistol = {
        name = 'weapon_appistol',
        label = 'AP Pistol',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_assaultrifle = {
        name = 'weapon_assaultrifle',
        label = 'Assault Rifle',
        weapontype = 'Assault Rifle',
        ammotype = 'AMMO_RIFLE',
        damagereason = 'Ended / Rifled / Shot down / Floored',
    },
    weapon_assaultrifle_mk2 = {
        name = 'weapon_assaultrifle_mk2',
        label = 'Assault Rifle MK2',
        weapontype = 'Assault Rifle',
        ammotype = 'AMMO_RIFLE',
        damagereason = 'Ended / Rifled / Shot down / Floored',
    },
    weapon_assaultshotgun = {
        name = 'weapon_assaultshotgun',
        label = 'Assault Shotgun',
        weapontype = 'Shotgun',
        ammotype = 'AMMO_SHOTGUN',
        damagereason = 'Devastated / Pulverized / Shotgunned',
    },
    weapon_assaultsmg = {
        name = 'weapon_assaultsmg',
        label = 'Assault SMG',
        weapontype = 'Submachine Gun',
        ammotype = 'AMMO_SMG',
        damagereason = 'Riddled / Drilled / Finished / Submachine Gunned',
    },
    weapon_autoshotgun = {
        name = 'weapon_autoshotgun',
        label = 'Auto Shotgun',
        weapontype = 'Shotgun',
        ammotype = 'AMMO_SHOTGUN',
        damagereason = 'Devastated / Pulverized / Shotgunned',
    },
    weapon_ball = {
        name = 'weapon_ball',
        label = 'Ball',
        weapontype = 'Throwable',
        ammotype = 'AMMO_BALL',
        damagereason = 'Died',
    },
    weapon_barbed_wire = {
        name = 'weapon_barbed_wire',
        label = 'Barbed Wire',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Prodded',
    },
    weapon_bat = {
        name = 'weapon_bat',
        label = 'Bat',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
    weapon_battleaxe = {
        name = 'weapon_battleaxe',
        label = 'Battle Axe',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Knifed / Stabbed / Eviscerated',
    },
    weapon_bleeding = {
        name = 'weapon_bleeding',
        label = 'Bleeding',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Bled out',
    },
    weapon_bottle = {
        name = 'weapon_bottle',
        label = 'Broken Bottle',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Knifed / Stabbed / Eviscerated',
    },
    weapon_bread = {
        name = 'weapon_bread',
        label = 'Baguette',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
    weapon_briefcase = {
        name = 'weapon_briefcase',
        label = 'Briefcase',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
    weapon_briefcase_02 = {
        name = 'weapon_briefcase_02',
        label = 'Briefcase',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
    weapon_bullpuprifle = {
        name = 'weapon_bullpuprifle',
        label = 'Bullpup Rifle',
        weapontype = 'Assault Rifle',
        ammotype = 'AMMO_RIFLE',
        damagereason = 'Ended / Rifled / Shot down / Floored',
    },
    weapon_bullpuprifle_mk2 = {
        name = 'weapon_bullpuprifle_mk2',
        label = 'Bull Puprifle MK2',
        weapontype = 'Assault Rifle',
        ammotype = 'AMMO_RIFLE',
        damagereason = 'Ended / Rifled / Shot down / Floored',
    },
    weapon_bullpupshotgun = {
        name = 'weapon_bullpupshotgun',
        label = 'Bullpup Shotgun',
        weapontype = 'Shotgun',
        ammotype = 'AMMO_SHOTGUN',
        damagereason = 'Devastated / Pulverized / Shotgunned',
    },
    weapon_bzgas = {
        name = 'weapon_bzgas',
        label = 'BZ Gas',
        weapontype = 'Throwable',
        ammotype = nil,
        damagereason = 'Died',
    },
    weapon_candycane = {
        name = 'weapon_candycane',
        label = 'Candy Cane',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee Killed / Whacked / Executed / Beat down / Musrdered / Battered / Candy Caned',
    },
    weapon_carbinerifle = {
        name = 'weapon_carbinerifle',
        label = 'Carbine Rifle',
        weapontype = 'Assault Rifle',
        ammotype = 'AMMO_RIFLE',
        damagereason = 'Ended / Rifled / Shot down / Floored',
    },
    weapon_carbinerifle_mk2 = {
        name = 'weapon_carbinerifle_mk2',
        label = 'Carbine Rifle MK2',
        weapontype = 'Assault Rifle',
        ammotype = 'AMMO_RIFLE',
        damagereason = 'Ended / Rifled / Shot down / Floored',
    },
    weapon_ceramicpistol = {
        name = 'weapon_ceramicpistol',
        label = 'Ceramic Pistol',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_combatmg = {
        name = 'weapon_combatmg',
        label = 'Combat MG',
        weapontype = 'Light Machine Gun',
        ammotype = 'AMMO_MG',
        damagereason = 'Machine gunned / Sprayed / Ruined',
    },
    weapon_combatmg_mk2 = {
        name = 'weapon_combatmg_mk2',
        label = 'Combat MG MK2',
        weapontype = 'Light Machine Gun',
        ammotype = 'AMMO_MG',
        damagereason = 'Machine gunned / Sprayed / Ruined',
    },
    weapon_combatpdw = {
        name = 'weapon_combatpdw',
        label = 'Combat PDW',
        weapontype = 'Submachine Gun',
        ammotype = 'AMMO_SMG',
        damagereason = 'Riddled / Drilled / Finished / Submachine Gunned',
    },
    weapon_combatpistol = {
        name = 'weapon_combatpistol',
        label = 'Combat Pistol',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_combatshotgun = {
        name = 'weapon_combatshotgun',
        label = 'Combat Shotgun',
        weapontype = 'Shotgun',
        ammotype = 'AMMO_SHOTGUN',
        damagereason = 'Devastated / Pulverized / Shotgunned',
    },
    weapon_compactlauncher = {
        name = 'weapon_compactlauncher',
        label = 'Compact Launcher',
        weapontype = 'Heavy Weapons',
        ammotype = nil,
        damagereason = 'Killed / Exploded / Obliterated / Destroyed / Erased / Annihilated',
    },
    weapon_compactrifle = {
        name = 'weapon_compactrifle',
        label = 'Compact Rifle',
        weapontype = 'Assault Rifle',
        ammotype = 'AMMO_RIFLE',
        damagereason = 'Ended / Rifled / Shot down / Floored',
    },
    weapon_cougar = {
        name = 'weapon_cougar',
        label = 'Cougar',
        weapontype = 'Animals',
        ammotype = nil,
        damagereason = 'Mauled',
    },
    weapon_crowbar = {
        name = 'weapon_crowbar',
        label = 'Crowbar',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
    weapon_dagger = {
        name = 'weapon_dagger',
        label = 'Dagger',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Knifed / Stabbed / Eviscerated',
    },
    weapon_dbshotgun = {
        name = 'weapon_dbshotgun',
        label = 'Double-barrel Shotgun',
        weapontype = 'Shotgun',
        ammotype = 'AMMO_SHOTGUN',
        damagereason = 'Devastated / Pulverized / Shotgunned',
    },
    weapon_doubleaction = {
        name = 'weapon_doubleaction',
        label = 'Double Action Revolver',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_drowning = {
        name = 'weapon_drowning',
        label = 'Drowning',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Died',
    },
    weapon_drowning_in_vehicle = {
        name = 'weapon_drowning_in_vehicle',
        label = 'Drowning in a Vehicle',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Died',
    },
    weapon_electric_fence = {
        name = 'weapon_electric_fence',
        label = 'Electric Fence',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Fried',
    },
    weapon_emplauncher = {
        name = 'weapon_emplauncher',
        label = 'EMP Launcher',
        weapontype = 'Heavy Weapons',
        ammotype = 'AMMO_EMPLAUNCHER',
        damagereason = 'Died',
    },
    weapon_exhaustion = {
        name = 'weapon_exhaustion',
        label = 'Exhaustion',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Died',
    },
    weapon_explosion = {
        name = 'weapon_explosion',
        label = 'Explosion',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Killed / Exploded / Obliterated / Destroyed / Erased / Annihilated',
    },
    weapon_fall = {
        name = 'weapon_fall',
        label = 'Fall',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Committed suicide',
    },
    weapon_fertilizercan = {
        name = 'weapon_fertilizercan',
        label = 'Fertilizer Can',
        weapontype = 'Miscellaneous',
        ammotype = 'AMMO_FERTILIZERCAN',
        damagereason = 'Died',
    },
    weapon_fire = {
        name = 'weapon_fire',
        label = 'Fire',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Torched / Flambeed / Barbecued',
    },
    weapon_fireextinguisher = {
        name = 'weapon_fireextinguisher',
        label = 'Fire Extinguisher',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Died',
    },
    weapon_firework = {
        name = 'weapon_firework',
        label = 'Firework Launcher',
        weapontype = 'Heavy Weapons',
        ammotype = nil,
        damagereason = 'Killed / Exploded / Obliterated / Destroyed / Erased / Annihilated',
    },
    weapon_flare = {
        name = 'weapon_flare',
        label = 'Flare pistol',
        weapontype = 'Throwable',
        ammotype = 'AMMO_FLARE',
        damagereason = 'Died',
    },
    weapon_flaregun = {
        name = 'weapon_flaregun',
        label = 'Flare Gun',
        weapontype = 'Pistol',
        ammotype = 'AMMO_FLARE',
        damagereason = 'Died',
    },
    weapon_flashlight = {
        name = 'weapon_flashlight',
        label = 'Flashlight',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
    weapon_gadgetpistol = {
        name = 'weapon_gadgetpistol',
        label = 'Gadget Pistol',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_garbagebag = {
        name = 'weapon_garbagebag',
        label = 'Garbage Bag',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
    weapon_golfclub = {
        name = 'weapon_golfclub',
        label = 'Golfclub',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
    weapon_grenade = {
        name = 'weapon_grenade',
        label = 'Grenade',
        weapontype = 'Throwable',
        ammotype = nil,
        damagereason = 'Bombed / Exploded / Detonated / Blew up',
    },
    weapon_grenadelauncher = {
        name = 'weapon_grenadelauncher',
        label = 'Grenade Launcher',
        weapontype = 'Heavy Weapons',
        ammotype = 'AMMO_GRENADELAUNCHER',
        damagereason = 'Killed / Exploded / Obliterated / Destroyed / Erased / Annihilated',
    },
    weapon_grenadelauncher_smoke = {
        name = 'weapon_grenadelauncher_smoke',
        label = 'Smoke Grenade Launcher',
        weapontype = 'Heavy Weapons',
        ammotype = 'AMMO_GRENADELAUNCHER',
        damagereason = 'Killed / Exploded / Obliterated / Destroyed / Erased / Annihilated',
    },
    weapon_gusenberg = {
        name = 'weapon_gusenberg',
        label = 'Thompson SMG',
        weapontype = 'Light Machine Gun',
        ammotype = 'AMMO_MG',
        damagereason = 'Machine gunned / Sprayed / Ruined',
    },
    weapon_hammer = {
        name = 'weapon_hammer',
        label = 'Hammer',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
    weapon_handcuffs = {
        name = 'weapon_handcuffs',
        label = 'Handcuffs',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
    weapon_hatchet = {
        name = 'weapon_hatchet',
        label = 'Hatchet',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Knifed / Stabbed / Eviscerated',
    },
    weapon_hazardcan = {
        name = 'weapon_hazardcan',
        label = 'Hazardcan',
        weapontype = 'Miscellaneous',
        ammotype = 'AMMO_PETROLCAN',
        damagereason = 'Died',
    },
    weapon_heavypistol = {
        name = 'weapon_heavypistol',
        label = 'Heavy Pistol',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_heavyrifle = {
        name = 'weapon_heavyrifle',
        label = 'Heavy Rifle',
        weapontype = 'Assault Rifle',
        ammotype = 'AMMO_RIFLE',
        damagereason = 'Ended / Rifled / Shot down / Floored',
    },
    weapon_heavyshotgun = {
        name = 'weapon_heavyshotgun',
        label = 'Heavy Shotgun',
        weapontype = 'Shotgun',
        ammotype = 'AMMO_SHOTGUN',
        damagereason = 'Devastated / Pulverized / Shotgunned',
    },
    weapon_heavysniper = {
        name = 'weapon_heavysniper',
        label = 'Heavy Sniper',
        weapontype = 'Sniper Rifle',
        ammotype = 'AMMO_SNIPER',
        damagereason = 'Sniped / Picked off / Scoped',
    },
    weapon_heavysniper_mk2 = {
        name = 'weapon_heavysniper_mk2',
        label = 'Heavysniper MK2',
        weapontype = 'Sniper Rifle',
        ammotype = 'AMMO_SNIPER',
        damagereason = 'Sniped / Picked off / Scoped',
    },
    weapon_heli_crash = {
        name = 'weapon_heli_crash',
        label = 'Heli Crash',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Helicopter Crash',
    },
    weapon_hit_by_water_cannon = {
        name = 'weapon_hit_by_water_cannon',
        label = 'Water Cannon',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Died',
    },
    weapon_hominglauncher = {
        name = 'weapon_hominglauncher',
        label = 'Homing Launcher',
        weapontype = 'Heavy Weapons',
        ammotype = 'AMMO_STINGER',
        damagereason = 'Killed / Exploded / Obliterated / Destroyed / Erased / Annihilated',
    },
    weapon_knife = {
        name = 'weapon_knife',
        label = 'Knife',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Knifed / Stabbed / Eviscerated',
    },
    weapon_knuckle = {
        name = 'weapon_knuckle',
        label = 'Knuckle',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
    weapon_machete = {
        name = 'weapon_machete',
        label = 'Machete',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Knifed / Stabbed / Eviscerated',
    },
    weapon_machinepistol = {
        name = 'weapon_machinepistol',
        label = 'Tec-9',
        weapontype = 'Submachine Gun',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Riddled / Drilled / Finished / Submachine Gunned',
    },
    weapon_marksmanpistol = {
        name = 'weapon_marksmanpistol',
        label = 'Marksman Pistol',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_marksmanrifle = {
        name = 'weapon_marksmanrifle',
        label = 'Marksman Rifle',
        weapontype = 'Sniper Rifle',
        ammotype = 'AMMO_SNIPER',
        damagereason = 'Sniped / Picked off / Scoped',
    },
    weapon_marksmanrifle_mk2 = {
        name = 'weapon_marksmanrifle_mk2',
        label = 'Marksman Rifle MK2',
        weapontype = 'Sniper Rifle',
        ammotype = 'AMMO_SNIPER',
        damagereason = 'Sniped / Picked off / Scoped',
    },
    weapon_mg = {
        name = 'weapon_mg',
        label = 'Machinegun',
        weapontype = 'Light Machine Gun',
        ammotype = 'AMMO_MG',
        damagereason = 'Machine gunned / Sprayed / Ruined',
    },
    weapon_microsmg = {
        name = 'weapon_microsmg',
        label = 'Micro SMG',
        weapontype = 'Submachine Gun',
        ammotype = 'AMMO_SMG',
        damagereason = 'Riddled / Drilled / Finished / Submachine Gunned',
    },
    weapon_militaryrifle = {
        name = 'weapon_militaryrifle',
        label = 'Military Rifle',
        weapontype = 'Assault Rifle',
        ammotype = 'AMMO_RIFLE',
        damagereason = 'Ended / Rifled / Shot down / Floored',
    },
    weapon_minigun = {
        name = 'weapon_minigun',
        label = 'Minigun',
        weapontype = 'Heavy Weapons',
        ammotype = 'AMMO_MINIGUN',
        damagereason = 'Killed / Exploded / Obliterated / Destroyed / Erased / Annihilated',
    },
    weapon_minismg = {
        name = 'weapon_minismg',
        label = 'Mini SMG',
        weapontype = 'Submachine Gun',
        ammotype = 'AMMO_SMG',
        damagereason = 'Riddled / Drilled / Finished / Submachine Gunned',
    },
    weapon_molotov = {
        name = 'weapon_molotov',
        label = 'Molotov',
        weapontype = 'Throwable',
        ammotype = nil,
        damagereason = 'Torched / Flambeed / Barbecued',
    },
    weapon_musket = {
        name = 'weapon_musket',
        label = 'Musket',
        weapontype = 'Shotgun',
        ammotype = 'AMMO_SHOTGUN',
        damagereason = 'Devastated / Pulverized / Shotgunned',
    },
    weapon_navyrevolver = {
        name = 'weapon_navyrevolver',
        label = 'Navy Revolver',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_nightstick = {
        name = 'weapon_nightstick',
        label = 'Nightstick',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
    weapon_petrolcan = {
        name = 'weapon_petrolcan',
        label = 'Petrol Can',
        weapontype = 'Miscellaneous',
        ammotype = 'AMMO_PETROLCAN',
        damagereason = 'Died',
    },
    weapon_pipebomb = {
        name = 'weapon_pipebomb',
        label = 'Pipe Bomb',
        weapontype = 'Throwable',
        ammotype = nil,
        damagereason = 'Bombed / Exploded / Detonated / Blew up',
    },
    weapon_pistol = {
        name = 'weapon_pistol',
        label = 'Pistol',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_pistol50 = {
        name = 'weapon_pistol50',
        label = 'Pistol .50 Cal',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_pistol_mk2 = {
        name = 'weapon_pistol_mk2',
        label = 'Pistol Mk2',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_pistolxm3 = {
        name = 'weapon_pistolxm3',
        label = 'Pistol XM3',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plaugged / Bust a cap in',
    },
    weapon_poolcue = {
        name = 'weapon_poolcue',
        label = 'Poolcue',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
    weapon_proxmine = {
        name = 'weapon_proxmine',
        label = 'Proxmine Grenade',
        weapontype = 'Throwable',
        ammotype = nil,
        damagereason = 'Bombed / Exploded / Detonated / Blew up',
    },
    weapon_pumpshotgun = {
        name = 'weapon_pumpshotgun',
        label = 'Pump Shotgun',
        weapontype = 'Shotgun',
        ammotype = 'AMMO_SHOTGUN',
        damagereason = 'Devastated / Pulverized / Shotgunned',
    },
    weapon_pumpshotgun_mk2 = {
        name = 'weapon_pumpshotgun_mk2',
        label = 'Pump Shotgun MK2',
        weapontype = 'Shotgun',
        ammotype = 'AMMO_SHOTGUN',
        damagereason = 'Devastated / Pulverized / Shotgunned',
    },
    weapon_railgun = {
        name = 'weapon_railgun',
        label = 'Railgun',
        weapontype = 'Heavy Weapons',
        ammotype = nil,
        damagereason = 'Killed / Exploded / Obliterated / Destroyed / Erased / Annihilated',
    },
    weapon_railgunxm3 = {
        name = 'weapon_railgunxm3',
        label = 'Railgun XM3',
        weapontype = 'Heavy Weapons',
        ammotype = nil,
        damagereason = 'Killed / Exploded / Obliterated / Destroyed / Erased / Annihilated',
    },
    weapon_rammed_by_car = {
        name = 'weapon_rammed_by_car',
        label = 'Rammed - Vehicle',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Flattened / Ran over / Ran down',
    },
    weapon_raycarbine = {
        name = 'weapon_raycarbine',
        label = 'Raycarbine',
        weapontype = 'Submachine Gun',
        ammotype = 'AMMO_SMG',
        damagereason = 'Riddled / Drilled / Finished / Submachine Gunned',
    },
    weapon_rayminigun = {
        name = 'weapon_rayminigun',
        label = 'Ray Minigun',
        weapontype = 'Heavy Weapons',
        ammotype = 'AMMO_MINIGUN',
        damagereason = 'Killed / Exploded / Obliterated / Destroyed / Erased / Annihilated',
    },
    weapon_raypistol = {
        name = 'weapon_raypistol',
        label = 'Ray Pistol',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_remotesniper = {
        name = 'weapon_remotesniper',
        label = 'Remote Sniper',
        weapontype = 'Sniper Rifle',
        ammotype = 'AMMO_SNIPER_REMOTE',
        damagereason = 'Sniped / Picked off / Scoped',
    },
    weapon_revolver = {
        name = 'weapon_revolver',
        label = 'Revolver',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_revolver_mk2 = {
        name = 'weapon_revolver_mk2',
        label = 'Revolver MK2',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_rpg = {
        name = 'weapon_rpg',
        label = 'RPG',
        weapontype = 'Heavy Weapons',
        ammotype = 'AMMO_RPG',
        damagereason = 'Killed / Exploded / Obliterated / Destroyed / Erased / Annihilated',
    },
    weapon_run_over_by_car = {
        name = 'weapon_run_over_by_car',
        label = 'Run Over - Vehicle',
        weapontype = 'Miscellaneous',
        ammotype = nil,
        damagereason = 'Flattened / Ran over / Ran down',
    },
    weapon_sawnoffshotgun = {
        name = 'weapon_sawnoffshotgun',
        label = 'Sawn-off Shotgun',
        weapontype = 'Shotgun',
        ammotype = 'AMMO_SHOTGUN',
        damagereason = 'Devastated / Pulverized / Shotgunned',
    },
    weapon_smg = {
        name = 'weapon_smg',
        label = 'SMG',
        weapontype = 'Submachine Gun',
        ammotype = 'AMMO_SMG',
        damagereason = 'Riddled / Drilled / Finished / Submachine Gunned',
    },
    weapon_smg_mk2 = {
        name = 'weapon_smg_mk2',
        label = 'SMG MK2',
        weapontype = 'Submachine Gun',
        ammotype = 'AMMO_SMG',
        damagereason = 'Riddled / Drilled / Finished / Submachine Gunned',
    },
    weapon_smokegrenade = {
        name = 'weapon_smokegrenade',
        label = 'Smoke Grenade',
        weapontype = 'Throwable',
        ammotype = nil,
        damagereason = 'Died',
    },
    weapon_sniperrifle = {
        name = 'weapon_sniperrifle',
        label = 'Sniper Rifle',
        weapontype = 'Sniper Rifle',
        ammotype = 'AMMO_SNIPER',
        damagereason = 'Sniped / Picked off / Scoped',
    },
    weapon_snowball = {
        name = 'weapon_snowball',
        label = 'Snowball',
        weapontype = 'Throwable',
        ammotype = nil,
        damagereason = 'Died',
    },
    weapon_snspistol = {
        name = 'weapon_snspistol',
        label = 'SNS Pistol',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_snspistol_mk2 = {
        name = 'weapon_snspistol_mk2',
        label = 'SNS Pistol MK2',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_specialcarbine = {
        name = 'weapon_specialcarbine',
        label = 'Special Carbine',
        weapontype = 'Assault Rifle',
        ammotype = 'AMMO_RIFLE',
        damagereason = 'Ended / Rifled / Shot down / Floored',
    },
    weapon_specialcarbine_mk2 = {
        name = 'weapon_specialcarbine_mk2',
        label = 'Specialcarbine MK2',
        weapontype = 'Assault Rifle',
        ammotype = 'AMMO_RIFLE',
        damagereason = 'Ended / Rifled / Shot down / Floored',
    },
    weapon_stickybomb = {
        name = 'weapon_stickybomb',
        label = 'C4',
        weapontype = 'Throwable',
        ammotype = nil,
        damagereason = 'Bombed / Exploded / Detonated / Blew up',
    },
    weapon_stone_hatchet = {
        name = 'weapon_stone_hatchet',
        label = 'Stone Hatchet',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Knifed / Stabbed / Eviscerated',
    },
    weapon_stungun = {
        name = 'weapon_stungun',
        label = 'Taser',
        weapontype = 'Pistol',
        ammotype = 'AMMO_STUNGUN',
        damagereason = 'Died',
    },
    weapon_stungun_mp = {
        name = 'weapon_stungun_mp',
        label = 'Taser',
        weapontype = 'Pistol',
        ammotype = 'AMMO_STUNGUN',
        damagereason = 'Died',
    },
    weapon_switchblade = {
        name = 'weapon_switchblade',
        label = 'Switchblade',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Knifed / Stabbed / Eviscerated',
    },
    weapon_unarmed = {
        name = 'weapon_unarmed',
        label = 'Fists',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
    weapon_vintagepistol = {
        name = 'weapon_vintagepistol',
        label = 'Vintage Pistol',
        weapontype = 'Pistol',
        ammotype = 'AMMO_PISTOL',
        damagereason = 'Pistoled / Blasted / Plugged / Bust a cap in',
    },
    weapon_wrench = {
        name = 'weapon_wrench',
        label = 'Wrench',
        weapontype = 'Melee',
        ammotype = nil,
        damagereason = 'Melee killed / Whacked / Executed / Beat down / Murdered / Battered',
    },
}
KoraCoreSeed.legacyDamageCauses = {
    'gadget_parachute',
    'weapon_animal',
    'weapon_barbed_wire',
    'weapon_bleeding',
    'weapon_cougar',
    'weapon_drowning',
    'weapon_drowning_in_vehicle',
    'weapon_electric_fence',
    'weapon_exhaustion',
    'weapon_explosion',
    'weapon_fall',
    'weapon_fire',
    'weapon_heli_crash',
    'weapon_hit_by_water_cannon',
    'weapon_rammed_by_car',
    'weapon_run_over_by_car',
}
