if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Criatura: Rato Mágico (Spec 006 / 009)
-- Local: Vila Arcana / Esgotos | Nível recomendado: 1–4

local mType = Game.createMonsterType("Rato Magico")
local monster = {}

monster.description = "um rato mágico"
monster.experience = 15
monster.outfit = {
	lookType = 21,
}

monster.health = 25
monster.maxHealth = 25
monster.race = "blood"
monster.corpse = 2813
monster.speed = 65

monster.flags = {
	summonable = false,
	attackable = true,
	hostile = true,
	convinceable = false,
	illusionable = true,
	canPushItems = false,
	canPushCreatures = false,
	targetDistance = 1,
}

monster.attacks = {
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -8 },
}

monster.defenses = {
	defense = 5,
	armor = 2,
}

monster.loot = {
	{ id = LUMUSOT.ITEMS.COIN_COBRE, chance = 75000, maxCount = 8 },
	{ id = LUMUSOT.ITEMS.QUEIJO_MAGICO, chance = 30000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.PO_DE_RATO, chance = 20000, maxCount = 1 },
}

mType:register(monster)
