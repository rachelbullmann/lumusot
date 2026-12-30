if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Criatura: Dementador Menor (Spec 006 / 009)
-- Local: Fronteira da Floresta Sombria / Lago Nebuloso | Nível recomendado: 20+

local mType = Game.createMonsterType("Dementador Menor")
local monster = {}

monster.description = "um dementador menor"
monster.experience = 550
monster.outfit = {
	lookType = 235,
}

monster.health = 650
monster.maxHealth = 650
monster.race = "undead"
monster.corpse = 6310
monster.speed = 110

monster.flags = {
	summonable = false,
	attackable = true,
	hostile = true,
	convinceable = false,
	illusionable = false,
	canPushItems = true,
	canPushCreatures = true,
	targetDistance = 1,
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = -28, maxDamage = -68 },
	{ name = "combat", interval = 3000, chance = 30, type = COMBAT_ICEDAMAGE, minDamage = -30, maxDamage = -65, range = 5, effect = CONST_ME_ICEAREA, target = true },
	{ name = "combat", interval = 4500, chance = 20, type = COMBAT_LIFEDRAIN, minDamage = -20, maxDamage = -45, range = 4, effect = CONST_ME_MORTAREA, target = true },
}

monster.defenses = {
	defense = 28,
	armor = 22,
}

monster.loot = {
	{ id = LUMUSOT.ITEMS.COIN_PRATA, chance = 85000, maxCount = 8 },
	{ id = LUMUSOT.ITEMS.COIN_OURO, chance = 20000, maxCount = 2 },
	{ id = LUMUSOT.ITEMS.MANTO_RASGADO, chance = 22000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.ESSENCIA_FRIO, chance = 18000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.GEMA_DA_ALMA, chance = 5000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.GRIMOIRE_SALUS, chance = 1000, maxCount = 1 },
}

mType:register(monster)
