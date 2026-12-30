if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Criatura: Bicho-Papão (Spec 006 / 009)
-- Local: Porões de Aethelgard / Salas Abandonadas | Nível recomendado: 8–12

local mType = Game.createMonsterType("Bicho-Papao")
local monster = {}

monster.description = "um bicho-papão"
monster.experience = 110
monster.outfit = {
	lookType = 48,
}

monster.health = 150
monster.maxHealth = 150
monster.race = "undead"
monster.corpse = 5993
monster.speed = 90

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
	{ name = "melee", interval = 2000, chance = 100, minDamage = -10, maxDamage = -30 },
	{ name = "combat", interval = 3500, chance = 25, type = COMBAT_DEATHDAMAGE, minDamage = -12, maxDamage = -26, range = 4, effect = CONST_ME_MORTAREA, target = true },
}

monster.defenses = {
	defense = 15,
	armor = 10,
}

monster.loot = {
	{ id = LUMUSOT.ITEMS.COIN_COBRE, chance = 80000, maxCount = 35 },
	{ id = LUMUSOT.ITEMS.COIN_PRATA, chance = 25000, maxCount = 2 },
	{ id = LUMUSOT.ITEMS.FRAGMENTO_SOMBRA, chance = 20000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.ANEL_DE_FOCO, chance = 5000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.GRIMOIRE_TORPOR, chance = 2000, maxCount = 1 },
}

mType:register(monster)
