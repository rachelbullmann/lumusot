if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Criatura: Aranha da Floresta (Spec 006 / 009)
-- Local: Borda da Floresta Sombria | Nível recomendado: 10–15

local mType = Game.createMonsterType("Aranha da Floresta")
local monster = {}

monster.description = "uma aranha da floresta"
monster.experience = 160
monster.outfit = {
	lookType = 38,
}

monster.health = 210
monster.maxHealth = 210
monster.race = "venom"
monster.corpse = 5977
monster.speed = 105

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
	{ name = "melee", interval = 2000, chance = 100, minDamage = -14, maxDamage = -38 },
	{ name = "combat", interval = 3000, chance = 25, type = COMBAT_EARTHDAMAGE, minDamage = -15, maxDamage = -30, range = 4, shootEffect = CONST_ANI_POISON, target = true },
}

monster.defenses = {
	defense = 18,
	armor = 12,
}

monster.loot = {
	{ id = LUMUSOT.ITEMS.COIN_PRATA, chance = 60000, maxCount = 3 },
	{ id = LUMUSOT.ITEMS.COIN_OURO, chance = 4000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.TEIA_RESISTENTE, chance = 25000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.FRASCO_VENENO, chance = 15000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.GRIMOIRE_SCINDERE, chance = 2000, maxCount = 1 },
}

mType:register(monster)
