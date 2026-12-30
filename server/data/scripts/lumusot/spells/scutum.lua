if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Feitiço: Scutum (Spec 002 / 005 / 009)
-- Escudo temporário que absorve dano por alguns segundos. Bônus leve para Ordem de Solis.

local spell = Spell("instant")

function spell.onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if player and not LUMUSOT.hasLearnedSpell(player, "SCUTUM") then
		player:sendCancelMessage("Você precisa aprender o feitiço Scutum primeiro.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	local durationMs = 6000
	if player then
		local bonus = LUMUSOT.getOrderPassiveMultiplier(player, "defense_scutum")
		durationMs = math.floor(durationMs * bonus)
	end

	local shield = Condition(CONDITION_MANASHIELD)
	shield:setParameter(CONDITION_PARAM_TICKS, durationMs)
	creature:addCondition(shield)
	creature:getPosition():sendMagicEffect(CONST_ME_MAGIC_BLUE)
	return true
end

spell:id(2004)
spell:name("Scutum")
spell:words("scutum")
spell:group("support")
spell:level(12)
spell:mana(40)
spell:isSelfTarget(true)
spell:cooldown(8000)
spell:groupCooldown(2000)
spell:register()
