if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Feitiço: Salus (Spec 002 / 005 / 009)
-- Cura em alvo aliado ou área pequena ao redor do conjurador. Bônus leve para Ordem de Terra.

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_HEALING)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_MAGIC_GREEN)
combat:setParameter(COMBAT_PARAM_AGGRESSIVE, false)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

function onGetFormulaValues(player, level, magicLevel)
	local min = (level / 5) + (magicLevel * 3.2) + 40
	local max = (level / 5) + (magicLevel * 4.6) + 65
	local bonus = LUMUSOT.getOrderPassiveMultiplier(player, "healing_potions")
	return min * bonus, max * bonus
end

combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local spell = Spell("instant")

function spell.onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if player and not LUMUSOT.hasLearnedSpell(player, "SALUS") then
		player:sendCancelMessage("Você precisa aprender o feitiço Salus primeiro.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	return combat:execute(creature, variant)
end

spell:id(2008)
spell:name("Salus")
spell:words("salus")
spell:group("healing")
spell:level(18)
spell:mana(60)
spell:isSelfTarget(true)
spell:cooldown(6000)
spell:groupCooldown(2000)
spell:register()
