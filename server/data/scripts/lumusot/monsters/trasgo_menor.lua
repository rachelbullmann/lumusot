if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Criatura: Trasgo Menor (Spec 006 / 009)
-- Local: Cavernas / Passagem Subterrânea | Nível recomendado: 14–18

local mType = Game.createMonsterType("Trasgo Menor")
local monster = {}

monster.description = "um trasgo menor"
monster.experience = 320
monster.outfit = {
	lookType = 15,
}

monster.health = 420
monster.maxHealth = 420
monster.race = "blood"
monster.corpse = 5960
monster.speed = 80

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
	{ name = "melee", interval = 2200, chance = 100, minDamage = -22, maxDamage = -58 },
}

monster.defenses = {
	defense = 22,
	armor = 18,
}

monster.loot = {
	{ id = LUMUSOT.ITEMS.COIN_PRATA, chance = 75000, maxCount = 5 },
	{ id = LUMUSOT.ITEMS.COIN_OURO, chance = 8000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.CLAVA_MADEIRA, chance = 18000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.PELE_GROSSA, chance = 22000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.POCAO_VIDA_MEDIA, chance = 12000, maxCount = 1 },
	{ id = LUMUSOT.ITEMS.GRIMOIRE_SCUTUM, chance = 2000, maxCount = 1 },
}

mType:register(monster)
