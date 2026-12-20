--!strict
-- Everything sold for Robux. A client only names a product; whether it was paid is only heard from Roblox:
-- a receipt for lucky honey, the ownership of a pass for everything else.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BeetleData = require(ReplicatedStorage.Shared.BeetleData)
local Gateway = require("./Gateway")
local PlayerData = require("./PlayerData")
local ProfileRules = require(ReplicatedStorage.Shared.ProfileRules)
local Telemetry = require("./Telemetry")
local Types = require(ReplicatedStorage.Shared.Types)

-- A payment box open for one product. Kept in memory only.
type Pending = { openedAt: number, isConfirming: boolean }

local PENDING_SECONDS = 120
local JOIN_ASKS = 4 -- the first one and 3 more
local JOIN_ASK_GAP_SECONDS = 5
-- After a pass was bought, as Roblox may remember the old answer for a while (BR3.2).
local CONFIRM_WAIT_SECONDS = { 0, 3, 6, 12, 20 }
local CHARACTER_WAIT_SECONDS = 10
local RECHECK_SECONDS = 30 -- opening the shop asks about missing passes again, not more often

local NET_NAME = "HandNet"
local HOOP_SIDES = 12
local NET_MESH_COLOR = Color3.fromRGB(240, 240, 232)
local NET_GRIP_COLOR = Color3.fromRGB(70, 45, 30)
local PLAIN_NET_COLOR = Color3.fromRGB(150, 111, 70)
local NET_COLORS: { [string]: Color3 } = {
	goldNet = Color3.fromRGB(245, 190, 40),
	starNet = Color3.fromRGB(105, 90, 230),
}

local pending: { [Player]: { [string]: Pending } } = {}
local luckAllowed: { [Player]: boolean } = {} -- only answers Roblox really gave
local checkedAt: { [Player]: number } = {}

local Shop = {}

-- The pass and product ids of the running game, by productKey. Empty until the owner creates them.
local function idsOfGame(): { [string]: number }
	return BeetleData.storeIds[game.GameId] or {}
end

local function keyOfId(id: number, kind: "luck" | "pass"): string?
	for key, storeId in idsOfGame() do
		if storeId == id and BeetleData.products[key].kind == kind then
			return key
		end
	end
	return nil
end

local function tell(player: Player, productKey: string, granted: boolean, reason: Types.Reason?)
	Gateway.notify(player, "shop.result", { productKey = productKey, granted = granted, reason = reason })
end

local function pendingOf(player: Player, productKey: string): Pending?
	local entry = (pending[player] or {})[productKey]
	if entry and not entry.isConfirming and os.clock() - entry.openedAt >= PENDING_SECONDS then
		return nil
	end
	return entry
end

local function clearPending(player: Player, productKey: string)
	local entries = pending[player]
	if entries then
		entries[productKey] = nil
	end
end

local function cancel(player: Player, productKey: string, reason: Types.Reason)
	if pendingOf(player, productKey) then
		clearPending(player, productKey)
		tell(player, productKey, false, reason)
	end
end

-- BR4.3: not sold where paid random items are restricted, nor when that cannot be checked. Waits.
local function isLuckAllowed(player: Player): boolean
	if luckAllowed[player] ~= nil then
		return luckAllowed[player]
	end
	local ok, result = pcall(function()
		return PolicyService:GetPolicyInfoForPlayerAsync(player)
	end)
	if not ok then
		Telemetry.report("policyFailed", "Shop", tostring(result))
		return false
	end
	local allowed = result.ArePaidRandomItemsRestricted == false
	if player.Parent then
		luckAllowed[player] = allowed
	end
	return allowed
end

-- Passes

local function grantPass(player: Player, productKey: string): boolean
	local result = PlayerData.update(player, function(profile)
		return ProfileRules.grantPass(profile, productKey)
	end)
	return result.ok
end

-- Whether the pass was bought; nil when Roblox could not say. Not UserOwnsGamePassAsync: that one is
-- also true during a free trial, and what is saved here is never taken back.
local function askOwned(player: Player, passId: number): boolean?
	local ok, result = pcall(function(): any
		return (MarketplaceService :: any):GetPassOwnershipAsync(player, passId)
	end)
	if not ok then
		Telemetry.report("passCheckFailed", "Shop", tostring(result))
		return nil
	end
	return result.Owned == true
end

-- BR3.1. A "no" or no answer leaves the profile as it is.
local function checkPass(player: Player, productKey: string, passId: number)
	for ask = 1, JOIN_ASKS do
		local profile = PlayerData.read(player)
		if not profile or profile.ownedPasses[productKey] then
			return
		end
		local owned = askOwned(player, passId)
		if owned ~= nil then
			if owned then
				grantPass(player, productKey)
			end
			return
		end
		if ask < JOIN_ASKS then
			task.wait(JOIN_ASK_GAP_SECONDS)
		end
	end
end

-- The signal can be forged by a changed client, so it only starts the asking (BR3.2).
local function onPassPromptFinished(player: Player, passId: number, wasPurchased: boolean)
	local productKey = keyOfId(passId, "pass")
	if not productKey then
		return
	end
	local open = pendingOf(player, productKey)
	if open and open.isConfirming then
		return
	end
	if not wasPurchased then
		cancel(player, productKey, "purchaseCancelled")
		return
	end
	local profile = PlayerData.read(player)
	if not profile or profile.ownedPasses[productKey] then
		clearPending(player, productKey)
		return
	end
	-- Also without an open box: it can take longer than we wait, and Roblox's own store sells passes too.
	local entry: Pending = open or { openedAt = os.clock(), isConfirming = false }
	local entries = pending[player] or {}
	pending[player] = entries
	entries[productKey] = entry
	entry.isConfirming = true
	for _, seconds in CONFIRM_WAIT_SECONDS do
		task.wait(seconds)
		if not PlayerData.isReady(player) then
			break -- gone; the next visit asks again
		end
		if askOwned(player, passId) and grantPass(player, productKey) then
			clearPending(player, productKey)
			tell(player, productKey, true)
			return
		end
	end
	clearPending(player, productKey)
	if player.Parent then
		tell(player, productKey, false) -- no reason: the client asks the player to join again
	end
end

local function checkMissingPasses(player: Player)
	checkedAt[player] = os.clock()
	for productKey, passId in idsOfGame() do
		if BeetleData.products[productKey].kind == "pass" then
			task.spawn(checkPass, player, productKey, passId)
		end
	end
end

-- Receipts

local function processReceipt(receipt: any): Enum.ProductPurchaseDecision
	local function notYet(why: string): Enum.ProductPurchaseDecision
		Telemetry.report("receiptNotProcessed", "Shop", why)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end

	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if not player then
		return notYet("the buyer is not in this server")
	end
	local productKey = keyOfId(receipt.ProductId, "luck")
	local seconds = if productKey then BeetleData.products[productKey].seconds else nil
	if not productKey or not seconds then
		return notYet("no product has the id of this receipt")
	end
	-- Roblox does not send a receipt again on a timer, so wait for the profile, a retried load included.
	while not PlayerData.isReady(player) do
		if not player.Parent then
			return notYet("the buyer left before the profile was ready")
		end
		task.wait(1)
	end

	local result = PlayerData.updateAndSave(player, function(profile)
		local record = { purchaseId = receipt.PurchaseId, productKey = productKey, grantedAt = os.time() }
		return ProfileRules.applyReceipt(profile, record, { kind = "luck", seconds = seconds })
	end)
	if not result.ok then
		return notYet(`not saved: {result.reason}`)
	end
	clearPending(player, productKey) -- so one more can be bought
	tell(player, productKey, true)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

-- Requests

-- Handles `shop.status`.
local function status(player: Player, _payload: nil): Types.Result<{ luckAllowed: boolean, pending: { string } }>
	if os.clock() - (checkedAt[player] or -RECHECK_SECONDS) >= RECHECK_SECONDS then
		checkMissingPasses(player)
	end
	local waiting = {}
	for productKey in pending[player] or {} do
		if pendingOf(player, productKey) then
			table.insert(waiting, productKey)
		end
	end
	return { ok = true, value = { luckAllowed = isLuckAllowed(player), pending = waiting } }
end

-- Handles `shop.buy`.
local function buy(player: Player, payload: { productKey: string }): Types.Result<nil>
	local productKey = payload.productKey
	local product = BeetleData.products[productKey]
	local id = idsOfGame()[productKey]
	-- Asked first, as it waits: every check below then holds until the box opens.
	if product and product.kind == "luck" and not isLuckAllowed(player) then
		return { ok = false, reason = "restricted" }
	end
	local profile = PlayerData.read(player)
	if not profile or not PlayerData.isReady(player) then
		return { ok = false, reason = "notReady" }
	end
	if PlayerData.activityOf(player) then
		return { ok = false, reason = "busy" } -- in a duel or on its result screen (BR1.1)
	end
	if not product or not id then
		return { ok = false, reason = "notFound" }
	end
	if product.kind == "pass" and profile.ownedPasses[productKey] then
		return { ok = false, reason = "alreadyOwned" }
	end
	if pendingOf(player, productKey) then
		return { ok = false, reason = "busy" }
	end

	local entry: Pending = { openedAt = os.clock(), isConfirming = false }
	local entries = pending[player] or {}
	pending[player] = entries
	entries[productKey] = entry
	local ok, message = pcall(function()
		if product.kind == "luck" then
			MarketplaceService:PromptProductPurchase(player, id)
		else
			MarketplaceService:PromptGamePassPurchase(player, id)
		end
	end)
	if not ok then
		clearPending(player, productKey)
		Telemetry.report("promptFailed", "Shop", tostring(message))
		return { ok = false, reason = "paymentFailed" }
	end
	task.delay(PENDING_SECONDS, function()
		if entries[productKey] == entry and not entry.isConfirming then
			entries[productKey] = nil
			if player.Parent then
				tell(player, productKey, false, "expired")
			end
		end
	end)
	return { ok = true }
end

-- Every U5 request by name, for Main to register.
Shop.handlers = { ["shop.status"] = status, ["shop.buy"] = buy } :: { [string]: Gateway.Handler }

-- The net in the hand. A skin changes its colour and nothing else (BR5.2).

local function addNetPart(net: Model, hand: BasePart, size: Vector3, offset: CFrame): Part
	local part = Instance.new("Part")
	part.Size = size
	part.CFrame = hand.CFrame * offset
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Massless = true
	part.Parent = net
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hand
	weld.Part1 = part
	weld.Parent = part
	return part
end

-- A thin stick between two points given in the hand's space.
local function addRod(net: Model, hand: BasePart, from: Vector3, to: Vector3, width: number): Part
	local offset = CFrame.lookAt((from + to) / 2, to)
	return addNetPart(net, hand, Vector3.new(width, width, (to - from).Magnitude), offset)
end

-- A handle, a round hoop and a net bag that hangs behind it. The hoop and the handle take the skin's colour.
local function buildNet(hand: BasePart): Model
	local model = Instance.new("Model")
	model.Name = NET_NAME
	addRod(model, hand, Vector3.new(0, 0, 0.5), Vector3.new(0, 0, -2.6), 0.18).Name = "Handle"
	addRod(model, hand, Vector3.new(0, 0, 0.6), Vector3.new(0, 0, -0.3), 0.28).Name = "Grip"
	local center = Vector3.new(0, 0, -3.5)
	local tip = center + Vector3.new(0, -1.5, 0)
	local function around(index: number, radius: number, drop: number): Vector3
		local angle = index / HOOP_SIDES * math.pi * 2
		return center + Vector3.new(math.sin(angle) * radius, -drop, math.cos(angle) * radius)
	end
	for index = 1, HOOP_SIDES do
		addRod(model, hand, around(index - 1, 0.9, 0), around(index, 0.9, 0), 0.14).Name = "Hoop"
		addRod(model, hand, around(index, 0.9, 0), around(index, 0.55, 0.9), 0.04).Name = "Mesh"
		addRod(model, hand, around(index, 0.55, 0.9), tip, 0.04).Name = "Mesh"
		addRod(model, hand, around(index - 1, 0.55, 0.9), around(index, 0.55, 0.9), 0.04).Name = "Mesh"
	end
	return model
end

local function showNet(player: Player)
	local profile = PlayerData.read(player)
	local character = player.Character
	if not profile or not character then
		return
	end
	local net = character:FindFirstChild(NET_NAME) :: Model?
	if not net then
		local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
		if not hand or not hand:IsA("BasePart") then
			return
		end
		local model = buildNet(hand)
		model.Parent = character
		net = model
	end
	local color = NET_COLORS[profile.activeRacketSkin or ""] or PLAIN_NET_COLOR
	for _, part in (net :: Model):GetChildren() do
		if part:IsA("BasePart") then
			part.Color = if part.Name == "Mesh"
				then NET_MESH_COLOR
				elseif part.Name == "Grip" then NET_GRIP_COLOR
				else color
		end
	end
end

local function onCharacterAdded(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid", CHARACTER_WAIT_SECONDS)
	if not humanoid or not humanoid:IsA("Humanoid") then
		return
	end
	local handName = if humanoid.RigType == Enum.HumanoidRigType.R6 then "Right Arm" else "RightHand"
	if character:WaitForChild(handName, CHARACTER_WAIT_SECONDS) then
		task.wait() -- the character is placed a frame after this event
		showNet(player)
	end
end

local function onReady(player: Player)
	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	if player.Character then
		task.spawn(onCharacterAdded, player, player.Character)
	end
	checkMissingPasses(player)
end

-- Call before PlayerData.start, so no ready player and no receipt is missed.
function Shop.start()
	MarketplaceService.ProcessReceipt = processReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(onPassPromptFinished)
	-- Only ends the waiting of a box closed without paying. A purchase is only ever its receipt.
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, productId, isPurchased)
		local player = Players:GetPlayerByUserId(userId)
		local productKey = keyOfId(productId, "luck")
		if player and productKey and not isPurchased then
			cancel(player, productKey, "purchaseCancelled")
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		pending[player] = nil
		luckAllowed[player] = nil
		checkedAt[player] = nil
	end)
	PlayerData.onReady(onReady)
	PlayerData.onChanged(showNet)
end

return Shop
