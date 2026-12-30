if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Criatura: Serpente das Sombras (Spec 006 / 009)
-- Local: Câmara / Esgoto Profundo de Aethelgard | Nível recomendado: 16–22

local mType = Game.createMonsterType("Serpente das Sombras")
local monster = {}

monster.description = "uma serpente das sombras"
monster.experience = 350
monster.outfit = {
	lookType = 220,
}

monster.health = 380
monster.maxHealth = 380
monster.race = "venom"
monster.corpse = 6061
monster.speed = 115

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
	{ name = "melee", interval = 2000, chance = 100, minDamage = -20, maxDamage = -52 },
	{ name = "combat", interval = 3000, chance = 30, type = COMBAT_EARTHDAMAGE, minDamage = -24, maxDamage = -48, range = 5, shootEffect = CONST_ANI_POISON, target = true },
}

monster.defenses = {
	defense = 24,
	armor = 16,
}

monster.loot = {
	{ id = LUMUSOT.ITEMS.COIN_PRATA, chance = 80000, maxCount = 6 },
	{ id = LUMUSOT.ITEMS.COIN_OURO, chance = 12000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.ESCAMA_MAGICA, chance = 20000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.PRESA_VENENOSA, chance = 18000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.GRIMOIRE_IGNIS, chance = 1500, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.GRIMOIRE_GLACIES, chance = 1500, maxCount = 1 },
}

mType:register(monster)
