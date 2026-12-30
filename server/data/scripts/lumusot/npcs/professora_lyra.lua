if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — NPC: Professora Lyra (Spec 005 Fase 2 — Aula de Defesa Arcana)
-- Ensina Exarmare (Nível 8+) e Torpor (Nível 12+) mediante entrega de ingredientes de treino
-- ou taxa de matrícula, usando o mesmo desbloqueio dos Grimórios (storages 60020 e 60022).

local internalNpcName = "Professora Lyra"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = "Professora Lyra, instrutora de Defesa Arcana da Academia de Aethelgard"
npcConfig.health = 100
npcConfig.maxHealth = 100
npcConfig.walkInterval = 1500
npcConfig.walkRadius = 2
npcConfig.outfit = {
	lookType = 138,
	lookHead = 78,
	lookBody = 94,
	lookLegs = 114,
	lookFeet = 79,
	lookAddons = 2,
}
npcConfig.flags = {
	floorchange = false,
}

local LESSONS = {
	exarmare = {
		spellKey = "EXARMARE",
		minLevel = 8,
		itemId = LUMUSOT.ITEMS.ASA_DIABRETE,
		itemCount = 2,
		itemName = "Asas de Diabrete",
	},
	torpor = {
		spellKey = "TORPOR",
		minLevel = 12,
		itemId = LUMUSOT.ITEMS.FRAGMENTO_SOMBRA,
		itemCount = 2,
		itemName = "Fragmentos de Sombra",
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
			npcHandler:say(string.format("Você já domina o feitiço %s!", meta.name), npc, creature)
			return true
		end
		if player:getLevel() < lesson.minLevel then
			npcHandler:say(
				string.format("Volte no nível %d para assistir à aula prática de %s.", lesson.minLevel, meta.name),
				npc,
				creature
			)
			return true
		end
		if player:getItemCount(lesson.itemId) < lesson.itemCount then
			npcHandler:say(
				string.format("Para concluir a aula de %s, traga %dx %s.", meta.name, lesson.itemCount, lesson.itemName),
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
		player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
		npcHandler:say(
			string.format("Excelente postura! Você concluiu a aula de Defesa Arcana e aprendeu %s.", meta.name),
			npc,
			creature
		)
		return true
	end

	return true
end

npcHandler:setMessage(
	MESSAGE_GREET,
	"Bem-vindo à sala de Defesa Arcana, |PLAYERNAME|! Posso ensinar as aulas práticas de {exarmare} (nível 8) e {torpor} (nível 12)."
)
npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

npcType:register(npcConfig)
