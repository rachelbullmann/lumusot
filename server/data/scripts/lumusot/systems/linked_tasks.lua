if not LUMUSOT then
	dofile(DATA_DIRECTORY .. "/scripts/lumusot/lib/lumusot_constants.lua")
end

-- LumusOT — Sistema de Linked Tasks (Inspirado no RubinOT | Benchmark de Retenção)
-- Progressão encadeada automática usando as 8 criaturas da Spec 006.
-- Storages reservados: 60040 (etapa atual 1..8), 60041 (abates na etapa atual), 60042 (pontos de task).

local STORAGE_TASK_STAGE = 60040
local STORAGE_TASK_KILLS = 60041
local STORAGE_TASK_POINTS = 60042

local LINKED_TASKS = {
	[1] = { monster = "rato magico", label = "Rato Mágico", required = 15, rewardXp = 400, rewardCoins = 100 },
	[2] = { monster = "gnomo de jardim", label = "Gnomo de Jardim", required = 20, rewardXp = 900, rewardCoins = 200 },
	[3] = { monster = "diabrete", label = "Diabrete", required = 25, rewardXp = 1800, rewardCoins = 350 },
	[4] = { monster = "bicho-papao", label = "Bicho-Papão", required = 25, rewardXp = 3200, rewardCoins = 500 },
	[5] = { monster = "aranha da floresta", label = "Aranha da Floresta", required = 30, rewardXp = 5500, rewardCoins = 800 },
	[6] = { monster = "trasgo menor", label = "Trasgo Menor", required = 30, rewardXp = 9500, rewardCoins = 1200 },
	[7] = { monster = "serpente das sombras", label = "Serpente das Sombras", required = 35, rewardXp = 14000, rewardCoins = 1800 },
	[8] = { monster = "dementador menor", label = "Dementador Menor", required = 40, rewardXp = 25000, rewardCoins = 3000 },
}

local function getStage(player)
	local stage = player:getStorageValue(STORAGE_TASK_STAGE)
	if stage < 1 then
		player:setStorageValue(STORAGE_TASK_STAGE, 1)
		player:setStorageValue(STORAGE_TASK_KILLS, 0)
		return 1
	end
	return stage
end

local taskKillEvent = CreatureEvent("LumusOTLinkedTasksKill")

function taskKillEvent.onKill(player, target)
	if not player or not player:isPlayer() or not target or not target:isMonster() then
		return true
	end

	local stage = getStage(player)
	local task = LINKED_TASKS[stage]
	if not task then
		return true
	end

	if target:getName():lower() ~= task.monster then
		return true
	end

	local kills = math.max(0, player:getStorageValue(STORAGE_TASK_KILLS)) + 1
	player:setStorageValue(STORAGE_TASK_KILLS, kills)

	if kills >= task.required then
		player:addExperience(task.rewardXp, true)
		player:addMoney(task.rewardCoins)
		local pts = math.max(0, player:getStorageValue(STORAGE_TASK_POINTS)) + 10
		player:setStorageValue(STORAGE_TASK_POINTS, pts)
		player:setStorageValue(STORAGE_TASK_STAGE, stage + 1)
		player:setStorageValue(STORAGE_TASK_KILLS, 0)
		player:getPosition():sendMagicEffect(CONST_ME_FIREWORK_BLUE)

		local nextTask = LINKED_TASKS[stage + 1]
		if nextTask then
			player:sendTextMessage(
				MESSAGE_EVENT_ADVANCE,
				string.format(
					"[Linked Task %d/8 Concluída!] +%d XP, +%d moedas de cobre e +10 pontos! Próxima: %dx %s.",
					stage,
					task.rewardXp,
					task.rewardCoins,
					nextTask.required,
					nextTask.label
				)
			)
		else
			player:sendTextMessage(
				MESSAGE_EVENT_ADVANCE,
				string.format(
					"[Linked Tasks do MVP 100%% Concluídas!] +%d XP, +%d moedas de cobre. Total de pontos: %d.",
					task.rewardXp,
					task.rewardCoins,
					pts
				)
			)
		end
	elseif kills % 5 == 0 or kills == 1 then
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("[Linked Task %d/8] %s: %d/%d", stage, task.label, kills, task.required)
		)
	end

	return true
end

taskKillEvent:register()

local taskLoginEvent = CreatureEvent("LumusOTLinkedTasksLogin")

function taskLoginEvent.onLogin(player)
	player:registerEvent("LumusOTLinkedTasksKill")
	getStage(player)
	return true
end

taskLoginEvent:register()

local tasksTalk = TalkAction("!tasks")

function tasksTalk.onSay(player, words, param)
	local stage = getStage(player)
	local task = LINKED_TASKS[stage]
	local pts = math.max(0, player:getStorageValue(STORAGE_TASK_POINTS))

	if not task then
		player:sendTextMessage(
			MESSAGE_STATUS_CONSOLE_BLUE,
			string.format("[LumusOT Linked Tasks] Todas as 8 etapas do MVP concluídas! Pontos acumulados: %d.", pts)
		)
		return false
	end

	local kills = math.max(0, player:getStorageValue(STORAGE_TASK_KILLS))
	player:sendTextMessage(
		MESSAGE_STATUS_CONSOLE_BLUE,
		string.format(
			"[LumusOT Linked Task %d/8] Alvo: %s (%d/%d) | Recompensa: +%d XP e +%d cobre | Pontos: %d",
			stage,
			task.label,
			kills,
			task.required,
			task.rewardXp,
			task.rewardCoins,
			pts
		)
	)
	return false
end

tasksTalk:separator(" ")
tasksTalk:groupType("normal")
tasksTalk:register()
