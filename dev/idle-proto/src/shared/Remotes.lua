-- ModuleScript: ReplicatedStorage.Remotes
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = {}

local function ensure(className, name)
	local existing = ReplicatedStorage:FindFirstChild(name)
	if existing then return existing end
	local inst = Instance.new(className)
	inst.Name = name
	inst.Parent = ReplicatedStorage
	return inst
end

Remotes.GetState     = ensure("RemoteFunction", "RF_GetState")
Remotes.EquipPerks   = ensure("RemoteFunction", "RF_EquipPerks")
Remotes.BuyItem      = ensure("RemoteFunction", "RF_BuyItem")
Remotes.UseItem      = ensure("RemoteFunction", "RF_UseItem")
Remotes.ClaimQuest   = ensure("RemoteFunction", "RF_ClaimQuest")
Remotes.Train        = ensure("RemoteFunction", "RF_Train")
Remotes.SelectStage  = ensure("RemoteFunction", "RF_SelectStage")
Remotes.SetMode      = ensure("RemoteFunction", "RF_SetMode")
Remotes.StartStage   = ensure("RemoteEvent", "RE_StartStage")
Remotes.EnterFenda   = ensure("RemoteEvent", "RE_EnterFenda")
Remotes.DevReset     = ensure("RemoteEvent", "RE_DevReset")
Remotes.Sync         = ensure("RemoteEvent", "RE_Sync")

return Remotes