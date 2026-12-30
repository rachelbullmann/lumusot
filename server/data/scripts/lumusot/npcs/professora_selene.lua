if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — NPC: Professora Selene (Spec 005 Fase 2 — Aula de Herbalismo e Proteção)
-- Ensina Scutum (Nível 12+) e Salus (Nível 18+) via aula prática.

local internalNpcName = "Professora Selene"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = "Professora Selene, instrutora de Herbalismo e Proteção da Academia de Aethelgard"
npcConfig.health = 100
npcConfig.maxHealth = 100
npcConfig.walkInterval = 1500
npcConfig.walkRadius = 2
npcConfig.outfit = {
	lookType = 140,
	lookHead = 81,
	lookBody = 100,
	lookLegs = 85,
	lookFeet = 114,
	lookAddons = 1,
}
npcConfig.flags = {
	floorchange = false,
}

local LESSONS = {
	scutum = {
		spellKey = "SCUTUM",
		minLevel = 12,
		itemId = LUMUSOT.ITEMS.PELE_GROSSA,
		itemCount = 2,
		itemName = "Peles Grossas",
	},
	salus = {
		spellKey = "SALUS",
		minLevel = 18,
		itemId = LUMUSOT.ITEMS.RAIZ_MANDRAGORA,
		itemCount = 3,
		itemName = "Raízes de Mandrágora",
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
				string.format("Volte no nível %d para aprender %s.", lesson.minLevel, meta.name),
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
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_GREEN)
		npcHandler:say(
			string.format("Maravilha! Você concluiu a aula de Herbalismo e aprendeu %s.", meta.name),
			npc,
			creature
		)
		return true
	end

	return true
end

npcHandler:setMessage(
	MESSAGE_GREET,
	"Bem-vindo à Estufa de Aethelgard, |PLAYERNAME|! Ensino {scutum} (nível 12) e {salus} (nível 18)."
)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcType:register(npcConfig)
