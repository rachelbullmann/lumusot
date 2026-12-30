if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Criatura: Diabrete (Spec 006 / 009)
-- Local: Pátio Externo de Aethelgard / Torre Leste | Nível recomendado: 6–10

local mType = Game.createMonsterType("Diabrete")
local monster = {}

monster.description = "um diabrete travesso"
monster.experience = 65
monster.outfit = {
	lookType = 237,
}

monster.health = 95
monster.maxHealth = 95
monster.race = "blood"
monster.corpse = 6364
monster.speed = 95

monster.flags = {
	summonable = false,
	attackable = true,
	hostile = true,
	convinceable = false,
	illusionable = false,
	canPushItems = true,
	canPushCreatures = false,
	targetDistance = 1,
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -5, maxDamage = -22 },
	{ name = "combat", interval = 3000, chance = 20, type = COMBAT_ENERGYDAMAGE, minDamage = -8, maxDamage = -18, range = 4, shootEffect = CONST_ANI_ENERGY, target = true },
}

monster.defenses = {
	defense = 12,
	armor = 7,
}

monster.loot = {
	{ id = LUMUSOT.ITEMS.COIN_COBRE, chance = 80000, maxCount = 24 },
	{ id = LUMUSOT.ITEMS.COIN_PRATA, chance = 15000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.ASA_DIABRETE, chance = 22000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.POCAO_MANA_MENOR, chance = 10000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.GRIMOIRE_EXARMARE, chance = 2000, maxCount = 1 },
}

mType:register(monster)
