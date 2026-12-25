--!strict
--[[ adapted visual, pending original asset import — colors from chapter1-story art ]]

local WorldTheme = {}

WorldTheme.VioletDark = Color3.fromRGB(52, 32, 62)
WorldTheme.VioletWall = Color3.fromRGB(32, 12, 48)
WorldTheme.NeonPink = Color3.fromRGB(255, 40, 140)
WorldTheme.NeonCyan = Color3.fromRGB(0, 220, 255)
WorldTheme.NeonYellow = Color3.fromRGB(255, 230, 80)
WorldTheme.FloorMagenta = Color3.fromRGB(160, 30, 120)
WorldTheme.StreetAsphalt = Color3.fromRGB(58, 56, 68)
WorldTheme.WindowGlass = Color3.fromRGB(80, 200, 255)

WorldTheme.AngelinaHair = Color3.fromRGB(255, 50, 170)
WorldTheme.AngelinaJacket = Color3.fromRGB(25, 20, 28)
WorldTheme.RazorHoodie = Color3.fromRGB(15, 15, 18)
WorldTheme.SparkHair = Color3.fromRGB(0, 210, 255)
WorldTheme.SparkAccent = Color3.fromRGB(255, 60, 160)
WorldTheme.PlayerCobalt = Color3.fromRGB(50, 30, 90)

function WorldTheme.addNeonLabel(parent: BasePart, text: string, studOffset: Vector3)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.new(0, 220, 0, 48)
	gui.StudsOffset = studOffset
	gui.AlwaysOnTop = true
	gui.Parent = parent
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 0.35
	label.BackgroundColor3 = WorldTheme.VioletDark
	label.TextColor3 = WorldTheme.NeonPink
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = text
	label.Parent = gui
end

return WorldTheme