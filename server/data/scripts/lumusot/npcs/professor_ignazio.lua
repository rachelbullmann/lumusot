if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — NPC: Professor Ignazio (Spec 005 Fase 2 — Aula de Feitiços Elementais)
-- Ensina Ignis (Nível 10+) e Glacies (Nível 16+) via aula prática.

local internalNpcName = "Professor Ignazio"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = "Professor Ignazio, mestre de Feitiços Elementais de Aethelgard"
npcConfig.health = 100
npcConfig.maxHealth = 100
npcConfig.walkInterval = 1500
npcConfig.walkRadius = 2
npcConfig.outfit = {
	lookType = 130,
	lookHead = 94,
	lookBody = 79,
	lookLegs = 114,
	lookFeet = 114,
	lookAddons = 2,
}
npcConfig.flags = {
	floorchange = false,
}

local LESSONS = {
	ignis = {
		spellKey = "IGNIS",
		minLevel = 10,
		itemId = LUMUSOT.ITEMS.ESCAMA_MAGICA,
		itemCount = 1,
		itemName = "Escama Mágica",
	},
	glacies = {
		spellKey = "GLACIES",
		minLevel = 16,
		itemId = LUMUSOT.ITEMS.ESSENCIA_FRIO,
		itemCount = 2,
		itemName = "Essências de Frio",
	},
}

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)

npcType.onThink = function(npc, interval)
	npcHandler:onThink(npc, interval)
end
npcType.onAppear = function(npc, creature)
	npcHandler:onAppear(npc, creature)
end
npcType.onDisappear = function(npc, creature)
	npcHandler:onDisappear(npc, creature)
end
npcType.onMove = function(npc, creature, fromPosition, toPosition)
	npcHandler:onMove(npc, creature, fromPosition, toPosition)
end
npcType.onSay = function(npc, creature, type, message)
	npcHandler:onSay(npc, creature, type, message)
end
npcType.onCloseChannel = function(npc, creature)
	npcHandler:onCloseChannel(npc, creature)
end

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	if not player or not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local msg = message:lower()
	local lesson = LESSONS[msg]
	if lesson then
		local meta = LUMUSOT.SPELLS_META[lesson.spellKey]
		if LUMUSOT.hasLearnedSpell(player, lesson.spellKey) then
			npcHandler:say(string.format("Você já domina %s!", meta.name), npc, creature)
			return true
		end
		if player:getLevel() < lesson.minLevel then
			npcHandler:say(
				string.format("Você precisa ser nível %d para canalizar %s com segurança.", lesson.minLevel, meta.name),
				npc,
				creature
			)
			return true
		end
		if player:getItemCount(lesson.itemId) < lesson.itemCount then
			npcHandler:say(
				string.format("Para a aula prática de %s, traga %dx %s.", meta.name, lesson.itemCount, lesson.itemName),
				npc,
				creature
			)
			return true
		end

		player:removeItem(lesson.itemId, lesson.itemCount)
		LUMUSOT.learnSpell(player, lesson.spellKey)
		if LUMUSOT.syncClient then
			LUMUSOT.syncClient(player)
		end
		player:getPosition():sendMagicEffect(CONST_ME_FIREAREA)
		npcHandler:say(
			string.format("Canalização impecável! Você aprendeu o feitiço elemental %s.", meta.name),
			npc,
			creature
		)
		return true
	end

	return true
end

npcHandler:setMessage(
	MESSAGE_GREET,
	"Saudações, |PLAYERNAME|! Nas aulas de Feitiços Elementais ensino {ignis} (nível 10) e {glacies} (nível 16)."
)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcType:register(npcConfig)
