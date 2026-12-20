-- ModuleScript: StarterPlayer.StarterPlayerScripts.SpriteFX
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local SpriteConfig = require(ReplicatedStorage:WaitForChild("SpriteConfig"))

local SpriteFX = {}

local live = {}
local t0 = os.clock()

local function mk(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do inst[k] = v end
	inst.Parent = parent
	return inst
end

local function pixelate(img)
	pcall(function()
		img.ResampleMode = Enum.ResamplerMode.Pixelated
	end)
end

local function displayName(id, def, tier)
	local name = (def and def.name) or tostring(id or "?")
	if def and def.evolve then
		name = def.evolve[math.clamp(tier, 1, #def.evolve)] or name
	end
	return name
end

-- ===== criatura no palco =====
function SpriteFX.create(parent, opts)
	opts = opts or {}

	local id = opts.id
	local def = opts.def
	local tier = math.max(1, math.floor(tonumber(opts.tier) or 1))
	local size = opts.size or 150
	local color = opts.color or Color3.fromRGB(130, 140, 160)
	local z = opts.zindex or 23
	local image = SpriteConfig.ImageFor(id, tier)

	local root = mk("Frame", {
		Name = "Sprite",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = opts.position or UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		ZIndex = z,
	}, parent)

	local glow = mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 1, -size * 0.05),
		Size = UDim2.fromOffset(size * 1.05, size * 0.22),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
		ZIndex = z,
	}, root)
	mk("UICorner", { CornerRadius = UDim.new(0.5, 0) }, glow)

	local shadow = mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 1, -4),
		Size = UDim2.fromOffset(size * 0.55, size * 0.12),
		BackgroundColor3 = Color3.fromRGB(5, 7, 10),
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		ZIndex = z,
	}, root)
	mk("UICorner", { CornerRadius = UDim.new(0.5, 0) }, shadow)

	local body = mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
		ZIndex = z + 1,
	}, root)

	local img, shape, letter

	if image then
		img = mk("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, 0),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = image,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = z + 1,
		}, body)
		pixelate(img)
	else
		shape = mk("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -size * 0.05),
			Size = UDim2.fromOffset(size * 0.62, size * 0.62),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = z + 1,
		}, body)
		mk("UICorner", { CornerRadius = UDim.new(0.44, 0) }, shape)
		mk("UIStroke", { Color = Color3.fromRGB(12, 15, 20), Thickness = 2 }, shape)

		letter = mk("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = string.sub(displayName(id, def, tier), 1, 1),
			TextColor3 = Color3.fromRGB(18, 20, 28),
			TextSize = math.floor(size * 0.3),
			Font = Enum.Font.Code,
			ZIndex = z + 2,
		}, shape)
	end

	local entry = {
		root = root,
		body = body,
		img = img,
		shape = shape,
		z = z + 1,
		size = size,
		home = root.Position,
		phase = math.random() * math.pi * 2,
		speed = 1.6 + math.random() * 0.6,
		amp = size * 0.028,
		busy = false,
		dead = false,
		tone = color,
	}
	table.insert(live, entry)

	local function tint(override)
		local use = override or entry.tone
		if img then
			img.ImageColor3 = override or Color3.fromRGB(255, 255, 255)
			glow.BackgroundColor3 = use
		elseif shape then
			shape.BackgroundColor3 = use
			glow.BackgroundColor3 = use
		end
	end

	entry.tint = tint

	local api = {}
	api.root = root

	function api:SetPosition(pos)
		entry.home = pos
		root.Position = pos
	end

	function api:Attack(dx)
		if entry.busy or entry.dead then return end
		entry.busy = true
		local base = entry.home
		local out = UDim2.new(base.X.Scale, base.X.Offset + (dx or 28),
			base.Y.Scale, base.Y.Offset)
		TweenService:Create(root, TweenInfo.new(0.12, Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out), { Position = out }):Play()
		task.wait(0.13)
		TweenService:Create(root, TweenInfo.new(0.2, Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out), { Position = base }):Play()
		task.wait(0.2)
		entry.busy = false
	end

	function api:Hurt()
		if entry.dead then return end
		local wasBusy = entry.busy
		entry.busy = true
		tint(Color3.fromRGB(255, 110, 110))
		local base = entry.home
		for i = 1, 3 do
			root.Position = UDim2.new(base.X.Scale, base.X.Offset + ((i % 2 == 0) and 6 or -6),
				base.Y.Scale, base.Y.Offset)
			task.wait(0.04)
		end
		root.Position = base
		tint(nil)
		entry.busy = wasBusy
	end

	function api:Win()
		if entry.dead then return end
		task.spawn(function()
			for _ = 1, 3 do
				local base = entry.home
				local up = UDim2.new(base.X.Scale, base.X.Offset,
					base.Y.Scale, base.Y.Offset - 16)
				TweenService:Create(root, TweenInfo.new(0.14, Enum.EasingStyle.Quad,
					Enum.EasingDirection.Out), { Position = up }):Play()
				task.wait(0.16)
				TweenService:Create(root, TweenInfo.new(0.14, Enum.EasingStyle.Quad,
					Enum.EasingDirection.Out), { Position = base }):Play()
				task.wait(0.16)
			end
		end)
	end

	function api:Lose()
		if entry.dead then return end
		entry.dead = true
		local base = entry.home
		TweenService:Create(root, TweenInfo.new(0.7, Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out), {
			Position = UDim2.new(base.X.Scale, base.X.Offset, base.Y.Scale, base.Y.Offset + 22),
			Rotation = -10,
		}):Play()
		if img then
			TweenService:Create(img, TweenInfo.new(0.7), { ImageTransparency = 0.6 }):Play()
		elseif shape then
			TweenService:Create(shape, TweenInfo.new(0.7), { BackgroundTransparency = 0.6 }):Play()
		end
	end

	function api:Destroy()
		entry.dead = true
		if root and root.Parent then root:Destroy() end
	end

	return api
end

-- ===== retrato para cartao e slot =====
function SpriteFX.icon(parent, id, def, size, color, tier)
	local frame = mk("Frame", {
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 1,
	}, parent)

	local image = SpriteConfig.ImageFor(id, tier)
	if image then
		local img = mk("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = image,
			ScaleType = Enum.ScaleType.Fit,
		}, frame)
		pixelate(img)
		return frame
	end

	local square = mk("Frame", {
		Size = UDim2.fromScale(0.84, 0.84),
		Position = UDim2.fromScale(0.08, 0.08),
		BackgroundColor3 = color or Color3.fromRGB(120, 124, 136),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
	}, frame)
	mk("UICorner", { CornerRadius = UDim.new(0.3, 0) }, square)
	mk("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = string.sub(displayName(id, def, tier or 1), 1, 1),
		TextColor3 = Color3.fromRGB(18, 20, 28),
		TextSize = math.floor(size * 0.34),
		Font = Enum.Font.Code,
	}, square)

	return frame
end

-- ===== respiracao =====
RunService.RenderStepped:Connect(function()
	local now = os.clock() - t0

	for i = #live, 1, -1 do
		local e = live[i]
		if e.dead or not e.root.Parent then
			table.remove(live, i)
		elseif not e.busy then
			local wob = math.sin(now * e.speed + e.phase)
			local bob = (wob * 0.5 + 0.5) * e.amp
			e.body.Position = UDim2.new(0.5, 0, 1, -bob)
			local squash = 1 + wob * 0.018
			e.body.Size = UDim2.fromOffset(e.size * (2 - squash), e.size * squash)
		end
	end
end)

return SpriteFX