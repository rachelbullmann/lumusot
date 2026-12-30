if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Sistema de Leitura de Grimórios (Specs 002, 005 e 009)
-- Permite desbloquear os feitiços iniciais via item consumível (Grimório),
-- gravando na faixa de storages 60020–60039 e impedindo uso duplicado.

local grimoireAction = Action()

local GRIMOIRE_TO_SPELL = {
	[LUMUSOT.ITEMS.GRIMOIRE_EXARMARE] = "EXARMARE",
	[LUMUSOT.ITEMS.GRIMOIRE_IGNIS] = "IGNIS",
	[LUMUSOT.ITEMS.GRIMOIRE_TORPOR] = "TORPOR",
	[LUMUSOT.ITEMS.GRIMOIRE_SCUTUM] = "SCUTUM",
	[LUMUSOT.ITEMS.GRIMOIRE_SANARE] = "SANARE",
	[LUMUSOT.ITEMS.GRIMOIRE_SCINDERE] = "SCINDERE",
	[LUMUSOT.ITEMS.GRIMOIRE_GLACIES] = "GLACIES",
	[LUMUSOT.ITEMS.GRIMOIRE_SALUS] = "SALUS",
}

function grimoireAction.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local spellKey = GRIMOIRE_TO_SPELL[item:getId()]
	if not spellKey then
		return false
	end

	local meta = LUMUSOT.SPELLS_META[spellKey]
	if not meta then
		return false
	end

	if LUMUSOT.hasLearnedSpell(player, spellKey) then
		player:sendCancelMessage(string.format("Você já domina o feitiço %s.", meta.name))
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return true
	end

	if player:getLevel() < meta.level then
		player:sendCancelMessage(
			string.format("Você precisa ser nível %d para decifrar o Grimório de %s.", meta.level, meta.name)
		)
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return true
	end

	LUMUSOT.learnSpell(player, spellKey)
	item:remove(1)
	player:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	player:sendTextMessage(
		MESSAGE_EVENT_ADVANCE,
		string.format("Você decifrou o grimório e aprendeu o feitiço %s (pronuncie '%s').", meta.name, meta.words)
	)
	return true
end

for itemId, _ in pairs(GRIMOIRE_TO_SPELL) do
	grimoireAction:id(itemId)
end

grimoireAction:register()
