if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Criatura: Gnomo de Jardim (Spec 006 / 009)
-- Local: Jardins da Vila Arcana / Arredores | Nível recomendado: 3–6

local mType = Game.createMonsterType("Gnomo de Jardim")
local monster = {}

monster.description = "um gnomo de jardim"
monster.experience = 35
monster.outfit = {
	lookType = 61,
}

monster.health = 55
monster.maxHealth = 55
monster.race = "blood"
monster.corpse = 6002
monster.speed = 75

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
	{ name = "melee", interval = 2000, chance = 100, minDamage = 0, maxDamage = -14 },
}

monster.defenses = {
	defense = 8,
	armor = 4,
}

monster.loot = {
	{ id = LUMUSOT.ITEMS.COIN_COBRE, chance = 80000, maxCount = 14 },
	{ id = LUMUSOT.ITEMS.RAIZ_MANDRAGORA, chance = 18000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.BOLSA_ERVAS, chance = 12000, maxCount = 1 },
}

mType:register(monster)
