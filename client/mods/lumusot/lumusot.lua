-- LumusOT — Módulo OTClient (Painel Arcano, Ordem/Vocação/Promotion e Barra de Feitiços)
-- Comunicação com o servidor via ExtendedOpcode 201 (JSON)

local OPCODE_LUMUSOT_SYNC = 215
local lumusotWindow = nil
local lumusotButton = nil

local SPELL_BUTTONS = {
	SANARE = "btnSanare",
	EXARMARE = "btnExarmare",
	IGNIS = "btnIgnis",
	TORPOR = "btnTorpor",
	SCUTUM = "btnScutum",
	SCINDERE = "btnScindere",
	GLACIES = "btnGlacies",
	SALUS = "btnSalus",
}

local function updateHudFromPayload(data)
	if not lumusotWindow or type(data) ~= "table" then
		return
	end

	local orderLabel = lumusotWindow:getChildById("orderLabel")
	local vocationLabel = lumusotWindow:getChildById("vocationLabel")
	local promotionLabel = lumusotWindow:getChildById("promotionLabel")

	if orderLabel and data.orderName then
		orderLabel:setText("Ordem: " .. data.orderName)
	end
	if vocationLabel and data.vocationName then
		vocationLabel:setText("Arquétipo: " .. data.vocationName)
	end
	if promotionLabel and data.promotionName then
		promotionLabel:setText("Especialização: " .. data.promotionName)
	end

	local spellsGrid = lumusotWindow:getChildById("spellsGrid")
	if spellsGrid and type(data.spells) == "table" then
		for key, widgetId in pairs(SPELL_BUTTONS) do
			local btn = spellsGrid:getChildById(widgetId)
			if btn then
				local learned = data.spells[key] == true
				btn:setEnabled(learned)
			end
		end
	end
end

local function onExtendedOpcode(protocol, opcode, buffer)
	if opcode ~= OPCODE_LUMUSOT_SYNC then
		return
	end
	if not json or not json.decode then
		return
	end
	local ok, decoded = pcall(json.decode, buffer)
	if ok and type(decoded) == "table" then
		updateHudFromPayload(decoded)
	end
end

function init()
	lumusotWindow = g_ui.displayUI("lumusot")
	lumusotWindow:hide()

	if modules.client_topmenu and modules.client_topmenu.addRightGameToggleButton then
		lumusotButton = modules.client_topmenu.addRightGameToggleButton(
			"lumusotButton",
			tr("LumusOT — Painel Arcano (Ctrl+L)"),
			"/images/topbuttons/spelllist",
			toggle
		)
		lumusotButton:setOn(false)
	end

	g_keyboard.bindKeyDown("Ctrl+L", toggle)
	ProtocolGame.registerExtendedOpcode(OPCODE_LUMUSOT_SYNC, onExtendedOpcode)
end

function terminate()
	ProtocolGame.unregisterExtendedOpcode(OPCODE_LUMUSOT_SYNC)
	g_keyboard.unbindKeyDown("Ctrl+L")

	if lumusotButton then
		lumusotButton:destroy()
		lumusotButton = nil
	end
	if lumusotWindow then
		lumusotWindow:destroy()
		lumusotWindow = nil
	end
end

function show()
	if not lumusotWindow then
		return
	end
	lumusotWindow:show()
	lumusotWindow:raise()
	lumusotWindow:focus()
	if lumusotButton then
		lumusotButton:setOn(true)
	end
end

function hide()
	if not lumusotWindow then
		return
	end
	lumusotWindow:hide()
	if lumusotButton then
		lumusotButton:setOn(false)
	end
end

function toggle()
	if not lumusotWindow then
		return
	end
	if lumusotWindow:isVisible() then
		hide()
	else
		show()
	end
end

function castSpell(words)
	if not g_game.isOnline() then
		return
	end
	g_game.talk(words)
end

function distill(recipe)
	if not g_game.isOnline() then
		return
	end
	g_game.talk("!destilar " .. recipe)
end
