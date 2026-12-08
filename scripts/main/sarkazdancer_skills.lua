local SHADOWSTEP_TIMER = "sarkazdancer_shadowfire_cd"
local MOONDANCE_TIMER = "sarkazdancer_moondance_cd"
local DANCE_SOUND_EVENT = "sarkazdancer_moon/music/moonmusic"
local DANCE_SOUND_HANDLE = "sarkazdancer_moondance_bgm"
local DANCE_ANIMATION_MULTIPLIER = 0.8
local INVITE_DISTANCE = 6
local ACCEPT_DISTANCE = 1.5
local SHADOWSTEP_DISTANCE = 32
local WAIT_TIMEOUT = 10
local TEST_INVITE_DELAY = 1

local TEST_WILSON_TAG = "sarkazdancer_moondance_test_wilson"
local WAITING_TAG = "sarkazdancer_moondance_waiting"

local FinishDance
local EndWaiting
local AcceptWaitingDance
local InviteWaitingDance
local BeginWaiting

local function IsValidEntity(inst)
	return type(inst) == "table"
		and type(inst.IsValid) == "function"
		and inst:IsValid()
end

local function IsAlivePlayer(inst)
	return IsValidEntity(inst)
		and inst:HasTag("player")
		and not inst:HasTag("playerghost")
		and inst.components.health ~= nil
		and not inst.components.health:IsDead()
end

local function DisableDancePlayerCollisions(inst)
	if inst ~= nil and inst.Physics ~= nil then
		inst.Physics:ClearCollidesWith(COLLISION.CHARACTERS)
	end
end

local function RestoreDancePlayerCollisions(inst)
	if inst ~= nil and inst.Physics ~= nil then
		inst.Physics:Stop()
		inst.Physics:CollidesWith(COLLISION.CHARACTERS)
		inst.Physics:Teleport(inst.Transform:GetWorldPosition())
	end
end

local function CanDance(inst)
	return IsAlivePlayer(inst)
		and inst._sarkazdancer_dance_session == nil
		and (inst.components.rider == nil or not inst.components.rider:IsRiding())
		and (inst.sg == nil or not inst.sg:HasStateTag("busy"))
end

local function CanAcceptDance(inst)
	return IsAlivePlayer(inst)
		and inst._sarkazdancer_dance_session == nil
		and (inst.components.rider == nil or not inst.components.rider:IsRiding())
		and (inst.sg == nil
			or not inst.sg:HasStateTag("busy")
			or (inst.sg.currentstate ~= nil and inst.sg.currentstate.name == "doshortaction"))
end

local function EnsureTimer(inst)
	if inst.components.timer == nil then
		inst:AddComponent("timer")
	end
	return inst.components.timer
end

local function SetCooldown(inst, timer_name, duration, netvar)
	local timer = EnsureTimer(inst)
	if timer:TimerExists(timer_name) then
		timer:StopTimer(timer_name)
	end
	timer:StartTimer(timer_name, duration)
	if netvar ~= nil then
		netvar:set(GetTime() + duration)
	end
end

local function SyncCooldown(inst, timer_name, netvar)
	if netvar == nil then
		return
	end
	local timer = inst.components.timer
	if timer ~= nil and timer:TimerExists(timer_name) then
		netvar:set(GetTime() + timer:GetTimeLeft(timer_name))
	else
		netvar:set(0)
	end
end

local function DoShadowFire(doer, x, z, rot)
	local fire = SpawnPrefab("sarkazdancer_shadow_flame")
	if fire ~= nil then
		fire.Transform:SetRotation(rot)
		fire.Transform:SetPosition(x, 0, z)
		fire:settarget(nil, 50, doer)
	end
end

local function SpawnSkyLight(session)
	if session.ended then
		return
	end

	local x, z, count = 0, 0, 0
	for _, member in ipairs(session.members) do
		local player = member.player
		if player ~= nil and player:IsValid() then
			local px, _, pz = player.Transform:GetWorldPosition()
			x = x + px
			z = z + pz
			count = count + 1
		end
	end
	if count == 0 then
		return
	end

	local light = session.sky_light
	if light == nil or not light:IsValid() then
		light = SpawnPrefab("booklight")
		session.sky_light = light
	end
	if light ~= nil then
		light.Transform:SetPosition(x / count, 0, z / count)
	end
end

local function SendDanceClientEvent(player, event_name, ...)
	if player ~= nil and player.userid ~= nil then
		SendModRPCToClient(GetClientModRPC("sarkazdancer", event_name), player.userid, ...)
	end
end

local function ClearWaitingInvitee(waiting)
	local invitee = waiting ~= nil and waiting.invitee or nil
	if invitee ~= nil then
		SendDanceClientEvent(invitee, "moondance_invitation_cancel",
			waiting.inviter)
		waiting.invitee = nil
	end
end

local function RemoveSessionCallbacks(session)
	for _, member in ipairs(session.members) do
		local player = member.player
		if player ~= nil and player:IsValid() then
			player._sarkazdancer_dance_session = nil
			player:RemoveTag("sarkazdancer_moondancing")
		end
	end
end

FinishDance = function(session, completed, exiting_player)
	if session == nil or session.ended then
		return
	end
	session.ended = true

	if session.tick_task ~= nil then
		session.tick_task:Cancel()
	end
	if session.light_task ~= nil then
		session.light_task:Cancel()
	end
	if session.position_task ~= nil then
		session.position_task:Cancel()
	end
	if session.sky_light ~= nil and session.sky_light:IsValid() then
		session.sky_light:FadeOut()
	end

	for _, member in ipairs(session.members) do
		local player = member.player
		if player ~= nil and player:IsValid() then
			local emitter = player.SoundEmitter
			if emitter ~= nil then
				emitter:KillSound(DANCE_SOUND_HANDLE)
			end

			if player ~= exiting_player and IsAlivePlayer(player) and player.sg ~= nil
				and player.sg:HasStateTag("sarkazdancer_moondance") then
				player.sg:GoToState(member.post_state)
			end
		end
	end

	if completed and session.partner ~= nil and session.partner:IsValid()
		and session.partner.components.debuffable ~= nil then
		session.partner.components.debuffable:AddDebuff(
			"sarkazdancer_honey_crystal_buff", "sarkazdancer_honey_crystal_buff")
	end

	RemoveSessionCallbacks(session)
end

local function CancelDanceFor(player)
	if player ~= nil then
		FinishDance(player._sarkazdancer_dance_session, false)
	end
end

local function StopDanceForMovement(player)
	if player ~= nil then
		local session = player._sarkazdancer_dance_session
		FinishDance(session, true, player)
		if player.sg ~= nil and player.sg:HasStateTag("sarkazdancer_moondance") then
			player.sg:GoToState("idle")
		end
	end
end

local function SetDancePosition(player, x, y, z)
	player.components.locomotor:Stop()
	if player.Physics ~= nil then
		player.Physics:Stop()
		player.Physics:Teleport(x, y, z)
	else
		player.Transform:SetPosition(x, y, z)
	end
end

local function SyncDancePositions(session)
	local inviter = session.inviter
	local partner = session.partner
	if session.ended or not IsAlivePlayer(inviter) or not IsAlivePlayer(partner) then
		return
	end

	local x, y, z = inviter.Transform:GetWorldPosition()
	local px, py, pz = partner.Transform:GetWorldPosition()
	if px ~= x or py ~= y or pz ~= z then
		SetDancePosition(partner, x, y, z)
	end
end

local function DanceTick(session)
	if session.ended then
		return
	end

	for _, member in ipairs(session.members) do
		local player = member.player
		if not IsAlivePlayer(player) or player.components.hunger == nil then
			FinishDance(session, false)
			return
		end
	end

	for _, member in ipairs(session.members) do
		local player = member.player
		if player.components.hunger.current >= 1 then
			player.components.hunger:DoDelta(-1, true)
			player.components.health:DoDelta(4, false, "sarkazdancer_moondance")
			if player.components.sanity ~= nil then
				player.components.sanity:DoDelta(2, true)
			end
		end
	end
end

local function StartDance(inviter, partner)
	local session = {
		inviter = inviter,
		partner = partner,
		members = {
			{
				player = inviter,
				dance_state = "sarkazdancer_moondance_inviter",
				post_state = "sarkazdancer_moondance_inviter_pst",
			},
		},
	}
	if partner ~= nil then
		table.insert(session.members, {
			player = partner,
			dance_state = "sarkazdancer_moondance_partner",
			post_state = "sarkazdancer_moondance_partner_pst",
		})
	end

	if partner ~= nil then
		for _, member in ipairs(session.members) do
			DisableDancePlayerCollisions(member.player)
		end
		SetDancePosition(partner, inviter.Transform:GetWorldPosition())
		session.position_task = inviter:DoPeriodicTask(0, function()
			SyncDancePositions(session)
		end)
	end
	local flag = true
	for _, member in ipairs(session.members) do
		local player = member.player
		player._sarkazdancer_dance_session = session
		player:AddTag("sarkazdancer_moondancing")
		player.components.locomotor:Stop()
		player.sg:GoToState(member.dance_state)
		local emitter = player.SoundEmitter
		if emitter ~= nil then
			emitter:KillSound(DANCE_SOUND_HANDLE)
			if flag then
				flag = false
				emitter:PlaySound(DANCE_SOUND_EVENT, DANCE_SOUND_HANDLE)
				emitter:SetVolume(DANCE_SOUND_HANDLE, TUNING.SARKAZDANCER_MOONDANCE_BGM_VOLUME)
			end
		end
	end

	SetCooldown(inviter, MOONDANCE_TIMER, TUNING.SARKAZDANCER_MOONDANCE_COOLDOWN,
		inviter._sarkazdancer_moondance_cd_end)

	session.tick_task = inviter:DoPeriodicTask(1, function() DanceTick(session) end, 1)
	session.light_task = inviter:DoPeriodicTask(1.25, function() SpawnSkyLight(session) end, 0)
end

local function RemoveTestWilsons()
	local test_players = {}
	for _, ent in pairs(Ents) do
		if ent:IsValid() and ent:HasTag(TEST_WILSON_TAG) then
			table.insert(test_players, ent)
		end
	end
	for _, player in ipairs(test_players) do
		EndWaiting(player, false)
		CancelDanceFor(player)
		player:Remove()
	end
	return #test_players
end

local function SpawnTestWilson(owner)
	RemoveTestWilsons()

	local x, y, z = owner.Transform:GetWorldPosition()
	local angle = owner.Transform:GetRotation() * DEGREES
	local offset = FindWalkableOffset(Vector3(x, y, z), angle, 3, 12, true, false)
		or Vector3(math.cos(angle) * 3, 0, -math.sin(angle) * 3)
	local wilson = SpawnPrefab("wilson")
	if wilson == nil then
		return nil
	end

	wilson.Transform:SetPosition(x + offset.x, y + offset.y, z + offset.z)
	wilson.Transform:SetRotation(owner.Transform:GetRotation() + 180)
	wilson.name = "月下舞步测试 Wilson"
	wilson.persists = false
	wilson:AddTag(TEST_WILSON_TAG)
	wilson:AddTag("notarget")

	if wilson.jointask ~= nil then
		wilson.jointask:Cancel()
		wilson.jointask = nil
	end
	if wilson.components.sanity ~= nil then
		wilson.components.sanity.ignore = true
	end

	return wilson
end

local function GetTestOwner(userid)
	return userid ~= nil and UserToPlayer(userid) or ConsoleCommandPlayer()
end

GLOBAL.c_sarkazdancer_test_moondance = function(start_now, userid)
	if TheWorld == nil then
		print("[SarkazDancer] 世界尚未加载。")
		return nil
	end
	if not TheWorld.ismastersim then
		if c_remote ~= nil and ThePlayer ~= nil then
			c_remote(string.format("c_sarkazdancer_test_moondance(%s, %q)",
				tostring(start_now == true), ThePlayer.userid or ""))
			print("[SarkazDancer] 已请求服务器生成月下舞步测试 Wilson。")
		else
			print("[SarkazDancer] 请在远程控制台执行测试函数。")
		end
		return nil
	end

	local owner = GetTestOwner(userid)
	if not IsAlivePlayer(owner) then
		print("[SarkazDancer] 找不到存活的控制台玩家。")
		return nil
	end

	local wilson = SpawnTestWilson(owner)
	if wilson == nil then
		print("[SarkazDancer] Wilson 生成失败。")
		return nil
	end

	if start_now == true then
		if CanDance(owner) and CanDance(wilson) then
			StartDance(owner, wilson)
			print("[SarkazDancer] 已生成 Wilson 并立即开始无限月下舞步；移动可结束。")
		else
			print("[SarkazDancer] Wilson 已生成，但当前玩家无法开始跳舞。")
		end
	elseif not TheWorld.state.isnight then
		print("[SarkazDancer] Wilson 已生成；当前不是夜晚，请在夜晚重新执行测试函数。")
	elseif EnsureTimer(owner):TimerExists(MOONDANCE_TIMER) then
		print("[SarkazDancer] Wilson 已生成；月下舞步仍在冷却中。")
	elseif CanDance(owner) and CanDance(wilson) then
		BeginWaiting(owner)
		print("[SarkazDancer] 已进入等待状态；右键自己可测试独舞，传入 true 可直接测试双人共舞。")
	else
		print("[SarkazDancer] Wilson 已生成，但当前玩家无法进入等待状态。")
	end
	return wilson
end

GLOBAL.c_sarkazdancer_test_moondance_inviter = function(userid)
	if TheWorld == nil then
		print("[SarkazDancer] 世界尚未加载。")
		return nil
	end
	if not TheWorld.ismastersim then
		if c_remote ~= nil and ThePlayer ~= nil then
			c_remote(string.format("c_sarkazdancer_test_moondance_inviter(%q)",
				ThePlayer.userid or ""))
			print("[SarkazDancer] 已请求服务器生成邀请舞蹈的测试 Wilson。")
		else
			print("[SarkazDancer] 请在远程控制台执行测试函数。")
		end
		return nil
	end

	local owner = GetTestOwner(userid)
	if not IsAlivePlayer(owner) then
		print("[SarkazDancer] 找不到存活的控制台玩家。")
		return nil
	end

	local wilson = SpawnTestWilson(owner)
	if wilson == nil or not CanDance(wilson) then
		print("[SarkazDancer] Wilson 生成失败或无法进入邀请状态。")
		return wilson
	end

	wilson:DoTaskInTime(TEST_INVITE_DELAY, function(test_wilson)
		if not IsAlivePlayer(test_wilson) or not IsAlivePlayer(owner)
			or not CanDance(test_wilson) then
			print("[SarkazDancer] 等待实体复制期间，Wilson 或控制台玩家已不可用。")
			return
		end

		BeginWaiting(test_wilson)
		if InviteWaitingDance(test_wilson, owner) then
			print("[SarkazDancer] Wilson 已邀请控制台玩家；可在弹窗测试接受走近或明确拒绝。")
		else
			EndWaiting(test_wilson)
			print("[SarkazDancer] Wilson 已进入等待状态，但无法向控制台玩家发出邀请。")
		end
	end)
	print("[SarkazDancer] Wilson 已生成，将在实体复制完成后发出邀请。")
	return wilson
end

GLOBAL.c_sarkazdancer_test_moondance_invite = function(userid)
	return GLOBAL.c_sarkazdancer_test_moondance_inviter(userid)
end

GLOBAL.c_sarkazdancer_test_moondance_clear = function()
	if TheWorld == nil then
		return 0
	end
	if not TheWorld.ismastersim then
		if c_remote ~= nil then
			c_remote("c_sarkazdancer_test_moondance_clear()")
		end
		return 0
	end

	local removed = RemoveTestWilsons()
	print(string.format("[SarkazDancer] 已清理 %d 个测试 Wilson。", removed))
	return removed
end

EndWaiting = function(inst, go_idle)
	local waiting = inst ~= nil and inst._sarkazdancer_moondance_waiting or nil
	if waiting == nil or waiting.ended then
		return
	end
	waiting.ended = true
	if waiting.timeout_task ~= nil then
		waiting.timeout_task:Cancel()
	end
	if waiting.test_accept_task ~= nil then
		waiting.test_accept_task:Cancel()
	end
	ClearWaitingInvitee(waiting)
	if inst._sarkazdancer_moondance_waiting == waiting then
		inst._sarkazdancer_moondance_waiting = nil
		inst:RemoveTag(WAITING_TAG)
	end
	if go_idle ~= false and inst.sg ~= nil
		and inst.sg:HasStateTag(WAITING_TAG) then
		inst.sg:GoToState("idle")
	end
end

local function Say(player, text)
	if player ~= nil and player.components.talker ~= nil then
		player.components.talker:Say(text)
	end
end

local function SpawnRejectionIvyRing(target)
	local x, _, z = target.Transform:GetWorldPosition()
	local radius = target:GetPhysicsRadius(0) + (target:HasTag("largecreature") and 1.4 or 0.4)
	local count = target:HasTag("largecreature") and 12 or 6
	local angle_step = TWOPI / count
	local start_angle = math.random() * angle_step
	local delay_toggle = 0
	local map = TheWorld.Map

	for index = 0, count - 1 do
		local angle = start_angle + index * angle_step
		local snare_x = x + radius * math.cos(angle)
		local snare_z = z + radius * math.sin(angle)
		if map:IsPassableAtPoint(snare_x, 0, snare_z, false, true)
			and not map:IsPointNearHole(Vector3(snare_x, 0, snare_z)) then
			local snare = SpawnPrefab("ivy_snare")
			if snare ~= nil then
				snare.Transform:SetPosition(snare_x, 0, snare_z)
				local delay = delay_toggle == 0 and 0
					or 0.2 + delay_toggle * math.random() * 0.2
				delay_toggle = delay_toggle == 1 and -1 or 1
				snare.target = target
				snare.target_max_dist = radius + 1
				snare:RestartSnare(delay)
			end
		end
	end
end

local function ValidateWaitingDance(inviter, waiting)
	if waiting == nil or waiting.ended or waiting.inviter ~= inviter
		or not IsAlivePlayer(inviter) or not inviter:HasTag(WAITING_TAG)
		or inviter._sarkazdancer_dance_session ~= nil then
		return false
	end
	if not TheWorld.state.isnight and not inviter:HasTag(TEST_WILSON_TAG) then
		Say(inviter, "天亮了，月下舞步已取消。")
		EndWaiting(inviter)
		return false
	end

	local timer = EnsureTimer(inviter)
	if timer:TimerExists(MOONDANCE_TIMER) then
		SyncCooldown(inviter, MOONDANCE_TIMER, inviter._sarkazdancer_moondance_cd_end)
		EndWaiting(inviter)
		return false
	end
	return true
end

local function ScheduleWaitingTimeout(inviter, waiting)
	if waiting.timeout_task ~= nil then
		waiting.timeout_task:Cancel()
	end
	waiting.timeout_task = inviter:DoTaskInTime(WAIT_TIMEOUT, function(player)
		waiting.timeout_task = nil
		if player._sarkazdancer_moondance_waiting == waiting then
			Say(player, "暂时没有舞伴回应。")
			EndWaiting(player)
		end
	end)
end

local function StartSoloWaitingDance(inviter)
	local waiting = inviter ~= nil and inviter._sarkazdancer_moondance_waiting or nil
	if not ValidateWaitingDance(inviter, waiting) then
		return false
	end
	EndWaiting(inviter, false)
	StartDance(inviter, nil)
	return true
end

InviteWaitingDance = function(inviter, invitee)
	local waiting = inviter ~= nil and inviter._sarkazdancer_moondance_waiting or nil
	if not ValidateWaitingDance(inviter, waiting) or not IsAlivePlayer(invitee)
		or invitee == inviter or invitee:HasTag(WAITING_TAG)
		or invitee._sarkazdancer_dance_session ~= nil
		or (invitee.components.rider ~= nil and invitee.components.rider:IsRiding())
		or not inviter:IsNear(invitee, INVITE_DISTANCE) then
		return false
	end

	if waiting.invitee ~= invitee then
		ClearWaitingInvitee(waiting)
		waiting.invitee = invitee
	end
	ScheduleWaitingTimeout(inviter, waiting)
	SendDanceClientEvent(invitee, "moondance_invitation", inviter,
		inviter:GetDisplayName() or inviter.name or "一位舞者")
	Say(inviter, "已向 " .. (invitee:GetDisplayName() or invitee.name or "舞伴") .. " 发出邀请。")
	return true
end

AcceptWaitingDance = function(partner, inviter)
	local waiting = inviter ~= nil and inviter._sarkazdancer_moondance_waiting or nil
	if not ValidateWaitingDance(inviter, waiting) or waiting.invitee ~= partner
		or not CanAcceptDance(partner) or partner == inviter
		or not inviter:IsNear(partner, ACCEPT_DISTANCE + 0.5) then
		return false
	end

	EndWaiting(inviter, false)
	if partner.components.sanity ~= nil then
		partner.components.sanity:DoDelta(44, true)
	end
	StartDance(inviter, partner)
	return true
end

local function RejectWaitingDance(partner, inviter)
	local waiting = inviter ~= nil and inviter._sarkazdancer_moondance_waiting or nil
	if not ValidateWaitingDance(inviter, waiting) or waiting.invitee ~= partner
		or not IsAlivePlayer(partner) then
		return false
	end
	if partner.components.sanity ~= nil then
		partner.components.sanity:DoDelta(-4444)
	end
	SpawnRejectionIvyRing(partner)
	Say(inviter, (partner:GetDisplayName() or partner.name or "舞伴") .. " 拒绝了邀请。")
	EndWaiting(inviter)
	return true
end

BeginWaiting = function(inst)
	local waiting = { inviter = inst }
	inst._sarkazdancer_moondance_waiting = waiting
	inst:AddTag(WAITING_TAG)
	inst.components.locomotor:Stop()
	ScheduleWaitingTimeout(inst, waiting)
	inst.sg:GoToState("sarkazdancer_moondance_waiting")
end

AddAction("SARKAZDANCER_SOLO_MOONDANCE", "独舞", function(act)
	return act.doer == act.target and StartSoloWaitingDance(act.doer)
end)
ACTIONS.SARKAZDANCER_SOLO_MOONDANCE.rmb = true
ACTIONS.SARKAZDANCER_SOLO_MOONDANCE.instant = true
ACTIONS.SARKAZDANCER_SOLO_MOONDANCE.priority = 3

AddAction("SARKAZDANCER_INVITE_MOONDANCE", "邀请共舞", function(act)
	return InviteWaitingDance(act.doer, act.target)
end)
ACTIONS.SARKAZDANCER_INVITE_MOONDANCE.rmb = true
ACTIONS.SARKAZDANCER_INVITE_MOONDANCE.instant = true
ACTIONS.SARKAZDANCER_INVITE_MOONDANCE.distance = INVITE_DISTANCE
ACTIONS.SARKAZDANCER_INVITE_MOONDANCE.priority = 3

AddAction("SARKAZDANCER_ACCEPT_MOONDANCE", "接受共舞", function(act)
	return AcceptWaitingDance(act.doer, act.target)
end)
ACTIONS.SARKAZDANCER_ACCEPT_MOONDANCE.rmb = true
ACTIONS.SARKAZDANCER_ACCEPT_MOONDANCE.distance = ACCEPT_DISTANCE
ACTIONS.SARKAZDANCER_ACCEPT_MOONDANCE.priority = 2
AddStategraphActionHandler("wilson",
	ActionHandler(ACTIONS.SARKAZDANCER_ACCEPT_MOONDANCE, "doshortaction"))
AddStategraphActionHandler("wilson_client",
	ActionHandler(ACTIONS.SARKAZDANCER_ACCEPT_MOONDANCE, "doshortaction"))

AddComponentAction("SCENE", "inspectable", function(inst, doer, actions, right)
	if not right or inst == nil or doer == nil or not doer:HasTag(WAITING_TAG) then
		return
	end
	if inst == doer then
		table.insert(actions, ACTIONS.SARKAZDANCER_SOLO_MOONDANCE)
	elseif inst:HasTag("player") and not inst:HasTag("playerghost")
		and not inst:HasTag(WAITING_TAG) and not inst:HasTag("sarkazdancer_moondancing")
		and doer:IsNear(inst, INVITE_DISTANCE) then
		table.insert(actions, ACTIONS.SARKAZDANCER_INVITE_MOONDANCE)
	end
end)

local invitation_popup = nil
local invitation_inviter = nil

local function CloseInvitationPopup(inviter)
	if invitation_popup ~= nil
		and (inviter == nil or invitation_inviter == inviter) then
		local popup = invitation_popup
		invitation_popup = nil
		invitation_inviter = nil
		TheFrontEnd:PopScreen(popup)
	end
end

AddClientModRPCHandler("sarkazdancer", "moondance_invitation",
	function(inviter, inviter_name)
		CloseInvitationPopup()
		if not IsValidEntity(inviter) or ThePlayer == nil then
			return
		end

		local PopupDialogScreen = require "screens/redux/popupdialog"
		invitation_inviter = inviter
		invitation_popup = PopupDialogScreen(
			"月下舞步邀请",
			string.format("%s 邀请你共舞。", inviter_name or "一位舞者"),
			{
				{
					text = "接受",
					cb = function()
						CloseInvitationPopup(inviter)
						local player = ThePlayer
						local controller = player ~= nil and player.components.playercontroller or nil
						if player ~= nil and IsValidEntity(inviter)
							and controller ~= nil then
							local accept_action = BufferedAction(player, inviter,
								ACTIONS.SARKAZDANCER_ACCEPT_MOONDANCE)
							accept_action.preview_cb = function()
								SendModRPCToServer(MOD_RPC.sarkazdancer.moondance_accept,
									inviter)
							end
							accept_action.non_preview_cb = function()
								SendModRPCToServer(MOD_RPC.sarkazdancer.moondance_accept_nopredict,
									inviter)
							end
							controller:DoAction(accept_action)
						end
					end,
				},
				{
					text = "拒绝",
					cb = function()
						CloseInvitationPopup(inviter)
						SendModRPCToServer(MOD_RPC.sarkazdancer.moondance_reject,
							inviter)
					end,
				},
			})
		TheFrontEnd:PushScreen(invitation_popup)
	end)

AddClientModRPCHandler("sarkazdancer", "moondance_invitation_cancel",
	function(inviter)
		CloseInvitationPopup(inviter)
	end)

local function QueueWaitingDanceAcceptance(inst, inviter)
	local waiting = IsValidEntity(inviter)
		and inviter._sarkazdancer_moondance_waiting or nil
	if ValidateWaitingDance(inviter, waiting) and waiting.invitee == inst
		and CanAcceptDance(inst) and inst.components.locomotor ~= nil then
		inst.components.locomotor:PushAction(BufferedAction(inst, inviter,
			ACTIONS.SARKAZDANCER_ACCEPT_MOONDANCE), true)
	end
end

AddModRPCHandler("sarkazdancer", "moondance_accept",
	QueueWaitingDanceAcceptance)

AddModRPCHandler("sarkazdancer", "moondance_accept_nopredict",
	QueueWaitingDanceAcceptance)

AddModRPCHandler("sarkazdancer", "moondance_reject", function(inst, inviter)
	if IsValidEntity(inviter) then
		RejectWaitingDance(inst, inviter)
	end
end)
AddModRPCHandler("sarkazdancer", "sarkazdancer_shadowfire", function(inst, x1, z1)
	if not IsAlivePlayer(inst) or not inst:HasTag("sarkazdancer")
		or type(x1) ~= "number" or type(z1) ~= "number" then
		return
	end

	local x0, _, z0 = inst.Transform:GetWorldPosition()
	if distsq(x0, z0, x1, z1) > SHADOWSTEP_DISTANCE * SHADOWSTEP_DISTANCE
		or not TheWorld.Map:IsPassableAtPoint(x1, 0, z1) then
		return
	end

	local timer = EnsureTimer(inst)
	if timer:TimerExists(SHADOWSTEP_TIMER) then
		Say(inst, STRINGS.SARKAZDANCER_ONSKILLCOOL)
		SyncCooldown(inst, SHADOWSTEP_TIMER, inst._sarkazdancer_shadowstep_cd_end)
		return
	end

	local new_moon = (TheWorld:HasTag("forest") and TheWorld.state.moonphase == "new")
		or timer:TimerExists("sarkazdancer_moonnew")
	local sanity_cost = new_moon and TUNING.sarkazdancer_skill_sanity / 2
		or TUNING.sarkazdancer_skill_sanity
	if inst.components.sanity == nil or inst.components.sanity.current < sanity_cost then
		Say(inst, STRINGS.SARKAZDANCER_NOT_ENOUGH_SANITY)
		return
	end
	inst.components.sanity:DoDelta(-sanity_cost)

	inst.components.locomotor:Stop()
	local old_x, old_y, old_z = inst.Transform:GetWorldPosition()
	local out_fx = SpawnPrefab("wortox_portal_jumpout_fx")
	if out_fx ~= nil then
		out_fx.Transform:SetPosition(old_x, old_y, old_z)
		out_fx.AnimState:SetMultColour(0, 0, 0, 0.6)
	end

	local burst = 5
	local radius = 2
	local theta = inst.Transform:GetRotation() * DEGREES
	for _ = 1, burst do
		local fx_x = x1 + radius * math.cos(theta)
		local fx_z = z1 - radius * math.sin(theta)
		inst:DoTaskInTime(math.random() * 0.2, DoShadowFire, fx_x, fx_z, theta * RADIANS)
		theta = theta + PI2 / burst
	end

	if inst.Physics ~= nil then
		inst.Physics:Teleport(x1, 0, z1)
	else
		inst.Transform:SetPosition(x1, 0, z1)
	end

	local was_invincible = inst.components.health:IsInvincible()
	if not was_invincible then
		inst.components.health:SetInvincible(true)
		inst:DoTaskInTime(1.5, function(player)
			if player:IsValid() and player.components.health ~= nil then
				player.components.health:SetInvincible(false)
			end
		end)
	end

	local in_fx = SpawnPrefab("wortox_portal_jumpout_fx")
	if in_fx ~= nil then
		in_fx.Transform:SetPosition(x1, 0, z1)
		in_fx.AnimState:SetMultColour(0, 0, 0, 0.6)
	end

	SetCooldown(inst, SHADOWSTEP_TIMER, new_moon and 0.5 or 10,
		inst._sarkazdancer_shadowstep_cd_end)
end)

AddModRPCHandler("sarkazdancer", "request_skill_cooldowns", function(inst)
	if inst ~= nil and inst:HasTag("sarkazdancer") then
		SyncCooldown(inst, SHADOWSTEP_TIMER, inst._sarkazdancer_shadowstep_cd_end)
		SyncCooldown(inst, MOONDANCE_TIMER, inst._sarkazdancer_moondance_cd_end)
	end
end)

AddModRPCHandler("sarkazdancer", "moondance_request", function(inst)
	if inst ~= nil and inst._sarkazdancer_moondance_waiting ~= nil then
		EndWaiting(inst)
		return
	end
	if not CanDance(inst) or not inst:HasTag("sarkazdancer") then
		return
	end
	if not TheWorld.state.isnight then
		Say(inst, "月下舞步只能在夜晚使用。")
		return
	end

	local timer = EnsureTimer(inst)
	if timer:TimerExists(MOONDANCE_TIMER) then
		Say(inst, STRINGS.SARKAZDANCER_ONSKILLCOOL)
		SyncCooldown(inst, MOONDANCE_TIMER, inst._sarkazdancer_moondance_cd_end)
		return
	end

	BeginWaiting(inst)
end)

AddPrefabPostInit("sarkazdancer", function(inst)
	if not TheWorld.ismastersim then
		return
	end

	inst:ListenForEvent("timerdone", function(player, data)
		if data.name == SHADOWSTEP_TIMER and player._sarkazdancer_shadowstep_cd_end ~= nil then
			player._sarkazdancer_shadowstep_cd_end:set(0)
		elseif data.name == MOONDANCE_TIMER and player._sarkazdancer_moondance_cd_end ~= nil then
			player._sarkazdancer_moondance_cd_end:set(0)
		end
	end)
	inst:DoTaskInTime(0, function(player)
		SyncCooldown(player, SHADOWSTEP_TIMER, player._sarkazdancer_shadowstep_cd_end)
		SyncCooldown(player, MOONDANCE_TIMER, player._sarkazdancer_moondance_cd_end)
	end)
end)

local function MakeDanceState(name, animation)
	return State {
		name = name,
		tags = { "nointerrupt", "nomorph", "nopredict", "sarkazdancer_moondance" },

		onenter = function(inst)
			inst.Transform:SetNoFaced()
			DisableDancePlayerCollisions(inst)
			inst.components.locomotor:Stop()
			inst.AnimState:SetDeltaTimeMultiplier(DANCE_ANIMATION_MULTIPLIER)
			inst.AnimState:PlayAnimation(animation .. "_pre")
			inst.AnimState:PushAnimation(animation .. "_loop", true)
		end,

		onexit = function(inst)
			inst.AnimState:SetDeltaTimeMultiplier(1)
			inst.Transform:SetFourFaced()
			local is_dead = inst.components.health ~= nil
				and inst.components.health:IsDead()
			RestoreDancePlayerCollisions(inst)
			local session = inst._sarkazdancer_dance_session
			if session ~= nil and not session.ended then
				FinishDance(session, not is_dead, inst)
			end
		end,
		timeline =
		{
			FrameEvent(15, function(inst)
				inst.sg:RemoveStateTag("nopredict")
			end),
		},
		events = {
			EventHandler("attacked", function(inst)
				CancelDanceFor(inst)
			end),
			EventHandler("death", function(inst)
				FinishDance(inst._sarkazdancer_dance_session, false, inst)
			end),
		},
	}
end

local function MakeWaitingState()
	return State {
		name = "sarkazdancer_moondance_waiting",
		tags = { "busy", "nointerrupt", "nomorph", "nopredict", WAITING_TAG },

		onenter = function(inst)
			inst.Transform:SetNoFaced()
			inst.components.locomotor:Stop()
			inst.AnimState:SetDeltaTimeMultiplier(DANCE_ANIMATION_MULTIPLIER)
			inst.AnimState:PlayAnimation("sarkazdancerdance_pre")
			inst.AnimState:PushAnimation("sarkazdancerdance_lag", true)
		end,

		onexit = function(inst)
			inst.AnimState:SetDeltaTimeMultiplier(1)
			inst.Transform:SetFourFaced()
			EndWaiting(inst, false)
		end,
		timeline =
		{
			FrameEvent(15, function(inst)
				inst.sg:RemoveStateTag("nopredict")
				inst.sg:RemoveStateTag("busy")
			end),
		},
		events = {
			EventHandler("attacked", function(inst)
				EndWaiting(inst)
			end),
			EventHandler("death", function(inst)
				EndWaiting(inst)
			end),
		},
	}
end

local function MakeDancePostState(name, animation)
	return State {
		name = name,
		tags = { "busy", "nomorph", "nopredict" },

		onenter = function(inst)
			inst.Transform:SetNoFaced()
			DisableDancePlayerCollisions(inst)
			inst.components.locomotor:Stop()
			inst.AnimState:SetDeltaTimeMultiplier(DANCE_ANIMATION_MULTIPLIER)
			inst.AnimState:PlayAnimation(animation .. "_pst")
		end,

		onexit = function(inst)
			inst.AnimState:SetDeltaTimeMultiplier(1)
			inst.Transform:SetFourFaced()
			RestoreDancePlayerCollisions(inst)
		end,

		events = {
			EventHandler("animover", function(inst)
				if inst.AnimState:AnimDone() then
					inst.sg:GoToState("idle")
				end
			end),
		},
	}
end

AddStategraphState("wilson", MakeWaitingState())
AddStategraphState("wilson", MakeDanceState(
	"sarkazdancer_moondance_inviter", "sarkazdancerdance"))
AddStategraphState("wilson", MakeDanceState(
	"sarkazdancer_moondance_partner", "sarkazdancerplayer"))
AddStategraphState("wilson", MakeDancePostState(
	"sarkazdancer_moondance_inviter_pst", "sarkazdancerdance"))
AddStategraphState("wilson", MakeDancePostState(
	"sarkazdancer_moondance_partner_pst", "sarkazdancerplayer"))
local function IsHUDActive()
	local screen = TheFrontEnd:GetActiveScreen()
	return screen ~= nil and screen.name == "HUD"
end

TheInput:AddKeyDownHandler(TUNING.sarkazdancer_skill, function()
	local player = ThePlayer
	if player == nil or not player:HasTag("sarkazdancer")
		or player:HasTag("playerghost") or not IsHUDActive() then
		return
	end

	local target_pos = TheInput:GetWorldPosition()
	local x, _, z = player.Transform:GetWorldPosition()
	if target_pos ~= nil and distsq(x, z, target_pos.x, target_pos.z)
		<= SHADOWSTEP_DISTANCE * SHADOWSTEP_DISTANCE then
		SendModRPCToServer(MOD_RPC.sarkazdancer.sarkazdancer_shadowfire,
			target_pos.x, target_pos.z)
	end
end)

TheInput:AddKeyDownHandler(TUNING.SARKAZDANCER_MOONDANCE_KEY, function()
	local player = ThePlayer
	if player == nil or not player:HasTag("sarkazdancer")
		or player:HasTag("playerghost") or not IsHUDActive() then
		return
	end
	SendModRPCToServer(MOD_RPC.sarkazdancer.moondance_request)
end)
