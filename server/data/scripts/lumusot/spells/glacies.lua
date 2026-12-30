if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Feitiço: Glacies (Spec 002 / 005 / 009)
-- Dano de gelo em área pequena + redução de velocidade (slow).

local combat = Combat()
combat:setParameter(COMBAT_PARAM_TYPE, COMBAT_ICEDAMAGE)
combat:setParameter(COMBAT_PARAM_EFFECT, CONST_ME_ICEAREA)
combat:setArea(createCombatArea(AREA_CIRCLE2X2))

local slowCondition = Condition(CONDITION_PARALYZE)
slowCondition:setParameter(CONDITION_PARAM_TICKS, 4000)
slowCondition:setFormula(-0.45, 0, -0.45, 0)
combat:addCondition(slowCondition)

function onGetFormulaValues(player, level, magicLevel)
	local min = (level / 5) + (magicLevel * 2.1) + 25
	local max = (level / 5) + (magicLevel * 3.1) + 42
	return -min, -max
end

combat:setCallback(CALLBACK_PARAM_LEVELMAGICVALUE, "onGetFormulaValues")

local spell = Spell("instant")

function spell.onCastSpell(creature, variant)
	local player = creature:getPlayer()
	if player and not LUMUSOT.hasLearnedSpell(player, "GLACIES") then
		player:sendCancelMessage("Você precisa aprender o feitiço Glacies primeiro.")
		player:getPosition():sendMagicEffect(CONST_ME_POFF)
		return false
	end

	return combat:execute(creature, variant)
end

spell:id(2007)
spell:name("Glacies")
spell:words("glacies")
spell:group("attack")
spell:level(16)
spell:mana(50)
spell:range(4)
spell:needTarget(true)
spell:blockWalls(true)
spell:cooldown(6000)
spell:groupCooldown(2000)
spell:register()
