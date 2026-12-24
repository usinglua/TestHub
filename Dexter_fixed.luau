--// MM2 HUB V3.8 (LUAU)
--// LocalScript - StarterPlayerScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local GetData = ReplicatedStorage
	:WaitForChild("Remotes")
	:WaitForChild("Gameplay")
	:WaitForChild("GetCurrentPlayerData")

--// PALETA DE COLORES
local C = {
	Background = Color3.fromRGB(10, 9, 13),
	Sidebar = Color3.fromRGB(17, 13, 19),
	Panel = Color3.fromRGB(25, 17, 24),
	Card = Color3.fromRGB(31, 20, 29),
	CardHover = Color3.fromRGB(43, 24, 34),
	Red = Color3.fromRGB(220, 35, 65),
	RedDark = Color3.fromRGB(105, 18, 36),
	White = Color3.fromRGB(245, 240, 243),
	Gray = Color3.fromRGB(145, 130, 143),
	Green = Color3.fromRGB(65, 220, 135),
	Stroke = Color3.fromRGB(75, 30, 48),
}

local enabled = {
	Murderer = false,
	Sheriff = false,
	Innocent = false,
	Hero = false,
}

local highlights = {}
local grabGunEnabled = false
local grabbing = false
local guiOpen = true
local minimized = false
local bindingCapture = nil
local skipRightShiftToggle = false
local cachedHumanoid = nil
local toggleKeyActions = {}

--// LIMPIAR GUI PREVIA
local old = PlayerGui:FindFirstChild("DexterRoleGUI")
if old then
	old:Destroy()
end

--// SCREEN GUI
local Screen = Instance.new("ScreenGui")
Screen.Name = "DexterRoleGUI"
Screen.ResetOnSpawn = false
Screen.IgnoreGuiInset = true
Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Screen.Parent = PlayerGui

--// PANTALLA NEGRA OPCIONAL (BLACK SCREEN)
local BlackScreenOverlay = Instance.new("Frame")
BlackScreenOverlay.Name = "BlackScreenOverlay"
BlackScreenOverlay.Size = UDim2.fromScale(1, 1)
BlackScreenOverlay.Position = UDim2.fromScale(0, 0)
BlackScreenOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
BlackScreenOverlay.BorderSizePixel = 0
BlackScreenOverlay.Visible = false
BlackScreenOverlay.ZIndex = 40
BlackScreenOverlay.Parent = Screen

--// PANTALLA DE CARGA
local Loading = Instance.new("Frame")
Loading.Name = "PigeonLoading"
Loading.Size = UDim2.fromScale(1, 1)
Loading.BackgroundColor3 = C.Background
Loading.BorderSizePixel = 0
Loading.ZIndex = 100
Loading.Parent = Screen

local LoadingPanel = Instance.new("Frame")
LoadingPanel.Name = "LoadingPanel"
LoadingPanel.Size = UDim2.fromOffset(360, 220)
LoadingPanel.Position = UDim2.new(0.5, -180, 0.5, -110)
LoadingPanel.BackgroundColor3 = C.Sidebar
LoadingPanel.BorderSizePixel = 0
LoadingPanel.ZIndex = 101
LoadingPanel.Parent = Loading
Instance.new("UICorner", LoadingPanel).CornerRadius = UDim.new(0, 14)

local LoadingStroke = Instance.new("UIStroke")
LoadingStroke.Color = C.Red
LoadingStroke.Thickness = 1.5
LoadingStroke.Parent = LoadingPanel

local LoadingLogo = Instance.new("Frame")
LoadingLogo.Size = UDim2.fromOffset(48, 48)
LoadingLogo.Position = UDim2.new(0.5, -24, 0, 25)
LoadingLogo.BackgroundColor3 = C.Red
LoadingLogo.BorderSizePixel = 0
LoadingLogo.ZIndex = 102
LoadingLogo.Parent = LoadingPanel
Instance.new("UICorner", LoadingLogo).CornerRadius = UDim.new(0, 12)

local LoadingGradient = Instance.new("UIGradient")
LoadingGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C.Sidebar),
	ColorSequenceKeypoint.new(0.5, C.Panel),
	ColorSequenceKeypoint.new(1, C.Background),
})
LoadingGradient.Rotation = 0
LoadingGradient.Parent = LoadingPanel

local LoadingLogoScale = Instance.new("UIScale")
LoadingLogoScale.Scale = 1
LoadingLogoScale.Parent = LoadingLogo

TweenService:Create(
	LoadingLogoScale,
	TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	{ Scale = 1.16 }
):Play()

TweenService:Create(
	LoadingGradient,
	TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
	{ Rotation = 360 }
):Play()

TweenService:Create(
	LoadingStroke,
	TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	{ Transparency = 0.55, Thickness = 2.5 }
):Play()

TweenService:Create(
	LoadingLogo,
	TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	{ Rotation = 10 }
):Play()

local LoadingLogoText = Instance.new("TextLabel")
LoadingLogoText.Size = UDim2.fromScale(1, 1)
LoadingLogoText.BackgroundTransparency = 1
LoadingLogoText.Text = "D"
LoadingLogoText.TextColor3 = C.White
LoadingLogoText.Font = Enum.Font.GothamBlack
LoadingLogoText.TextSize = 29
LoadingLogoText.ZIndex = 103
LoadingLogoText.Parent = LoadingLogo

local LoadingTitle = Instance.new("TextLabel")
LoadingTitle.Size = UDim2.new(1, -30, 0, 28)
LoadingTitle.Position = UDim2.fromOffset(15, 85)
LoadingTitle.BackgroundTransparency = 1
LoadingTitle.Text = "Pigeon Hub"
LoadingTitle.TextColor3 = C.White
LoadingTitle.Font = Enum.Font.GothamBlack
LoadingTitle.TextSize = 19
LoadingTitle.ZIndex = 102
LoadingTitle.Parent = LoadingPanel

TweenService:Create(
	LoadingTitle,
	TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	{ TextTransparency = 0.22 }
):Play()

local LoadingSubtitle = Instance.new("TextLabel")
LoadingSubtitle.Size = UDim2.new(1, -30, 0, 18)
LoadingSubtitle.Position = UDim2.fromOffset(15, 115)
LoadingSubtitle.BackgroundTransparency = 1
LoadingSubtitle.Text = "RED EDITION  •  INITIALIZING"
LoadingSubtitle.TextColor3 = C.Gray
LoadingSubtitle.Font = Enum.Font.Gotham
LoadingSubtitle.TextSize = 10
LoadingSubtitle.ZIndex = 102
LoadingSubtitle.Parent = LoadingPanel

local LoadingBarBack = Instance.new("Frame")
LoadingBarBack.Size = UDim2.new(1, -50, 0, 7)
LoadingBarBack.Position = UDim2.fromOffset(25, 157)
LoadingBarBack.BackgroundColor3 = C.Panel
LoadingBarBack.BorderSizePixel = 0
LoadingBarBack.ZIndex = 102
LoadingBarBack.Parent = LoadingPanel
Instance.new("UICorner", LoadingBarBack).CornerRadius = UDim.new(1, 0)

local LoadingBar = Instance.new("Frame")
LoadingBar.Size = UDim2.new(0, 0, 1, 0)
LoadingBar.BackgroundColor3 = C.Red
LoadingBar.BorderSizePixel = 0
LoadingBar.ZIndex = 103
LoadingBar.Parent = LoadingBarBack
Instance.new("UICorner", LoadingBar).CornerRadius = UDim.new(1, 0)

local LoadingPercent = Instance.new("TextLabel")
LoadingPercent.Size = UDim2.fromOffset(80, 18)
LoadingPercent.Position = UDim2.new(1, -105, 0, 174)
LoadingPercent.BackgroundTransparency = 1
LoadingPercent.Text = "0%"
LoadingPercent.TextColor3 = C.White
LoadingPercent.Font = Enum.Font.GothamBold
LoadingPercent.TextSize = 10
LoadingPercent.TextXAlignment = Enum.TextXAlignment.Right
LoadingPercent.ZIndex = 102
LoadingPercent.Parent = LoadingPanel

local LoadingStatus = Instance.new("TextLabel")
LoadingStatus.Size = UDim2.new(1, -50, 0, 18)
LoadingStatus.Position = UDim2.fromOffset(25, 174)
LoadingStatus.BackgroundTransparency = 1
LoadingStatus.Text = "Preparing Dexter Menu..."
LoadingStatus.TextColor3 = C.Gray
LoadingStatus.Font = Enum.Font.Gotham
LoadingStatus.TextSize = 10
LoadingStatus.TextXAlignment = Enum.TextXAlignment.Left
LoadingStatus.ZIndex = 102
LoadingStatus.Parent = LoadingPanel

--// VENTANA PRINCIPAL
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(710, 450)
Main.Position = UDim2.new(0.5, -355, 0.5, -225)
Main.BackgroundColor3 = C.Background
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = Screen
Main.Visible = false
Main.ZIndex = 50
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = C.Red
MainStroke.Thickness = 1.2
MainStroke.Parent = Main

--// ENCABEZADO
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 65)
Header.BackgroundColor3 = C.Sidebar
Header.BorderSizePixel = 0
Header.Parent = Main

local HeaderLine = Instance.new("Frame")
HeaderLine.Size = UDim2.new(1, 0, 0, 1)
HeaderLine.Position = UDim2.new(0, 0, 1, -1)
HeaderLine.BackgroundColor3 = C.RedDark
HeaderLine.BorderSizePixel = 0
HeaderLine.Parent = Header

local Logo = Instance.new("Frame")
Logo.Size = UDim2.fromOffset(39, 39)
Logo.Position = UDim2.fromOffset(15, 13)
Logo.BackgroundColor3 = C.Red
Logo.BorderSizePixel = 0
Logo.Parent = Header
Instance.new("UICorner", Logo).CornerRadius = UDim.new(0, 10)

local LogoText = Instance.new("TextLabel")
LogoText.Size = UDim2.fromScale(1, 1)
LogoText.BackgroundTransparency = 1
LogoText.Text = "D"
LogoText.TextColor3 = C.White
LogoText.Font = Enum.Font.GothamBlack
LogoText.TextSize = 23
LogoText.Parent = Logo

local Title = Instance.new("TextLabel")
Title.Position = UDim2.fromOffset(65, 12)
Title.Size = UDim2.fromOffset(250, 25)
Title.BackgroundTransparency = 1
Title.Text = "DEXTER MENU"
Title.TextColor3 = C.White
Title.TextSize = 16
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local Subtitle = Instance.new("TextLabel")
Subtitle.Position = UDim2.fromOffset(66, 36)
Subtitle.Size = UDim2.fromOffset(250, 15)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "RED EDITION  •  V3.8"
Subtitle.TextColor3 = C.Gray
Subtitle.TextSize = 9
Subtitle.Font = Enum.Font.Gotham
Subtitle.TextXAlignment = Enum.TextXAlignment.Left
Subtitle.Parent = Header

local function headerButton(symbol: string, position: UDim2, color: Color3): TextButton
	local b = Instance.new("TextButton")
	b.Name = "HeaderButton_" .. symbol
	b.Size = UDim2.fromOffset(32, 32)
	b.Position = position
	b.BackgroundColor3 = color
	b.Text = symbol
	b.TextColor3 = C.White
	b.TextSize = 16
	b.Font = Enum.Font.GothamBold
	b.AutoButtonColor = false
	b.Parent = Header
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	return b
end

local MinButton = headerButton("-", UDim2.new(1, -75, 0, 16), C.Panel)
local CloseButton = headerButton("×", UDim2.new(1, -39, 0, 16), C.Red)

--// BARRA LATERAL Y CONTENIDO
local Sidebar = Instance.new("Frame")
Sidebar.Position = UDim2.fromOffset(0, 65)
Sidebar.Size = UDim2.new(0, 165, 1, -65)
Sidebar.BackgroundColor3 = C.Sidebar
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

local MenuLabel = Instance.new("TextLabel")
MenuLabel.Position = UDim2.fromOffset(15, 18)
MenuLabel.Size = UDim2.new(1, -25, 0, 20)
MenuLabel.BackgroundTransparency = 1
MenuLabel.Text = "MENU PRINCIPAL"
MenuLabel.TextColor3 = C.Gray
MenuLabel.TextSize = 9
MenuLabel.Font = Enum.Font.GothamBold
MenuLabel.TextXAlignment = Enum.TextXAlignment.Left
MenuLabel.Parent = Sidebar

local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(165, 65)
Content.Size = UDim2.new(1, -165, 1, -65)
Content.BackgroundColor3 = C.Background
Content.BorderSizePixel = 0
Content.Parent = Main

local Pages: { [string]: ScrollingFrame } = {}

local function createPage(name: string): ScrollingFrame
	local page = Instance.new("ScrollingFrame")
	page.Name = name
	page.Size = UDim2.new(1, -25, 1, -20)
	page.Position = UDim2.fromOffset(13, 10)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = C.Red
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.CanvasSize = UDim2.new()
	page.Visible = false
	page.Parent = Content

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 15)
	padding.PaddingLeft = UDim.new(0, 7)
	padding.PaddingRight = UDim.new(0, 7)
	padding.Parent = page

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 9)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page

	Pages[name] = page
	return page
end

local VisualsPage = createPage("VISUALS")
local PlayerPage = createPage("PLAYER")
local SettingsPage = createPage("SETTINGS")
local MovementPage = createPage("MOVEMENT")
local AimPage = createPage("AIMBOT")
local CrosshairPage = createPage("CROSSHAIR")
local KeybindsPage = createPage("KEYBINDS")

local function pageHeader(page: ScrollingFrame, titleText: string, descriptionText: string)
	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -5, 0, 32)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = titleText
	titleLabel.TextColor3 = C.White
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextSize = 19
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.LayoutOrder = 1
	titleLabel.Parent = page

	local desc = Instance.new("TextLabel")
	desc.Size = UDim2.new(1, -5, 0, 24)
	desc.BackgroundTransparency = 1
	desc.Text = descriptionText
	desc.TextColor3 = C.Gray
	desc.Font = Enum.Font.Gotham
	desc.TextSize = 11
	desc.TextXAlignment = Enum.TextXAlignment.Left
	desc.LayoutOrder = 2
	desc.Parent = page

	local line = Instance.new("Frame")
	line.Size = UDim2.new(1, -5, 0, 1)
	line.BackgroundColor3 = C.RedDark
	line.BorderSizePixel = 0
	line.LayoutOrder = 3
	line.Parent = page
end

pageHeader(VisualsPage, "VISUALS", "Highlights, names and role information.")
pageHeader(PlayerPage, "PLAYER", "Player-related options.")
pageHeader(SettingsPage, "SETTINGS", "Game settings and utilities.")
pageHeader(MovementPage, "MOVEMENT", "Movement options and Auto Farm.")
pageHeader(AimPage, "AIMBOT", "Camera tracking and visual hitbox expander.")
pageHeader(CrosshairPage, "CROSSHAIR", "Create and customize your own crosshair.")
pageHeader(KeybindsPage, "KEYBINDS", "Assign or clear a keyboard shortcut for every GUI action.")

local function section(parent: Instance, text: string, order: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -5, 0, 25)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = C.Red
	label.Font = Enum.Font.GothamBold
	label.TextSize = 11
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.LayoutOrder = order
	label.Parent = parent
	return label
end

local function createCard(parent: Instance, cardTitle: string, descriptionText: string, order: number): Frame
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, -5, 0, 70)
	card.BackgroundColor3 = C.Card
	card.BorderSizePixel = 0
	card.LayoutOrder = order
	card.Parent = parent
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)

	local stroke = Instance.new("UIStroke")
	stroke.Color = C.Stroke
	stroke.Thickness = 1
	stroke.Parent = card

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Position = UDim2.fromOffset(13, 12)
	titleLabel.Size = UDim2.new(1, -100, 0, 20)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = cardTitle
	titleLabel.TextColor3 = C.White
	titleLabel.TextSize = 12
	titleLabel.Font = Enum.Font.GothamMedium
	titleLabel.TextXAlignment = Enum.TextXAlignment.Left
	titleLabel.Parent = card

	local desc = Instance.new("TextLabel")
	desc.Position = UDim2.fromOffset(13, 36)
	desc.Size = UDim2.new(1, -100, 0, 18)
	desc.BackgroundTransparency = 1
	desc.Text = descriptionText
	desc.TextColor3 = C.Gray
	desc.TextSize = 10
	desc.Font = Enum.Font.Gotham
	desc.TextXAlignment = Enum.TextXAlignment.Left
	desc.Parent = card

	return card
end

local function createToggle(parent: Instance, toggleTitle: string, descriptionText: string, order: number, initial: boolean, callback: (boolean) -> ())
	local card = createCard(parent, toggleTitle, descriptionText, order)

	local toggle = Instance.new("TextButton")
	toggle.Name = "Toggle_" .. string.gsub(toggleTitle, "%W+", "_")
	toggle.Size = UDim2.fromOffset(43, 23)
	toggle.Position = UDim2.new(1, -58, 0.5, -11)
	toggle.BackgroundColor3 = C.Panel
	toggle.Text = ""
	toggle.AutoButtonColor = false
	toggle.Parent = card
	Instance.new("UICorner", toggle).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(17, 17)
	knob.Position = UDim2.fromOffset(3, 3)
	knob.BackgroundColor3 = C.White
	knob.BorderSizePixel = 0
	knob.Parent = toggle
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local state = initial == true

	local function refresh()
		TweenService:Create(toggle, TweenInfo.new(0.16), {
			BackgroundColor3 = state and C.RedDark or C.Panel,
		}):Play()

		TweenService:Create(knob, TweenInfo.new(0.16), {
			Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
		}):Play()
	end

	toggleKeyActions[toggle] = function()
		state = not state
		refresh()
		callback(state)
	end

	toggle.Activated:Connect(function()
		toggleKeyActions[toggle]()
	end)

	refresh()
	return card, function(value: boolean)
		state = value
		refresh()
		callback(state)
	end
end

local function createNumberInput(parent: Instance, inputTitle: string, descriptionText: string, order: number, defaultValue: number, minValue: number, maxValue: number, callback: (number) -> ()): TextBox
	local card = createCard(parent, inputTitle, descriptionText, order)

	local input = Instance.new("TextBox")
	input.Size = UDim2.fromOffset(65, 30)
	input.Position = UDim2.new(1, -80, 0.5, -15)
	input.BackgroundColor3 = C.Panel
	input.TextColor3 = C.White
	input.Text = tostring(defaultValue)
	input.Font = Enum.Font.GothamBold
	input.TextSize = 12
	input.ClearTextOnFocus = false
	input.Parent = card
	Instance.new("UICorner", input).CornerRadius = UDim.new(0, 6)

	input.FocusLost:Connect(function()
		local value = tonumber(input.Text)
		if value then
			value = math.clamp(value, minValue, maxValue)
			input.Text = tostring(value)
			callback(value)
		else
			input.Text = tostring(defaultValue)
		end
	end)

	return input
end

--// ROLE ESP
local roleColors = {
	Murderer = Color3.fromRGB(235, 45, 65),
	Sheriff = Color3.fromRGB(70, 145, 255),
	Innocent = Color3.fromRGB(70, 215, 135),
	Hero = Color3.fromRGB(255, 180, 50),
}

local function removeHighlight(plr: Player)
	if highlights[plr] then
		highlights[plr]:Destroy()
		highlights[plr] = nil
	end
end

local function hasSheriffWeapon(plr: Player): boolean
	local function containerHasWeapon(container: Instance?): boolean
		if not container then
			return false
		end
		for _, item in ipairs(container:GetChildren()) do
			if item:IsA("Tool") then
				local name = string.lower(item.Name)
				if name == "gun"
					or name == "sheriffgun"
					or name == "sheriff gun"
					or name == "revolver"
					or name == "sheriff_revolver" then
					return true
				end
			end
		end
		return false
	end

	return containerHasWeapon(plr.Character) or containerHasWeapon(plr:FindFirstChildOfClass("Backpack"))
end

local function updateESP()
	if not (enabled.Murderer or enabled.Sheriff or enabled.Innocent or enabled.Hero) then
		for plr in pairs(highlights) do
			removeHighlight(plr)
		end
		return
	end

	local success, data = pcall(function()
		return GetData:InvokeServer()
	end)
	if not success or type(data) ~= "table" then
		return
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= Player then
			local info = data[plr.Name]
			local role = info and info.Role
			if role == "Innocent" and hasSheriffWeapon(plr) then
				role = "Hero"
			end

			local character = plr.Character
			if character and role and enabled[role] and roleColors[role] then
				local h = highlights[plr]
				if not h or h.Parent ~= character then
					removeHighlight(plr)
					h = Instance.new("Highlight")
					h.Name = "DexterRoleESP"
					h.Adornee = character
					h.OutlineColor = C.White
					h.FillTransparency = 0.55
					h.OutlineTransparency = 0
					h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
					h.Parent = character
					highlights[plr] = h
				end
				h.FillColor = roleColors[role]
			else
				removeHighlight(plr)
			end
		end
	end
end

section(VisualsPage, "PLAYER ROLES", 4)

for index, role in ipairs({ "Murderer", "Sheriff", "Innocent", "Hero" }) do
	createToggle(
		VisualsPage,
		"ESP " .. string.upper(role),
		"Highlights players with this role.",
		4 + index,
		false,
		function(value: boolean)
			enabled[role] = value
			if not value then
				for plr in pairs(highlights) do
					local h = highlights[plr]
					if h and h.FillColor == roleColors[role] then
						removeHighlight(plr)
					end
				end
			end
		end
	)
end

--// PLAYER PAGE: ANTI-FLING & TP
section(PlayerPage, "PLAYER PROTECTION", 6)

local AntiFlingEnabled = false
local AntiFlingConnection: RBXScriptConnection? = nil
local MAX_FLING_SPEED = 120
local MAX_ANGULAR_SPEED = 80

local function setupAntiFling()
	if AntiFlingConnection then
		AntiFlingConnection:Disconnect()
		AntiFlingConnection = nil
	end

	AntiFlingConnection = RunService.Heartbeat:Connect(function()
		if not AntiFlingEnabled then
			return
		end

		local character = Player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid or humanoid.Health <= 0 then
			return
		end

		local abnormal = root.AssemblyLinearVelocity.Magnitude > MAX_FLING_SPEED
			or root.AssemblyAngularVelocity.Magnitude > MAX_ANGULAR_SPEED
		root:SetAttribute("DexterFlingDetected", abnormal)
	end)
end

createToggle(
	PlayerPage,
	"ANTI-FLING",
	"Detects abnormal physical impulses on your character.",
	7,
	false,
	function(value: boolean)
		AntiFlingEnabled = value
		if value then
			setupAntiFling()
		elseif AntiFlingConnection then
			AntiFlingConnection:Disconnect()
			AntiFlingConnection = nil
		end
	end
)

do
local selectedTeleportPlayer: Player? = nil
local teleportListOpen = false
local teleportButtons: { GuiObject } = {}
local listAnimationId = 0

local teleportCard = createCard(PlayerPage, "TP TO PLAYER", "Select a player, then press TP.", 8)
local teleportCardLabels: { TextLabel } = {}
for _, child in ipairs(teleportCard:GetChildren()) do
	if child:IsA("TextLabel") then
		table.insert(teleportCardLabels, child)
	end
end
if teleportCardLabels[1] then
	teleportCardLabels[1].Size = UDim2.new(1, -170, 0, 20)
end
if teleportCardLabels[2] then
	teleportCardLabels[2].Size = UDim2.new(1, -170, 0, 18)
end

local tpToggleButton = Instance.new("TextButton")
tpToggleButton.Name = "TpToPlayer"
tpToggleButton.Size = UDim2.fromOffset(108, 30)
tpToggleButton.Position = UDim2.new(1, -154, 0.5, -15)
tpToggleButton.BackgroundColor3 = C.RedDark
tpToggleButton.Text = "Tp to player"
tpToggleButton.TextColor3 = C.White
tpToggleButton.TextSize = 10
tpToggleButton.Font = Enum.Font.GothamBold
tpToggleButton.AutoButtonColor = false
tpToggleButton.Parent = teleportCard
Instance.new("UICorner", tpToggleButton).CornerRadius = UDim.new(0, 6)

local tpButton = Instance.new("TextButton")
tpButton.Name = "TeleportSelectedPlayer"
tpButton.Size = UDim2.fromOffset(36, 36)
tpButton.Position = UDim2.new(1, -43, 0.5, -18)
tpButton.BackgroundColor3 = C.Red
tpButton.Text = "TP"
tpButton.TextColor3 = C.White
tpButton.TextSize = 11
tpButton.Font = Enum.Font.GothamBlack
tpButton.AutoButtonColor = false
tpButton.Parent = teleportCard
Instance.new("UICorner", tpButton).CornerRadius = UDim.new(0, 7)

local teleportList = Instance.new("ScrollingFrame")
teleportList.Name = "TeleportPlayerList"
teleportList.Size = UDim2.new(1, -5, 0, 0)
teleportList.BackgroundColor3 = C.Card
teleportList.BorderSizePixel = 0
teleportList.ScrollBarThickness = 3
teleportList.ScrollBarImageColor3 = C.Red
teleportList.CanvasSize = UDim2.new()
teleportList.AutomaticCanvasSize = Enum.AutomaticSize.Y
teleportList.Visible = false
teleportList.LayoutOrder = 9
teleportList.Parent = PlayerPage
Instance.new("UICorner", teleportList).CornerRadius = UDim.new(0, 8)

local teleportListStroke = Instance.new("UIStroke")
teleportListStroke.Color = C.Stroke
teleportListStroke.Thickness = 1
teleportListStroke.Parent = teleportList

local teleportListPadding = Instance.new("UIPadding")
teleportListPadding.PaddingTop = UDim.new(0, 7)
teleportListPadding.PaddingBottom = UDim.new(0, 7)
teleportListPadding.PaddingLeft = UDim.new(0, 7)
teleportListPadding.PaddingRight = UDim.new(0, 7)
teleportListPadding.Parent = teleportList

local teleportListLayout = Instance.new("UIListLayout")
teleportListLayout.Padding = UDim.new(0, 5)
teleportListLayout.SortOrder = Enum.SortOrder.Name
teleportListLayout.Parent = teleportList

local function refreshTeleportPlayerList()
	for _, button in ipairs(teleportButtons) do
		if button.Parent then
			button:Destroy()
		end
	end
	table.clear(teleportButtons)

	if selectedTeleportPlayer and selectedTeleportPlayer.Parent ~= Players then
		selectedTeleportPlayer = nil
	end

	local currentPlayers = Players:GetPlayers()
	table.sort(currentPlayers, function(a, b)
		return a.Name:lower() < b.Name:lower()
	end)

	for _, targetPlayer in ipairs(currentPlayers) do
		if targetPlayer ~= Player then
			local playerButton = Instance.new("TextButton")
			playerButton.Name = "Select_" .. targetPlayer.Name
			playerButton.Size = UDim2.new(1, -2, 0, 32)
			playerButton.BackgroundColor3 = (targetPlayer == selectedTeleportPlayer) and C.RedDark or C.Panel
			playerButton.BorderSizePixel = 0
			playerButton.Text = targetPlayer.DisplayName .. "  (@" .. targetPlayer.Name .. ")"
			playerButton.TextColor3 = C.White
			playerButton.TextSize = 10
			playerButton.Font = Enum.Font.GothamMedium
			playerButton.TextXAlignment = Enum.TextXAlignment.Left
			playerButton.AutoButtonColor = false
			playerButton.LayoutOrder = #teleportButtons + 1
			playerButton.Parent = teleportList
			Instance.new("UICorner", playerButton).CornerRadius = UDim.new(0, 6)

			local buttonPadding = Instance.new("UIPadding")
			buttonPadding.PaddingLeft = UDim.new(0, 10)
			buttonPadding.Parent = playerButton

			playerButton.Activated:Connect(function()
				selectedTeleportPlayer = (targetPlayer.Parent == Players) and targetPlayer or nil
				refreshTeleportPlayerList()
				local description = teleportCard:FindFirstChildWhichIsA("TextLabel")
				if description then
					description.Text = selectedTeleportPlayer
						and ("Selected: " .. selectedTeleportPlayer.Name)
						or "Select a player, then press TP."
				end
			end)

			table.insert(teleportButtons, playerButton)
		end
	end

	if #teleportButtons == 0 then
		local emptyLabel = Instance.new("TextLabel")
		emptyLabel.Name = "NoPlayersLabel"
		emptyLabel.Size = UDim2.new(1, -2, 0, 30)
		emptyLabel.BackgroundTransparency = 1
		emptyLabel.Text = "No other players in this server."
		emptyLabel.TextColor3 = C.Gray
		emptyLabel.TextSize = 10
		emptyLabel.Font = Enum.Font.Gotham
		emptyLabel.Parent = teleportList
		table.insert(teleportButtons, emptyLabel)
	end
end

local function setTeleportListOpen(open: boolean)
	teleportListOpen = open
	listAnimationId += 1
	local thisAnimation = listAnimationId

	if open then
		refreshTeleportPlayerList()
		teleportList.Visible = true
		TweenService:Create(
			teleportList,
			TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Size = UDim2.new(1, -5, 0, 150) }
		):Play()
		tpToggleButton.BackgroundColor3 = C.Red
	else
		TweenService:Create(
			teleportList,
			TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
			{ Size = UDim2.new(1, -5, 0, 0) }
		):Play()
		tpToggleButton.BackgroundColor3 = C.RedDark
		task.delay(0.16, function()
			if listAnimationId == thisAnimation and not teleportListOpen then
				teleportList.Visible = false
			end
		end)
	end
end

tpToggleButton.Activated:Connect(function()
	setTeleportListOpen(not teleportListOpen)
end)

tpButton.Activated:Connect(function()
	local targetPlayer = selectedTeleportPlayer
	if not targetPlayer or targetPlayer.Parent ~= Players then
		selectedTeleportPlayer = nil
		refreshTeleportPlayerList()
		local description = teleportCard:FindFirstChildWhichIsA("TextLabel")
		if description then
			description.Text = "Select a valid player first."
		end
		return
	end

	local character = Player.Character
	local targetCharacter = targetPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if not root or not targetRoot or not humanoid or humanoid.Health <= 0 then
		local description = teleportCard:FindFirstChildWhichIsA("TextLabel")
		if description then
			description.Text = "Character not available."
		end
		return
	end

	character:PivotTo(targetRoot.CFrame * CFrame.new(3, 0, 0))
end)

Players.PlayerAdded:Connect(function()
	if teleportListOpen then
		refreshTeleportPlayerList()
	end
end)

Players.PlayerRemoving:Connect(function(leavingPlayer)
	if leavingPlayer == selectedTeleportPlayer then
		selectedTeleportPlayer = nil
	end
	if teleportListOpen then
		refreshTeleportPlayerList()
	end
end)

end
--// ESP GUN DROP
local ESPGunEnabled = false
local GunHighlights: { [Instance]: Highlight } = {}
local GunBillboards: { [Instance]: BillboardGui } = {}

local function removeGunESP(obj: Instance)
	if GunHighlights[obj] then
		GunHighlights[obj]:Destroy()
		GunHighlights[obj] = nil
	end
	if GunBillboards[obj] then
		GunBillboards[obj]:Destroy()
		GunBillboards[obj] = nil
	end
end

local function createGunESP(obj: Instance)
	if not obj or not obj.Parent or GunHighlights[obj] then
		return
	end
	if not (obj:IsA("Model") or obj:IsA("BasePart")) then
		return
	end

	local highlight = Instance.new("Highlight")
	highlight.Name = "DexterGunHighlight"
	highlight.Adornee = obj
	highlight.FillColor = Color3.fromRGB(255, 25, 45)
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.FillTransparency = 0.35
	highlight.OutlineTransparency = 0
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = workspace
	GunHighlights[obj] = highlight

	local part: BasePart? = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
	if part then
		local billboard = Instance.new("BillboardGui")
		billboard.Name = "DexterGunName"
		billboard.Adornee = part
		billboard.Size = UDim2.fromOffset(130, 30)
		billboard.StudsOffset = Vector3.new(0, 2.5, 0)
		billboard.AlwaysOnTop = true
		billboard.Parent = PlayerGui

		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Text = "GUN DROP"
		label.TextColor3 = Color3.fromRGB(255, 45, 65)
		label.TextStrokeTransparency = 0
		label.TextStrokeColor3 = Color3.new(0, 0, 0)
		label.Font = Enum.Font.GothamBlack
		label.TextSize = 14
		label.Parent = billboard

		GunBillboards[obj] = billboard
	end
end

local function updateGunESP()
	if not ESPGunEnabled then
		return
	end

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj.Name == "GunDrop" and (obj:IsA("BasePart") or obj:IsA("Model")) then
			createGunESP(obj)
		end
	end

	for obj in pairs(GunHighlights) do
		if not obj.Parent then
			removeGunESP(obj)
		end
	end
end

createToggle(VisualsPage, "ESP GUN", "Highlights dropped weapons and displays their name.", 10, false, function(value: boolean)
	ESPGunEnabled = value
	if value then
		task.spawn(function()
			while ESPGunEnabled and Screen.Parent do
				updateGunESP()
				task.wait(0.5)
			end
		end)
	else
		for obj in pairs(GunHighlights) do
			removeGunESP(obj)
		end
	end
end)

--// ENVIRONMENT VISUALS
section(VisualsPage, "ENVIRONMENT", 11)

do
local SkyColorEnabled = false
local OriginalSkyClones: { Sky } = {}
local OriginalAtmosphereClones: { Atmosphere } = {}
local SkyInstance: Sky? = nil
local SkyAtmosphere: Atmosphere? = nil
local SelectedSkyColor = Color3.fromRGB(0, 0, 0)

local function applySkyColor()
	if SkyColorEnabled and SkyAtmosphere and SkyAtmosphere.Parent then
		SkyAtmosphere.Color = SelectedSkyColor
		SkyAtmosphere.Decay = SelectedSkyColor:Lerp(Color3.new(0, 0, 0), 0.18)
	end
end

local function setSkyColor(state: boolean)
	if state == SkyColorEnabled then
		return
	end
	SkyColorEnabled = state

	if state then
		table.clear(OriginalSkyClones)
		table.clear(OriginalAtmosphereClones)

		for _, child in ipairs(Lighting:GetChildren()) do
			if child:IsA("Sky") then
				table.insert(OriginalSkyClones, child:Clone())
				child:Destroy()
			elseif child:IsA("Atmosphere") then
				table.insert(OriginalAtmosphereClones, child:Clone())
				child:Destroy()
			end
		end

		local sky = Instance.new("Sky")
		sky.Name = "DexterSkyColor"
		sky.CelestialBodiesShown = false
		sky.SkyboxBk = ""
		sky.SkyboxDn = ""
		sky.SkyboxFt = ""
		sky.SkyboxLf = ""
		sky.SkyboxRt = ""
		sky.SkyboxUp = ""
		sky.Parent = Lighting
		SkyInstance = sky

		local atmosphere = Instance.new("Atmosphere")
		atmosphere.Name = "DexterSkyColorAtmosphere"
		atmosphere.Density = 0.65
		atmosphere.Haze = 2
		atmosphere.Glare = 0
		atmosphere.Parent = Lighting
		SkyAtmosphere = atmosphere
		applySkyColor()
	else
		if SkyInstance then
			SkyInstance:Destroy()
			SkyInstance = nil
		end
		if SkyAtmosphere then
			SkyAtmosphere:Destroy()
			SkyAtmosphere = nil
		end
		for _, savedSky in ipairs(OriginalSkyClones) do
			savedSky.Parent = Lighting
		end
		for _, savedAtmosphere in ipairs(OriginalAtmosphereClones) do
			savedAtmosphere.Parent = Lighting
		end
		table.clear(OriginalSkyClones)
		table.clear(OriginalAtmosphereClones)
	end
end

local skyColorCard = createCard(VisualsPage, "SKY COLOR", "Changes the sky color locally; choose a color with the square button.", 12)

local skyColorToggle = Instance.new("TextButton")
skyColorToggle.Name = "Toggle_Sky_Color"
skyColorToggle.Size = UDim2.fromOffset(43, 23)
skyColorToggle.Position = UDim2.new(1, -58, 0.5, -11)
skyColorToggle.BackgroundColor3 = C.Panel
skyColorToggle.Text = ""
skyColorToggle.AutoButtonColor = false
skyColorToggle.Parent = skyColorCard
Instance.new("UICorner", skyColorToggle).CornerRadius = UDim.new(1, 0)

local skyColorKnob = Instance.new("Frame")
skyColorKnob.Size = UDim2.fromOffset(17, 17)
skyColorKnob.Position = UDim2.fromOffset(3, 3)
skyColorKnob.BackgroundColor3 = C.White
skyColorKnob.BorderSizePixel = 0
skyColorKnob.Parent = skyColorToggle
Instance.new("UICorner", skyColorKnob).CornerRadius = UDim.new(1, 0)

local function refreshSkyToggle()
	TweenService:Create(skyColorToggle, TweenInfo.new(0.16), {
		BackgroundColor3 = SkyColorEnabled and C.RedDark or C.Panel,
	}):Play()
	TweenService:Create(skyColorKnob, TweenInfo.new(0.16), {
		Position = SkyColorEnabled and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
	}):Play()
end

skyColorToggle.Activated:Connect(function()
	setSkyColor(not SkyColorEnabled)
	refreshSkyToggle()
end)
refreshSkyToggle()

local SkyPicker = Instance.new("Frame")
SkyPicker.Name = "DexterSkyColorPicker"
SkyPicker.Size = UDim2.fromOffset(220, 245)
SkyPicker.Position = UDim2.new(0.5, 115, 0.5, -120)
SkyPicker.BackgroundColor3 = C.Sidebar
SkyPicker.BorderSizePixel = 0
SkyPicker.Visible = false
SkyPicker.ZIndex = 60
SkyPicker.Parent = Screen
Instance.new("UICorner", SkyPicker).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", SkyPicker).Color = C.Red

local SkyPickerHeader = Instance.new("TextButton")
SkyPickerHeader.Name = "DragHeader"
SkyPickerHeader.Size = UDim2.new(1, 0, 0, 34)
SkyPickerHeader.BackgroundColor3 = C.Panel
SkyPickerHeader.BorderSizePixel = 0
SkyPickerHeader.Text = "SKY COLOR  •  SELECT"
SkyPickerHeader.TextColor3 = C.White
SkyPickerHeader.Font = Enum.Font.GothamBold
SkyPickerHeader.TextSize = 11
SkyPickerHeader.AutoButtonColor = false
SkyPickerHeader.ZIndex = 61
SkyPickerHeader.Parent = SkyPicker
Instance.new("UICorner", SkyPickerHeader).CornerRadius = UDim.new(0, 10)

local SkyPickerClose = Instance.new("TextButton")
SkyPickerClose.Size = UDim2.fromOffset(24, 24)
SkyPickerClose.Position = UDim2.new(1, -29, 0, 5)
SkyPickerClose.BackgroundColor3 = C.RedDark
SkyPickerClose.Text = "×"
SkyPickerClose.TextColor3 = C.White
SkyPickerClose.Font = Enum.Font.GothamBold
SkyPickerClose.TextSize = 16
SkyPickerClose.ZIndex = 62
SkyPickerClose.Parent = SkyPicker
Instance.new("UICorner", SkyPickerClose).CornerRadius = UDim.new(0, 6)
SkyPickerClose.Activated:Connect(function()
	SkyPicker.Visible = false
end)

local SkyPickerScroll = Instance.new("ScrollingFrame")
SkyPickerScroll.Name = "ColorList"
SkyPickerScroll.Size = UDim2.new(1, -16, 1, -47)
SkyPickerScroll.Position = UDim2.fromOffset(8, 40)
SkyPickerScroll.BackgroundTransparency = 1
SkyPickerScroll.BorderSizePixel = 0
SkyPickerScroll.ScrollBarThickness = 4
SkyPickerScroll.ScrollBarImageColor3 = C.Red
SkyPickerScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
SkyPickerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
SkyPickerScroll.ZIndex = 61
SkyPickerScroll.Parent = SkyPicker

local skyPickerLayout = Instance.new("UIListLayout")
skyPickerLayout.Padding = UDim.new(0, 5)
skyPickerLayout.SortOrder = Enum.SortOrder.LayoutOrder
skyPickerLayout.Parent = SkyPickerScroll

local skyColors = {
	{ "BLACK", Color3.fromRGB(0, 0, 0) },
	{ "WHITE", Color3.fromRGB(245, 245, 245) },
	{ "RED", Color3.fromRGB(235, 35, 55) },
	{ "ORANGE", Color3.fromRGB(255, 130, 35) },
	{ "YELLOW", Color3.fromRGB(255, 220, 45) },
	{ "GREEN", Color3.fromRGB(45, 205, 95) },
	{ "CYAN", Color3.fromRGB(35, 210, 220) },
	{ "BLUE", Color3.fromRGB(45, 105, 245) },
	{ "VIOLET", Color3.fromRGB(145, 65, 220) },
	{ "PINK", Color3.fromRGB(245, 90, 165) },
}

for index, colorInfo in ipairs(skyColors) do
	local colorButton = Instance.new("TextButton")
	colorButton.Name = "SkyColor_" .. colorInfo[1]
	colorButton.Size = UDim2.new(1, -2, 0, 27)
	colorButton.BackgroundColor3 = C.Card
	colorButton.BorderSizePixel = 0
	colorButton.Text = "   " .. colorInfo[1]
	colorButton.TextColor3 = C.White
	colorButton.TextSize = 10
	colorButton.Font = Enum.Font.GothamBold
	colorButton.TextXAlignment = Enum.TextXAlignment.Left
	colorButton.AutoButtonColor = false
	colorButton.LayoutOrder = index
	colorButton.ZIndex = 62
	colorButton.Parent = SkyPickerScroll
	Instance.new("UICorner", colorButton).CornerRadius = UDim.new(0, 5)

	local colorSwatch = Instance.new("Frame")
	colorSwatch.Size = UDim2.fromOffset(17, 17)
	colorSwatch.Position = UDim2.new(1, -23, 0.5, -8)
	colorSwatch.BackgroundColor3 = colorInfo[2]
	colorSwatch.BorderSizePixel = 0
	colorSwatch.ZIndex = 63
	colorSwatch.Parent = colorButton
	Instance.new("UICorner", colorSwatch).CornerRadius = UDim.new(0, 4)

	colorButton.Activated:Connect(function()
		SelectedSkyColor = colorInfo[2]
		applySkyColor()
		SkyPicker.Visible = false
	end)
end

local skyPickerDragging = false
local skyPickerDragInput: InputObject? = nil
local skyPickerDragStart = Vector3.zero
local skyPickerStartPosition = SkyPicker.Position

SkyPickerHeader.InputBegan:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		skyPickerDragging = true
		skyPickerDragStart = input.Position
		skyPickerStartPosition = SkyPicker.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				skyPickerDragging = false
			end
		end)
	end
end)

SkyPickerHeader.InputChanged:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		skyPickerDragInput = input
	end
end)

UIS.InputChanged:Connect(function(input: InputObject)
	if skyPickerDragging and input == skyPickerDragInput then
		local delta = input.Position - skyPickerDragStart
		SkyPicker.Position = UDim2.new(
			skyPickerStartPosition.X.Scale,
			skyPickerStartPosition.X.Offset + delta.X,
			skyPickerStartPosition.Y.Scale,
			skyPickerStartPosition.Y.Offset + delta.Y
		)
	end
end)

local skyColorPickerButton = Instance.new("TextButton")
skyColorPickerButton.Name = "OpenSkyColorPicker"
skyColorPickerButton.Size = UDim2.fromOffset(25, 25)
skyColorPickerButton.Position = UDim2.new(1, -91, 0.5, -12)
skyColorPickerButton.BackgroundColor3 = C.Red
skyColorPickerButton.Text = ""
skyColorPickerButton.AutoButtonColor = false
skyColorPickerButton.Parent = skyColorCard
Instance.new("UICorner", skyColorPickerButton).CornerRadius = UDim.new(0, 5)
local pickerButtonStroke = Instance.new("UIStroke")
pickerButtonStroke.Color = C.White
pickerButtonStroke.Thickness = 1
pickerButtonStroke.Parent = skyColorPickerButton
skyColorPickerButton.Activated:Connect(function()
	SkyPicker.Visible = not SkyPicker.Visible
end)

end
local LowBrightnessEnabled = false
local OriginalLightingSettings: { [string]: any }? = nil

local function setLowBrightness(state: boolean)
	if state == LowBrightnessEnabled then
		return
	end
	LowBrightnessEnabled = state

	if state then
		OriginalLightingSettings = {
			Brightness = Lighting.Brightness,
			Ambient = Lighting.Ambient,
			OutdoorAmbient = Lighting.OutdoorAmbient,
			ExposureCompensation = Lighting.ExposureCompensation,
		}
		Lighting.Brightness = 0.5
		Lighting.Ambient = Color3.fromRGB(20, 20, 20)
		Lighting.OutdoorAmbient = Color3.fromRGB(20, 20, 20)
		Lighting.ExposureCompensation = -0.5
	elseif OriginalLightingSettings then
		Lighting.Brightness = OriginalLightingSettings.Brightness
		Lighting.Ambient = OriginalLightingSettings.Ambient
		Lighting.OutdoorAmbient = OriginalLightingSettings.OutdoorAmbient
		Lighting.ExposureCompensation = OriginalLightingSettings.ExposureCompensation
		OriginalLightingSettings = nil
	end
end

createToggle(VisualsPage, "LOW BRIGHTNESS", "Reduces scene brightness locally; toggle off to restore it.", 13, false, setLowBrightness)

--// SETTINGS PAGE: AUTO GRAB GUN & FPS BOOST
section(SettingsPage, "GAME SETTINGS", 4)

local cachedGunDrop: BasePart? = nil

workspace.DescendantAdded:Connect(function(obj)
	if obj:IsA("BasePart") and obj.Name == "GunDrop" then
		cachedGunDrop = obj
	end
end)

workspace.DescendantRemoving:Connect(function(obj)
	if obj == cachedGunDrop then
		cachedGunDrop = nil
	end
end)

local function findGunDrop(): BasePart?
	if cachedGunDrop and cachedGunDrop.Parent then
		return cachedGunDrop
	end
	cachedGunDrop = nil
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and obj.Name == "GunDrop" then
			cachedGunDrop = obj
			return cachedGunDrop
		end
	end
	return nil
end

local function grabGun()
	if grabbing then
		return
	end
	grabbing = true

	local character = Player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local gun = findGunDrop()

	if root and gun then
		local previousPosition = root.CFrame
		root.CFrame = gun.CFrame + Vector3.new(0, 3, 0)
		task.wait(0.25)
		if root.Parent then
			root.CFrame = previousPosition
		end
	end

	task.wait(0.3)
	grabbing = false
end

createToggle(SettingsPage, "AUTO GRAB GUN", "Automatically detects a dropped gun.", 5, false, function(value: boolean)
	grabGunEnabled = value
	if value then
		task.spawn(function()
			while grabGunEnabled and Screen.Parent do
				if findGunDrop() then
					grabGun()
				end
				task.wait(1)
			end
		end)
	end
end)

local originalQuality: Enum.SavedQualitySetting? = nil

createToggle(SettingsPage, "FPS BOOST", "Reduce local rendering quality.", 6, false, function(value: boolean)
	if value then
		originalQuality = UserSettings().GameSettings.SavedQualityLevel
		pcall(function()
			UserSettings().GameSettings.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
		end)
	elseif originalQuality then
		pcall(function()
			UserSettings().GameSettings.SavedQualityLevel = originalQuality
		end)
	end
end)

--// AIMBOT & VISUAL HITBOX EXPANDER
local AimEnabled = false
local AimWallcheck = true
local AimFOV = 150
local AimSmooth = 18
local AimTargetPart = "Head"
local aimRoleCache: { [string]: boolean } = {}

local aimCircle = Instance.new("Frame")
aimCircle.Name = "DexterAimFOV"
aimCircle.AnchorPoint = Vector2.new(0.5, 0.5)
aimCircle.Size = UDim2.fromOffset(AimFOV * 2, AimFOV * 2)
aimCircle.BackgroundTransparency = 1
aimCircle.BorderSizePixel = 0
aimCircle.Visible = false
aimCircle.ZIndex = 20
aimCircle.Parent = Screen
Instance.new("UICorner", aimCircle).CornerRadius = UDim.new(1, 0)

local aimCircleStroke = Instance.new("UIStroke")
aimCircleStroke.Color = C.Red
aimCircleStroke.Thickness = 1.5
aimCircleStroke.Transparency = 0.15
aimCircleStroke.Parent = aimCircle

local function updateAimCircle()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	aimCircle.Position = UDim2.fromOffset(camera.ViewportSize.X * 0.5, camera.ViewportSize.Y * 0.5)
	aimCircle.Size = UDim2.fromOffset(AimFOV * 2, AimFOV * 2)
	aimCircle.Visible = AimEnabled
end

local function refreshAimRoles()
	local success, data = pcall(function()
		return GetData:InvokeServer()
	end)
	if not success or type(data) ~= "table" then
		return
	end

	table.clear(aimRoleCache)
	for playerName, info in pairs(data) do
		if type(info) == "table" and (info.Role == "Murderer" or info.Role == "Murder") then
			aimRoleCache[playerName] = true
		end
	end
end

local function getAimPart(character: Model?): BasePart?
	if not character then
		return nil
	end
	if AimTargetPart == "Head" then
		return character:FindFirstChild("Head") :: BasePart?
	end
	return (character:FindFirstChild("UpperTorso")
		or character:FindFirstChild("Torso")
		or character:FindFirstChild("HumanoidRootPart")) :: BasePart?
end

local function hasLineOfSight(targetCharacter: Model, targetPart: BasePart): boolean
	local camera = workspace.CurrentCamera
	if not camera then
		return false
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	if Player.Character then
		params.FilterDescendantsInstances = { Player.Character }
	end

	local origin = camera.CFrame.Position
	local direction = targetPart.Position - origin
	local result = workspace:Raycast(origin, direction, params)
	return result == nil or result.Instance:IsDescendantOf(targetCharacter)
end

local function findAimTarget(): Player?
	local camera = workspace.CurrentCamera
	if not camera then
		return nil
	end

	local center = Vector2.new(camera.ViewportSize.X * 0.5, camera.ViewportSize.Y * 0.5)
	local bestPlayer: Player? = nil
	local bestDistance = AimFOV

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= Player and aimRoleCache[plr.Name] then
			local character = plr.Character
			local targetPart = getAimPart(character)
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if targetPart and humanoid and humanoid.Health > 0 then
				local screenPosition, onScreen = camera:WorldToViewportPoint(targetPart.Position)
				if onScreen and screenPosition.Z > 0 then
					local distance = (Vector2.new(screenPosition.X, screenPosition.Y) - center).Magnitude
					if distance <= bestDistance and (not AimWallcheck or hasLineOfSight(character, targetPart)) then
						bestDistance = distance
						bestPlayer = plr
					end
				end
			end
		end
	end

	return bestPlayer
end

local function updateAimCamera()
	if not AimEnabled then
		return
	end
	local camera = workspace.CurrentCamera
	local target = findAimTarget()
	if not camera or not target then
		return
	end

	local targetPart = getAimPart(target.Character)
	if not targetPart then
		return
	end

	local desired = CFrame.lookAt(camera.CFrame.Position, targetPart.Position)
	local smoothFactor = math.clamp(1 / math.max(AimSmooth * 0.12, 1), 0.02, 1)
	camera.CFrame = camera.CFrame:Lerp(desired, smoothFactor)
end

section(AimPage, "CAMERA TRACKING", 4)

createToggle(AimPage, "AIMBOT", "Tracks the test Murderer character inside the FOV.", 5, false, function(value: boolean)
	AimEnabled = value
	updateAimCircle()
end)

createNumberInput(AimPage, "FOV", "Adjust the targeting radius in pixels (30-500).", 6, 150, 30, 500, function(value: number)
	AimFOV = value
	updateAimCircle()
end)

createNumberInput(AimPage, "AIM SMOOTH", "1 = faster tracking, 100 = smoother tracking.", 7, 18, 1, 100, function(value: number)
	AimSmooth = value
end)

createToggle(AimPage, "WALLCHECK", "Only tracks the target when there is a clear line of sight.", 8, true, function(value: boolean)
	AimWallcheck = value
end)

local targetPartCard = createCard(AimPage, "TARGET PART", "Choose which body part to track and expand visually.", 9)

local targetPartButton = Instance.new("TextButton")
targetPartButton.Name = "AimTargetPartSelector"
targetPartButton.Size = UDim2.fromOffset(88, 30)
targetPartButton.Position = UDim2.new(1, -103, 0.5, -15)
targetPartButton.BackgroundColor3 = C.RedDark
targetPartButton.Text = AimTargetPart
targetPartButton.TextColor3 = C.White
targetPartButton.TextSize = 11
targetPartButton.Font = Enum.Font.GothamBold
targetPartButton.AutoButtonColor = false
targetPartButton.Parent = targetPartCard
Instance.new("UICorner", targetPartButton).CornerRadius = UDim.new(0, 6)

--// HITBOX EXPANDER VISUAL
local HitboxPreviewEnabled = false
local HitboxExpand = 4
local HitboxTransparency = 45
local HitboxOriginals: { [Player]: { Part: BasePart, Size: Vector3, LocalTransparencyModifier: number } } = {}

local function getHitboxPart(character: Model?): BasePart?
	if not character then
		return nil
	end
	if AimTargetPart == "Head" then
		return character:FindFirstChild("Head") :: BasePart?
	end
	return (character:FindFirstChild("UpperTorso")
		or character:FindFirstChild("Torso")
		or character:FindFirstChild("HumanoidRootPart")) :: BasePart?
end

local function restoreHitboxPart(plr: Player)
	local saved = HitboxOriginals[plr]
	if not saved then
		return
	end
	if saved.Part and saved.Part.Parent then
		saved.Part.Size = saved.Size
		saved.Part.LocalTransparencyModifier = saved.LocalTransparencyModifier
	end
	HitboxOriginals[plr] = nil
end

local function restoreAllHitboxes()
	for plr in pairs(HitboxOriginals) do
		restoreHitboxPart(plr)
	end
end

local function updateHitboxPreview()
	if not HitboxPreviewEnabled then
		restoreAllHitboxes()
		return
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == Player then
			restoreHitboxPart(plr)
			continue
		end

		local character = plr.Character
		local part = getHitboxPart(character)
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		if not part or not humanoid or humanoid.Health <= 0 or HitboxExpand <= 0 then
			restoreHitboxPart(plr)
			continue
		end

		local saved = HitboxOriginals[plr]
		if saved and saved.Part ~= part then
			restoreHitboxPart(plr)
			saved = nil
		end

		if not saved then
			saved = {
				Part = part,
				Size = part.Size,
				LocalTransparencyModifier = part.LocalTransparencyModifier,
			}
			HitboxOriginals[plr] = saved
		end

		local expansion = HitboxExpand * 2
		part.Size = saved.Size + Vector3.new(expansion, expansion, expansion)
		part.LocalTransparencyModifier = math.clamp(HitboxTransparency / 100, 0, 1)
	end
end

targetPartButton.Activated:Connect(function()
	AimTargetPart = (AimTargetPart == "Head") and "Torso" or "Head"
	targetPartButton.Text = AimTargetPart
	updateHitboxPreview()
end)

section(AimPage, "HITBOX MODIFIER", 10)

createToggle(AimPage, "EXPAND HITBOX", "Visual local hitbox expansion for all players.", 11, false, function(value: boolean)
	HitboxPreviewEnabled = value
	if value then
		updateHitboxPreview()
	else
		restoreAllHitboxes()
	end
end)

createNumberInput(AimPage, "HITBOX SIZE", "Visual expansion amount (0-20 studs).", 12, HitboxExpand, 0, 20, function(value: number)
	HitboxExpand = value
	updateHitboxPreview()
end)

createNumberInput(AimPage, "HITBOX TRANSPARENCY", "0 = opaque, 100 = invisible.", 13, HitboxTransparency, 0, 100, function(value: number)
	HitboxTransparency = value
	updateHitboxPreview()
end)

Players.PlayerRemoving:Connect(function(plr)
	restoreHitboxPart(plr)
end)

local function watchHitboxCharacter(plr: Player)
	plr.CharacterAdded:Connect(function()
		restoreHitboxPart(plr)
		if HitboxPreviewEnabled then
			task.wait(0.35)
			updateHitboxPreview()
		end
	end)
end

Players.PlayerAdded:Connect(watchHitboxCharacter)
for _, plr in ipairs(Players:GetPlayers()) do
	if plr ~= Player then
		watchHitboxCharacter(plr)
	end
end

task.spawn(function()
	while Screen.Parent do
		if AimEnabled then
			refreshAimRoles()
		else
			table.clear(aimRoleCache)
		end
		task.wait(1)
	end
end)

--// MOVEMENT PAGE: WALKSPEED, JUMPPOWER, FLY, NOCLIP & AUTO FARM
section(MovementPage, "MOVEMENT OPTIONS", 4)

local WalkSpeed = 16
local JumpPower = 50
local FlySpeed = 50
local flyEnabled = false
local noclipEnabled = false
local autoFarmNoClipActive = false

local flyConnection: RBXScriptConnection? = nil
local noclipConnection: RBXScriptConnection? = nil
local flyBV: BodyVelocity? = nil
local flyBG: BodyGyro? = nil
local noclipOriginalCollision: { [BasePart]: boolean } = {}

local function applyMovementValues(humanoid: Humanoid?)
	if not humanoid or not humanoid.Parent then
		return
	end
	pcall(function()
		if humanoid.WalkSpeed ~= WalkSpeed then
			humanoid.WalkSpeed = WalkSpeed
		end
		if not humanoid.UseJumpPower then
			humanoid.UseJumpPower = true
		end
		if humanoid.JumpPower ~= JumpPower then
			humanoid.JumpPower = JumpPower
		end
	end)
end

local function cacheHumanoid(character: Model?)
	cachedHumanoid = nil
	if not character then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 10)
	if humanoid and humanoid:IsA("Humanoid") and Player.Character == character then
		cachedHumanoid = humanoid
		applyMovementValues(humanoid)
	end
end

if Player.Character then
	task.spawn(cacheHumanoid, Player.Character)
end

Player.CharacterAdded:Connect(function(character)
	task.spawn(cacheHumanoid, character)
end)

Player.CharacterRemoving:Connect(function(character)
	if cachedHumanoid and cachedHumanoid.Parent == character then
		cachedHumanoid = nil
	end
end)

local function restoreNoClipCollision()
	for part, oldValue in pairs(noclipOriginalCollision) do
		if part and part.Parent then
			part.CanCollide = oldValue
		end
		noclipOriginalCollision[part] = nil
	end
end

local function applyNoClip()
	local character = Player.Character
	if not (noclipEnabled or autoFarmNoClipActive) or not character then
		restoreNoClipCollision()
		return
	end
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			if noclipOriginalCollision[part] == nil then
				noclipOriginalCollision[part] = part.CanCollide
			end
			part.CanCollide = false
		end
	end
end

local function setNoClipState(state: boolean)
	noclipEnabled = state
	if state then
		if not noclipConnection then
			noclipConnection = RunService.Stepped:Connect(applyNoClip)
		end
		applyNoClip()
	elseif not autoFarmNoClipActive then
		if noclipConnection then
			noclipConnection:Disconnect()
			noclipConnection = nil
		end
		restoreNoClipCollision()
	end
end

createNumberInput(MovementPage, "WALKSPEED", "Adjust speed from 1 to 100.", 5, 16, 1, 100, function(value: number)
	WalkSpeed = value
	applyMovementValues(cachedHumanoid)
end)

createNumberInput(MovementPage, "JUMP POWER", "Adjust jump power from 1 to 50.", 6, 50, 1, 50, function(value: number)
	JumpPower = value
	applyMovementValues(cachedHumanoid)
end)

createNumberInput(MovementPage, "FLY SPEED", "Adjust flight speed from 1 to 100.", 7, 50, 1, 100, function(value: number)
	FlySpeed = value
end)

local flyKeys = { W = false, A = false, S = false, D = false, Space = false, LeftControl = false }
local flyInputBegan: RBXScriptConnection? = nil
local flyInputEnded: RBXScriptConnection? = nil

local function stopFly()
	flyEnabled = false
	if flyConnection then
		flyConnection:Disconnect()
		flyConnection = nil
	end
	if flyInputBegan then
		flyInputBegan:Disconnect()
		flyInputBegan = nil
	end
	if flyInputEnded then
		flyInputEnded:Disconnect()
		flyInputEnded = nil
	end
	if flyBV then
		flyBV:Destroy()
		flyBV = nil
	end
	if flyBG then
		flyBG:Destroy()
		flyBG = nil
	end
	for key in pairs(flyKeys) do
		flyKeys[key] = false
	end
	local humanoid = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.PlatformStand = false
	end
end

local function startFly()
	local character = Player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then
		flyEnabled = false
		return
	end

	if flyBV then
		flyBV:Destroy()
	end
	if flyBG then
		flyBG:Destroy()
	end

	local bv = Instance.new("BodyVelocity")
	bv.Name = "DexterFlyVelocity"
	bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
	bv.P = 1e4
	bv.Velocity = Vector3.zero
	bv.Parent = root
	flyBV = bv

	local bg = Instance.new("BodyGyro")
	bg.Name = "DexterFlyGyro"
	bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
	bg.P = 9e4
	bg.D = 900
	bg.CFrame = workspace.CurrentCamera and workspace.CurrentCamera.CFrame or root.CFrame
	bg.Parent = root
	flyBG = bg

	humanoid.PlatformStand = true

	flyInputBegan = UIS.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if processed then
			return
		end
		if flyKeys[input.KeyCode.Name] ~= nil then
			flyKeys[input.KeyCode.Name] = true
		end
	end)

	flyInputEnded = UIS.InputEnded:Connect(function(input: InputObject)
		if flyKeys[input.KeyCode.Name] ~= nil then
			flyKeys[input.KeyCode.Name] = false
		end
	end)

	flyConnection = RunService.RenderStepped:Connect(function()
		if not flyEnabled or not root.Parent or not humanoid.Parent then
			stopFly()
			return
		end
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end

		local move = Vector3.zero
		local look = camera.CFrame.LookVector
		local right = camera.CFrame.RightVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		local flatRight = Vector3.new(right.X, 0, right.Z)
		if flatLook.Magnitude > 0 then
			flatLook = flatLook.Unit
		end
		if flatRight.Magnitude > 0 then
			flatRight = flatRight.Unit
		end

		if flyKeys.W then
			move += flatLook
		end
		if flyKeys.S then
			move -= flatLook
		end
		if flyKeys.D then
			move += flatRight
		end
		if flyKeys.A then
			move -= flatRight
		end
		if flyKeys.Space then
			move += Vector3.yAxis
		end
		if flyKeys.LeftControl then
			move -= Vector3.yAxis
		end

		if move.Magnitude > 0 then
			move = move.Unit
		end
		bv.Velocity = move * FlySpeed
		bg.CFrame = CFrame.lookAt(root.Position, root.Position + look)
	end)
end

createToggle(MovementPage, "FLY", "WASD to move, Space to rise and Left Ctrl to descend.", 8, false, function(value: boolean)
	if value then
		flyEnabled = true
		startFly()
	else
		stopFly()
	end
end)

Player.CharacterAdded:Connect(function()
	if flyEnabled then
		stopFly()
		task.wait(0.5)
		flyEnabled = true
		startFly()
	end
end)

createToggle(MovementPage, "NO-CLIP", "Disables collision on your character while enabled.", 9, false, function(value: boolean)
	setNoClipState(value)
end)

--// AUTO FARM (AL RAS DE LAS MONEDAS)
local stopAutoFarm
do
section(MovementPage, "SNOWFLAKE FARM", 10)

local AutoFarmEnabled = false
local FarmSpeed = 24
local FastSpeed = 24
local FarmMethod = "Fast"
local CoinDownLimit = 40
local ResetOnFullBag = false
local BlackScreenEnabled = false
local AutoFarmCollected = 0
local AutoFarmGeneration = 0
local AutoFarmLockedYaw: number? = nil

-- Coin Size automático mientras Auto Farm está activo.
-- Se guardan los tamaños originales para restaurarlos al detenerlo.
local AutoFarmCoinSize = Vector3.new(5, 5, 5)
local AutoFarmCoinOriginalSizes: { [BasePart]: Vector3 } = {}
local AutoFarmCoinAddedConnection: RBXScriptConnection? = nil

-- Opción independiente: amplía TODAS las Coin_Server a 20x20x20.
-- Tiene prioridad sobre el tamaño 5x5x5 del Auto Farm mientras esté activa.
local AllCoins20Enabled = false
local AllCoins20Size = Vector3.new(20, 20, 20)
local AllCoins20OriginalSizes: { [BasePart]: Vector3 } = {}
local AllCoins20AddedConnection: RBXScriptConnection? = nil

local function isCoinServerPart(instance: Instance): boolean
    return instance.Name == "Coin_Server" and instance:IsA("BasePart")
end

local function applyAllCoins20Size(instance: Instance)
    if not AllCoins20Enabled or not isCoinServerPart(instance) then
        return
    end
    local part = instance :: BasePart
    if AllCoins20OriginalSizes[part] == nil then
        AllCoins20OriginalSizes[part] = AutoFarmCoinOriginalSizes[part] or part.Size
    end
    pcall(function()
        part.Size = AllCoins20Size
    end)
end

local function setAllCoins20Size(active: boolean)
    AllCoins20Enabled = active
    if active then
        for _, instance in ipairs(workspace:GetDescendants()) do
            applyAllCoins20Size(instance)
        end
        if not AllCoins20AddedConnection then
            AllCoins20AddedConnection = workspace.DescendantAdded:Connect(function(instance)
                if AllCoins20Enabled then
                    task.defer(applyAllCoins20Size, instance)
                end
            end)
        end
    else
        if AllCoins20AddedConnection then
            AllCoins20AddedConnection:Disconnect()
            AllCoins20AddedConnection = nil
        end
        for part, originalSize in pairs(AllCoins20OriginalSizes) do
            if part and part.Parent then
                pcall(function()
                    part.Size = AutoFarmEnabled and AutoFarmCoinSize or originalSize
                end)
            end
            AllCoins20OriginalSizes[part] = nil
        end
    end
end

local function applyAutoFarmCoinSize(instance: Instance)
    if not AutoFarmEnabled or AllCoins20Enabled or instance.Name ~= "Coin_Server" or not instance:IsA("BasePart") then
        return
    end
    local part = instance :: BasePart
    if AutoFarmCoinOriginalSizes[part] == nil then
        AutoFarmCoinOriginalSizes[part] = part.Size
    end
    pcall(function()
        part.Size = AutoFarmCoinSize
    end)
end

local function setAutoFarmCoinSize(active: boolean)
    if active then
        for _, instance in ipairs(workspace:GetDescendants()) do
            applyAutoFarmCoinSize(instance)
        end
        if not AutoFarmCoinAddedConnection then
            AutoFarmCoinAddedConnection = workspace.DescendantAdded:Connect(function(instance)
                if AutoFarmEnabled then
                    task.defer(applyAutoFarmCoinSize, instance)
                end
            end)
        end
    else
        if AutoFarmCoinAddedConnection then
            AutoFarmCoinAddedConnection:Disconnect()
            AutoFarmCoinAddedConnection = nil
        end
        for part, originalSize in pairs(AutoFarmCoinOriginalSizes) do
            if part and part.Parent then
                pcall(function()
                    part.Size = AllCoins20Enabled and AllCoins20Size or originalSize
                end)
            end
            AutoFarmCoinOriginalSizes[part] = nil
        end
    end
end

-- Mantiene el HumanoidRootPart sin anclar durante el recorrido.
-- Esto permite que la física normal genere contactos Touched con las monedas.
local AutoFarmAnchoredRoots: { [BasePart]: boolean } = {}

local function setAutoFarmFlight(root: BasePart?, active: boolean)
    if not root or not root.Parent then
        return
    end

    if active then
        if AutoFarmAnchoredRoots[root] == nil then
            AutoFarmAnchoredRoots[root] = root.Anchored
        end
        root.Anchored = false
    else
        local originalAnchored = AutoFarmAnchoredRoots[root]
        if originalAnchored ~= nil then
            root.Anchored = originalAnchored
            AutoFarmAnchoredRoots[root] = nil
        end
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
end

-- Posiciona el centro del personaje por debajo del centro de la moneda.
-- En la pose acostada, el grosor vertical del cuerpo es mucho menor que
-- la altura total del avatar de pie. Dejamos un pequeño solapamiento para
-- que una parte corporal pueda entrar en contacto con la hitbox invisible.
local SUPINE_BODY_HALF_THICKNESS = 0.48
local UNDER_COIN_OVERLAP = 0.03

local function getUnderCoinPosition(coinPart: BasePart): Vector3
	local offsetY = (coinPart.Size.Y * 0.5) + SUPINE_BODY_HALF_THICKNESS - UNDER_COIN_OVERLAP
	return coinPart.Position - Vector3.new(0, offsetY, 0)
end

local AutoFarmCard = createCard(
	MovementPage,
	"SNOWFLAKE FARM",
	"Collected this session: 0",
	11
)

local AutoFarmStatusLabel: TextLabel? = nil
for _, child in ipairs(AutoFarmCard:GetChildren()) do
	if child:IsA("TextLabel") and string.find(child.Text, "Collected this session", 1, true) then
		AutoFarmStatusLabel = child
		break
	end
end

local AutoFarmActionBtn = Instance.new("TextButton")
AutoFarmActionBtn.Name = "AutoFarmActionBtn"
AutoFarmActionBtn.Size = UDim2.fromOffset(105, 30)
AutoFarmActionBtn.Position = UDim2.new(1, -118, 0.5, -15)
AutoFarmActionBtn.BackgroundColor3 = C.RedDark
AutoFarmActionBtn.Text = "START FARM"
AutoFarmActionBtn.TextColor3 = C.White
AutoFarmActionBtn.TextSize = 9
AutoFarmActionBtn.Font = Enum.Font.GothamBold
AutoFarmActionBtn.AutoButtonColor = false
AutoFarmActionBtn.Parent = AutoFarmCard
Instance.new("UICorner", AutoFarmActionBtn).CornerRadius = UDim.new(0, 6)

local function refreshAutoFarmStatusText(extra: string?)
	if AutoFarmStatusLabel then
		local baseText = "Collected this session: " .. tostring(AutoFarmCollected)
		AutoFarmStatusLabel.Text = extra and (extra .. " (" .. baseText .. ")") or baseText
	end
end

local function setAutoFarmNoclip(state: boolean)
	autoFarmNoClipActive = state
	if state then
		if not noclipConnection then
			noclipConnection = RunService.Stepped:Connect(applyNoClip)
		end
		applyNoClip()
	elseif not noclipEnabled then
		if noclipConnection then
			noclipConnection:Disconnect()
			noclipConnection = nil
		end
		restoreNoClipCollision()
	end
end

local function setSupineHumanoidState(humanoid: Humanoid?, active: boolean)
	if not humanoid or not humanoid.Parent then
		return
	end
	pcall(function()
		humanoid.PlatformStand = active
		humanoid.AutoRotate = not active
		humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, not active)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, not active)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, not active)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Freefall, not active)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, not active)
		if active then
			humanoid:ChangeState(Enum.HumanoidStateType.Physics)
		else
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end)
end

-- Balanceo lateral continuo: inclina el cuerpo a derecha e izquierda
-- sin girarlo por completo ni alterar su posición de recolección.
local SUPINE_LEAN_ANGLE = math.rad(9)
local SUPINE_LEAN_PERIOD = 3.8

local function buildSupineCFrame(pos: Vector3, yawRadians: number): CFrame
	-- Pose horizontal: permanece boca arriba, con el rostro orientado hacia arriba.
	local horizontalRot = CFrame.fromEulerAnglesYXZ(0, yawRadians, 0)
	local lyingOnBackRot = CFrame.fromMatrix(
		Vector3.zero,
		-Vector3.zAxis, -- eje local X: lateral
		Vector3.xAxis,  -- eje local Y: dirección de la cabeza
		-Vector3.yAxis  -- eje local -Z: rostro hacia arriba
	)

	-- La inclinación cambia suavemente entre -9° y +9° todo el tiempo.
	-- Se aplica sobre el eje longitudinal del personaje ya acostado.
	local lean = math.sin((os.clock() / SUPINE_LEAN_PERIOD) * (math.pi * 2)) * SUPINE_LEAN_ANGLE
	local continuousLean = CFrame.fromAxisAngle(Vector3.yAxis, lean)

	return CFrame.new(pos) * horizontalRot * lyingOnBackRot * continuousLean
end

--// AUTO FARM: INVISIBILIDAD LOCAL DEL PERSONAJE
-- Se guarda cada valor original para restaurarlo exactamente al detener el farm.
local AutoFarmInvisibleEnabled = false
local AutoFarmHiddenCharacter: Model? = nil
local AutoFarmHiddenHumanoid: Humanoid? = nil
local AutoFarmOriginalDisplayDistance: Enum.HumanoidDisplayDistanceType? = nil
local AutoFarmVisualConnection: RBXScriptConnection? = nil
local AutoFarmHiddenVisuals: { [Instance]: { Property: string, Value: any } } = {}

local function hideAutoFarmVisual(instance: Instance)
	if not AutoFarmInvisibleEnabled or not instance or not instance.Parent then
		return
	end
	if AutoFarmHiddenVisuals[instance] then
		return
	end

	local property: string? = nil
	local hiddenValue: any = nil

	if instance:IsA("BasePart") then
		property = "LocalTransparencyModifier"
		hiddenValue = 1
	elseif instance:IsA("Decal") or instance:IsA("Texture") then
		property = "Transparency"
		hiddenValue = 1
	elseif instance:IsA("ParticleEmitter") or instance:IsA("Trail") or instance:IsA("Beam")
		or instance:IsA("Highlight") or instance:IsA("BillboardGui") or instance:IsA("SurfaceGui")
		or instance:IsA("PointLight") or instance:IsA("SpotLight") or instance:IsA("SurfaceLight")
		or instance:IsA("Fire") or instance:IsA("Smoke") or instance:IsA("Sparkles") then
		property = "Enabled"
		hiddenValue = false
	elseif instance:IsA("ForceField") then
		property = "Visible"
		hiddenValue = false
	end

	if not property then
		return
	end

	local ok, originalValue = pcall(function()
		return (instance :: any)[property :: string]
	end)
	if not ok then
		return
	end

	AutoFarmHiddenVisuals[instance] = {
		Property = property,
		Value = originalValue,
	}
	pcall(function()
		(instance :: any)[property :: string] = hiddenValue
	end)
end

local function restoreAutoFarmVisibility()
	if AutoFarmVisualConnection then
		AutoFarmVisualConnection:Disconnect()
		AutoFarmVisualConnection = nil
	end

	for instance, saved in pairs(AutoFarmHiddenVisuals) do
		if instance and instance.Parent then
			pcall(function()
				(instance :: any)[saved.Property] = saved.Value
			end)
		end
		AutoFarmHiddenVisuals[instance] = nil
	end

	if AutoFarmHiddenHumanoid and AutoFarmHiddenHumanoid.Parent and AutoFarmOriginalDisplayDistance then
		pcall(function()
			AutoFarmHiddenHumanoid.DisplayDistanceType = AutoFarmOriginalDisplayDistance :: Enum.HumanoidDisplayDistanceType
		end)
	end
	AutoFarmHiddenHumanoid = nil
	AutoFarmOriginalDisplayDistance = nil
	AutoFarmHiddenCharacter = nil
	AutoFarmInvisibleEnabled = false
end

local function setAutoFarmInvisible(state: boolean)
	if not state then
		restoreAutoFarmVisibility()
		return
	end

	local character = Player.Character
	if not character then
		return
	end

	if AutoFarmHiddenCharacter ~= character then
		restoreAutoFarmVisibility()
		AutoFarmInvisibleEnabled = true
		AutoFarmHiddenCharacter = character
	else
		AutoFarmInvisibleEnabled = true
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		if AutoFarmHiddenHumanoid ~= humanoid then
			AutoFarmHiddenHumanoid = humanoid
			AutoFarmOriginalDisplayDistance = humanoid.DisplayDistanceType
		end
		pcall(function()
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end)
	end

	for _, descendant in ipairs(character:GetDescendants()) do
		hideAutoFarmVisual(descendant)
	end

	if not AutoFarmVisualConnection then
		AutoFarmVisualConnection = character.DescendantAdded:Connect(function(descendant)
			task.defer(function()
				if AutoFarmInvisibleEnabled and AutoFarmHiddenCharacter == character then
					hideAutoFarmVisual(descendant)
				end
			end)
		end)
	end
end

local function getCoinPart(instance: Instance): BasePart?
	-- En esta copia, Coin_Server puede ser una Part o un contenedor/Model.
	if instance:IsA("BasePart") then
		return instance
	end

	-- Primero buscar hitboxes/partes con nombres habituales, incluso anidadas.
	for _, wantedName in ipairs({ "Hitbox", "Coin", "CoinVisual", "Handle", "Coin_Server" }) do
		local found = instance:FindFirstChild(wantedName, true)
		if found and found:IsA("BasePart") then
			return found
		end
	end

	if instance:IsA("Model") and instance.PrimaryPart then
		return instance.PrimaryPart
	end

	-- Preferir una pieza que realmente pueda recibir contacto.
	local fallback: BasePart? = nil
	for _, descendant in ipairs(instance:GetDescendants()) do
		if descendant:IsA("BasePart") then
			if descendant.CanTouch and descendant.Transparency < 0.95 then
				return descendant
			end
			fallback = fallback or descendant
		end
	end
	return fallback
end

local function isCoinAvailable(coinObject: Instance, coinPart: BasePart): boolean
	if not coinObject.Parent or not coinObject:IsDescendantOf(workspace) then
		return false
	end
	if not coinPart.Parent or not coinPart:IsDescendantOf(workspace) then
		return false
	end
	-- Coin_Server puede ser una hitbox invisible (Transparency = 1).
	-- La transparencia visual no determina si la moneda sigue activa.
	return true
end

local function collectCoinTargets()
	-- Detecta automáticamente Workspace.<Mapa>.CoinContainer en todos los mapas.
	local targets = {}
	local seen: { [Instance]: boolean } = {}
	local character = Player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local origin = root and root.Position or Vector3.zero

	for _, map in ipairs(workspace:GetChildren()) do
		local coinContainer = map:FindFirstChild("CoinContainer")
		if coinContainer then
			for _, descendant in ipairs(coinContainer:GetDescendants()) do
				if descendant.Name == "Coin_Server" and not seen[descendant] then
					seen[descendant] = true
					local coinPart = getCoinPart(descendant)
					if coinPart and isCoinAvailable(descendant, coinPart) and coinPart.CanTouch then
						table.insert(targets, {
							Object = descendant,
							Part = coinPart,
							Distance = (coinPart.Position - origin).Magnitude,
						})
					end
				end
			end
		end
	end

	table.sort(targets, function(a, b)
		return a.Distance < b.Distance
	end)
	return targets
end

-- Collection is detected from the actual game object disappearing.

stopAutoFarm = function(statusNote: string?)
	AutoFarmEnabled = false
    setAutoFarmCoinSize(false)
	AutoFarmGeneration += 1
	AutoFarmLockedYaw = nil
	local character = Player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	setAutoFarmFlight(root, false)
	setSupineHumanoidState(hum, false)
	setAutoFarmInvisible(false)
	setAutoFarmNoclip(false)
	AutoFarmActionBtn.Text = "START FARM"
	AutoFarmActionBtn.BackgroundColor3 = C.RedDark
	refreshAutoFarmStatusText(statusNote or "Stopped")
end

local function triggerFullBagReset(generation: number)
	refreshAutoFarmStatusText("Full bag -> Resetting")
	task.wait(0.25)
	if not AutoFarmEnabled or generation ~= AutoFarmGeneration then
		return
	end
	local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
	setSupineHumanoidState(hum, false)
	if hum and hum.Health > 0 then
		hum.Health = 0
	end
	AutoFarmCollected = 0
	refreshAutoFarmStatusText("Waiting respawn")
	task.wait(1.5)
end

local function moveSupineToTarget(
    character: Model,
    root: BasePart,
    humanoid: Humanoid,
    coinObject: Instance,
    coinPart: BasePart,
    generation: number
): boolean
    local reachedAt: number? = nil

    while AutoFarmEnabled and generation == AutoFarmGeneration and Screen.Parent do
        if not character.Parent or not root.Parent or not humanoid.Parent or humanoid.Health <= 0 then
            return false
        end

        if not isCoinAvailable(coinObject, coinPart) then
            root.AssemblyLinearVelocity = Vector3.zero
            root:SetAttribute("DexterFarmLockedY", nil)
            return true
        end

        local dt = RunService.Heartbeat:Wait()
        if not AutoFarmEnabled or generation ~= AutoFarmGeneration then
            break
        end

        if not isCoinAvailable(coinObject, coinPart) then
            root.AssemblyLinearVelocity = Vector3.zero
            root:SetAttribute("DexterFarmLockedY", nil)
            return true
        end

        -- Desplazamiento estrictamente horizontal: la altura queda fijada
        -- a la que tenía el personaje al comenzar este trayecto.
        local lockedY = root:GetAttribute("DexterFarmLockedY")
        if typeof(lockedY) ~= "number" then
            lockedY = root.Position.Y
            root:SetAttribute("DexterFarmLockedY", lockedY)
        end

        local targetPos = Vector3.new(coinPart.Position.X, lockedY, coinPart.Position.Z)
        local delta = targetPos - root.Position
        local flatDelta = Vector3.new(delta.X, 0, delta.Z)
        local distance = flatDelta.Magnitude
        local speed = math.clamp(FarmMethod == "Fast" and FastSpeed or FarmSpeed, 1, 100)

        if distance > 0.45 then
            reachedAt = nil
            local direction = flatDelta.Unit

            -- Movimiento horizontal sin sumar impulso vertical por gravedad.
            -- La corrección vertical usa únicamente el error de altura actual;
            -- no añade workspace.Gravity * dt, que podía acumular deriva hacia arriba.
            local heightError = lockedY - root.Position.Y
            local verticalCorrection = math.clamp(heightError * 4, -8, 8)
            root.AssemblyLinearVelocity = Vector3.new(
                direction.X * speed,
                verticalCorrection,
                direction.Z * speed
            )
            root.AssemblyAngularVelocity = Vector3.zero

            if flatDelta.Magnitude > 0.05 then
                root.CFrame = CFrame.lookAt(root.Position, root.Position + direction)
            end
        else
            -- Quieto junto a la hitbox: no aplicar compensación positiva vertical.
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            reachedAt = reachedAt or os.clock()
            -- Give the touch/collection handler only a short moment to register.
            -- As soon as the coin disappears, the check at the top of the loop
            -- returns immediately and the outer loop selects another target.
            if os.clock() - reachedAt >= 0.25 then
                root:SetAttribute("DexterFarmLockedY", nil)
                return false
            end
        end
    end

    root.AssemblyLinearVelocity = Vector3.zero
    root:SetAttribute("DexterFarmLockedY", nil)
    return false
end

local function startAutoFarm()
	if AutoFarmEnabled then
		stopAutoFarm("Stopped")
		return
	end

	local character = Player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then
		refreshAutoFarmStatusText("Character not ready")
		return
	end

	AutoFarmGeneration += 1
	local thisGeneration = AutoFarmGeneration
	AutoFarmEnabled = true
    setAutoFarmCoinSize(true)
	AutoFarmCollected = 0
	AutoFarmActionBtn.Text = "STOP FARM"
	AutoFarmActionBtn.BackgroundColor3 = C.Red
	setAutoFarmNoclip(true)
	setSupineHumanoidState(humanoid, false)
	setAutoFarmInvisible(false)
	setAutoFarmFlight(root, true)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	refreshAutoFarmStatusText("Snowflake farm ON")

	task.spawn(function()
		while AutoFarmEnabled and thisGeneration == AutoFarmGeneration and Screen.Parent do
			if ResetOnFullBag and CoinDownLimit > 0 and AutoFarmCollected >= CoinDownLimit then
				triggerFullBagReset(thisGeneration)
				continue
			end

			local targets = collectCoinTargets()
			if #targets == 0 then
				refreshAutoFarmStatusText("No snowflakes found")
				task.wait(0.6)
			else
				refreshAutoFarmStatusText("Found " .. tostring(#targets) .. " snowflakes")
				for _, target in ipairs(targets) do
					if not AutoFarmEnabled or thisGeneration ~= AutoFarmGeneration then
						break
					end
					if ResetOnFullBag and CoinDownLimit > 0 and AutoFarmCollected >= CoinDownLimit then
						triggerFullBagReset(thisGeneration)
						break
					end

					local currentCharacter = Player.Character
					local currentRoot = currentCharacter and currentCharacter:FindFirstChild("HumanoidRootPart") :: BasePart?
					local currentHumanoid = currentCharacter and currentCharacter:FindFirstChildOfClass("Humanoid")

					if currentCharacter and currentRoot and currentHumanoid and currentHumanoid.Health > 0
						and isCoinAvailable(target.Object, target.Part) then
						refreshAutoFarmStatusText("Flying to snowflakes")
						local collected = moveSupineToTarget(
							currentCharacter,
							currentRoot,
							currentHumanoid,
							target.Object,
							target.Part,
							thisGeneration
						)
						if collected and AutoFarmEnabled and thisGeneration == AutoFarmGeneration then
							AutoFarmCollected += 1
							refreshAutoFarmStatusText("Flying to snowflakes")
						end
					end
				end
			end
		end
	end)
end

AutoFarmActionBtn.Activated:Connect(startAutoFarm)

createNumberInput(MovementPage, "FLIGHT SPEED", "Flight speed toward each snowflake (1 - 100).", 12, FarmSpeed, 1, 100, function(value: number)
	FarmSpeed = value
end)

createNumberInput(MovementPage, "FLIGHT SPEED (FAST)", "Flight speed toward each snowflake (1 - 100).", 13, FastSpeed, 1, 100, function(value: number)
	FastSpeed = value
end)

local FarmMethodCard = createCard(MovementPage, "FARM METHOD", "Switch between direct and smooth flight movement.", 14)
local FarmMethodButton = Instance.new("TextButton")
FarmMethodButton.Name = "FarmMethodButton"
FarmMethodButton.Size = UDim2.fromOffset(82, 28)
FarmMethodButton.Position = UDim2.new(1, -96, 0.5, -14)
FarmMethodButton.BackgroundColor3 = C.RedDark
FarmMethodButton.Text = FarmMethod
FarmMethodButton.TextColor3 = C.White
FarmMethodButton.Font = Enum.Font.GothamBold
FarmMethodButton.TextSize = 10
FarmMethodButton.AutoButtonColor = false
FarmMethodButton.Parent = FarmMethodCard
Instance.new("UICorner", FarmMethodButton).CornerRadius = UDim.new(0, 6)
FarmMethodButton.Activated:Connect(function()
	FarmMethod = FarmMethod == "Fast" and "Smooth" or "Fast"
	FarmMethodButton.Text = FarmMethod
end)

createNumberInput(MovementPage, "COIN DOWN", "Target / limit coins per bag (1 - 100).", 15, CoinDownLimit, 1, 100, function(value: number)
	CoinDownLimit = value
	refreshAutoFarmStatusText()
end)

createToggle(MovementPage, "AUTO RESPAWN ON FULL BAG", "Resets character when reaching COIN DOWN.", 16, false, function(value: boolean)
	ResetOnFullBag = value
end)

createToggle(MovementPage, "BLACK SCREEN", "Toggles local black screen overlay.", 17, false, function(value: boolean)
	BlackScreenEnabled = value
	BlackScreenOverlay.Visible = value
end)

section(MovementPage, "COIN SIZE OPTIONS", 18)

createToggle(MovementPage, "ALL COINS 20x20x20", "Changes every Coin_Server to 20x20x20, independently of Auto Farm.", 19, false, function(value: boolean)
    setAllCoins20Size(value)
end)

Player.CharacterAdded:Connect(function(newCharacter)
	if AutoFarmEnabled then
        setAutoFarmCoinSize(true)
		task.wait(0.35)
		if AutoFarmEnabled and Player.Character == newCharacter then
			local hum = newCharacter:FindFirstChildOfClass("Humanoid")
			local root = newCharacter:FindFirstChild("HumanoidRootPart") :: BasePart?
			setAutoFarmNoclip(true)
			setSupineHumanoidState(hum, false)
			setAutoFarmInvisible(false)
			setAutoFarmFlight(root, true)
			if root then
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
			end
			refreshAutoFarmStatusText("Flying to snowflakes")
		end
	end
end)

end
--// NAVEGACIÓN LATERAL Y CONTROLES DE VENTANA
local navButtons: { [string]: { Button: TextButton, Icon: TextLabel, Text: TextLabel } } = {}

local function createNav(name: string, icon: string, order: number): TextButton
	local button = Instance.new("TextButton")
	button.Name = "Nav_" .. name
	button.Size = UDim2.new(1, -27, 0, 42)
	button.Position = UDim2.fromOffset(13, 48 + (order - 1) * 49)
	button.BackgroundColor3 = C.Sidebar
	button.Text = ""
	button.AutoButtonColor = false
	button.Parent = Sidebar
	Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

	local iconLabel = Instance.new("TextLabel")
	iconLabel.Size = UDim2.fromOffset(28, 42)
	iconLabel.Position = UDim2.fromOffset(7, 0)
	iconLabel.BackgroundTransparency = 1
	iconLabel.Text = icon
	iconLabel.TextColor3 = C.Gray
	iconLabel.Font = Enum.Font.GothamBold
	iconLabel.TextSize = 13
	iconLabel.Parent = button

	local textLabel = Instance.new("TextLabel")
	textLabel.Position = UDim2.fromOffset(35, 0)
	textLabel.Size = UDim2.new(1, -40, 1, 0)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = name
	textLabel.TextColor3 = C.Gray
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextSize = 10
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.Parent = button

	navButtons[name] = { Button = button, Icon = iconLabel, Text = textLabel }
	return button
end

local function showPage(name: string)
	for pageName, page in pairs(Pages) do
		page.Visible = (pageName == name)
	end
	for navName, elements in pairs(navButtons) do
		local selected = (navName == name)
		elements.Button.BackgroundColor3 = selected and C.RedDark or C.Sidebar
		elements.Text.TextColor3 = selected and C.White or C.Gray
		elements.Icon.TextColor3 = selected and C.White or C.Gray
	end
end

createNav("MOVEMENT", "⌁", 1).Activated:Connect(function() showPage("MOVEMENT") end)
createNav("PLAYER", "◎", 2).Activated:Connect(function() showPage("PLAYER") end)
createNav("SETTINGS", "⚙", 3).Activated:Connect(function() showPage("SETTINGS") end)
createNav("VISUALS", "◆", 4).Activated:Connect(function() showPage("VISUALS") end)
createNav("AIMBOT", "◎", 5).Activated:Connect(function() showPage("AIMBOT") end)
createNav("CROSSHAIR", "+", 6).Activated:Connect(function() showPage("CROSSHAIR") end)
createNav("KEYBINDS", "⌨", 7).Activated:Connect(function() showPage("KEYBINDS") end)

local Footer = Instance.new("TextLabel")
Footer.Position = UDim2.new(0, 15, 1, -30)
Footer.Size = UDim2.new(1, -25, 0, 18)
Footer.BackgroundTransparency = 1
Footer.Text = "●  DEXTER ONLINE"
Footer.TextColor3 = C.Green
Footer.TextSize = 9
Footer.Font = Enum.Font.Gotham
Footer.TextXAlignment = Enum.TextXAlignment.Left
Footer.Parent = Sidebar

local dragging = false
local dragStart = Vector3.zero
local startPosition = Main.Position
local dragInput: InputObject? = nil

Header.InputBegan:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPosition = Main.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

Header.InputChanged:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UIS.InputChanged:Connect(function(input: InputObject)
	if dragging and input == dragInput then
		local delta = input.Position - dragStart
		Main.Position = UDim2.new(
			startPosition.X.Scale,
			startPosition.X.Offset + delta.X,
			startPosition.Y.Scale,
			startPosition.Y.Offset + delta.Y
		)
	end
end)

MinButton.Activated:Connect(function()
	minimized = not minimized
	Sidebar.Visible = not minimized
	Content.Visible = not minimized
	Main:TweenSize(
		minimized and UDim2.fromOffset(710, 65) or UDim2.fromOffset(710, 450),
		Enum.EasingDirection.Out,
		Enum.EasingStyle.Quart,
		0.2,
		true
	)
end)

CloseButton.Activated:Connect(function()
	bindingCapture = nil
	AimEnabled = false
	HitboxPreviewEnabled = false
	restoreAllHitboxes()
	stopAutoFarm("Closed")
	BlackScreenOverlay.Visible = false
	grabGunEnabled = false
	for plr in pairs(highlights) do
		removeHighlight(plr)
	end
	Screen:Destroy()
end)

--// CUSTOM CROSSHAIR
local crosshair = {
	Enabled = true,
	Color = Color3.fromRGB(255, 45, 65),
	Size = 18,
	Gap = 6,
	Thickness = 2,
	OffsetX = 0,
	OffsetY = 0,
	Style = "Cross",
	Pieces = {} :: { GuiObject },
	EditorOpen = false,
	Dragging = false,
	DragStart = Vector3.zero,
	StartPosition = UDim2.new(),
}

local function applyCrosshairShiftLockState()
	local shiftLockActive = UIS.MouseBehavior == Enum.MouseBehavior.LockCenter
	crosshair.Layer.Visible = crosshair.Enabled and not shiftLockActive
end

UIS:GetPropertyChangedSignal("MouseBehavior"):Connect(applyCrosshairShiftLockState)

crosshair.Card = createCard(CrosshairPage, "CUSTOM CROSSHAIR", "Show a customizable reticle at the center of your screen.", 4)

crosshair.Toggle = Instance.new("TextButton")
crosshair.Toggle.Name = "Toggle_Custom_Crosshair"
crosshair.Toggle.Size = UDim2.fromOffset(48, 30)
crosshair.Toggle.Position = UDim2.new(1, -115, 0.5, -15)
crosshair.Toggle.BackgroundColor3 = C.Red
crosshair.Toggle.Text = "ON"
crosshair.Toggle.TextColor3 = C.White
crosshair.Toggle.TextSize = 11
crosshair.Toggle.Font = Enum.Font.GothamBold
crosshair.Toggle.Parent = crosshair.Card
Instance.new("UICorner", crosshair.Toggle).CornerRadius = UDim.new(0, 7)

crosshair.EditorButton = Instance.new("TextButton")
crosshair.EditorButton.Name = "Open_Crosshair_Editor"
crosshair.EditorButton.Size = UDim2.fromOffset(48, 30)
crosshair.EditorButton.Position = UDim2.new(1, -58, 0.5, -15)
crosshair.EditorButton.BackgroundColor3 = C.RedDark
crosshair.EditorButton.Text = "EDIT"
crosshair.EditorButton.TextColor3 = C.White
crosshair.EditorButton.TextSize = 10
crosshair.EditorButton.Font = Enum.Font.GothamBold
crosshair.EditorButton.Parent = crosshair.Card
Instance.new("UICorner", crosshair.EditorButton).CornerRadius = UDim.new(0, 7)

crosshair.Layer = Instance.new("Frame")
crosshair.Layer.Name = "DexterCustomCrosshair"
crosshair.Layer.Size = UDim2.fromOffset(1, 1)
crosshair.Layer.AnchorPoint = Vector2.new(0.5, 0.5)
crosshair.Layer.Position = UDim2.fromScale(0.5, 0.5)
crosshair.Layer.BackgroundTransparency = 1
crosshair.Layer.ZIndex = 80
crosshair.Layer.Parent = Screen

local function clearDexterCrosshair()
	for _, piece in ipairs(crosshair.Pieces) do
		if piece.Parent then
			piece:Destroy()
		end
	end
	table.clear(crosshair.Pieces)
end

local function addDexterCrosshairPiece(size: UDim2, position: UDim2, radius: boolean?)
	local piece = Instance.new("Frame")
	piece.BorderSizePixel = 0
	piece.BackgroundColor3 = crosshair.Color
	piece.Size = size
	piece.Position = position
	piece.ZIndex = 81
	piece.Parent = crosshair.Layer
	if radius then
		Instance.new("UICorner", piece).CornerRadius = UDim.new(1, 0)
	end
	table.insert(crosshair.Pieces, piece)
end

local function drawDexterCrosshair()
	clearDexterCrosshair()
	crosshair.Layer.Visible = crosshair.Enabled and UIS.MouseBehavior ~= Enum.MouseBehavior.LockCenter
	if not crosshair.Enabled then
		return
	end
	local x, y = crosshair.OffsetX, crosshair.OffsetY
	local size, gap, thickness = crosshair.Size, crosshair.Gap, crosshair.Thickness
	if crosshair.Style == "Dot" then
		addDexterCrosshairPiece(UDim2.fromOffset(thickness * 2, thickness * 2), UDim2.fromOffset(x - thickness, y - thickness), true)
	elseif crosshair.Style == "Circle" then
		local circle = Instance.new("Frame")
		circle.BackgroundTransparency = 1
		circle.Size = UDim2.fromOffset(size, size)
		circle.Position = UDim2.fromOffset(x - size / 2, y - size / 2)
		circle.ZIndex = 81
		circle.Parent = crosshair.Layer
		Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)
		local outline = Instance.new("UIStroke")
		outline.Color = crosshair.Color
		outline.Thickness = thickness
		outline.Parent = circle
		table.insert(crosshair.Pieces, circle)
	else
		addDexterCrosshairPiece(UDim2.fromOffset(thickness, size), UDim2.fromOffset(x - thickness / 2, y - gap - size), true)
		addDexterCrosshairPiece(UDim2.fromOffset(thickness, size), UDim2.fromOffset(x - thickness / 2, y + gap), true)
		addDexterCrosshairPiece(UDim2.fromOffset(size, thickness), UDim2.fromOffset(x - gap - size, y - thickness / 2), true)
		addDexterCrosshairPiece(UDim2.fromOffset(size, thickness), UDim2.fromOffset(x + gap, y - thickness / 2), true)
	end
end

crosshair.Editor = Instance.new("Frame")
crosshair.Editor.Name = "DexterCrosshairEditor"
crosshair.Editor.Size = UDim2.fromOffset(250, 345)
crosshair.Editor.Position = UDim2.new(0.5, 365, 0.5, -172)
crosshair.Editor.BackgroundColor3 = C.Sidebar
crosshair.Editor.BorderSizePixel = 0
crosshair.Editor.Visible = false
crosshair.Editor.ZIndex = 90
crosshair.Editor.Parent = Screen
Instance.new("UICorner", crosshair.Editor).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", crosshair.Editor).Color = C.Red

crosshair.Header = Instance.new("Frame")
crosshair.Header.Size = UDim2.new(1, 0, 0, 40)
crosshair.Header.BackgroundColor3 = C.Panel
crosshair.Header.BorderSizePixel = 0
crosshair.Header.ZIndex = 91
crosshair.Header.Parent = crosshair.Editor
Instance.new("UICorner", crosshair.Header).CornerRadius = UDim.new(0, 9)

crosshair.EditorTitle = Instance.new("TextLabel")
crosshair.EditorTitle.Size = UDim2.new(1, -45, 1, 0)
crosshair.EditorTitle.Position = UDim2.fromOffset(12, 0)
crosshair.EditorTitle.BackgroundTransparency = 1
crosshair.EditorTitle.Text = "CROSSHAIR STUDIO"
crosshair.EditorTitle.TextColor3 = C.White
crosshair.EditorTitle.TextSize = 11
crosshair.EditorTitle.Font = Enum.Font.GothamBold
crosshair.EditorTitle.TextXAlignment = Enum.TextXAlignment.Left
crosshair.EditorTitle.ZIndex = 92
crosshair.EditorTitle.Parent = crosshair.Header

crosshair.EditorClose = Instance.new("TextButton")
crosshair.EditorClose.Size = UDim2.fromOffset(26, 26)
crosshair.EditorClose.Position = UDim2.new(1, -32, 0, 7)
crosshair.EditorClose.BackgroundColor3 = C.Red
crosshair.EditorClose.Text = "×"
crosshair.EditorClose.TextColor3 = C.White
crosshair.EditorClose.Font = Enum.Font.GothamBold
crosshair.EditorClose.TextSize = 15
crosshair.EditorClose.ZIndex = 92
crosshair.EditorClose.Parent = crosshair.Header
Instance.new("UICorner", crosshair.EditorClose).CornerRadius = UDim.new(0, 6)

crosshair.Scroll = Instance.new("ScrollingFrame")
crosshair.Scroll.Position = UDim2.fromOffset(8, 47)
crosshair.Scroll.Size = UDim2.new(1, -16, 1, -55)
crosshair.Scroll.BackgroundTransparency = 1
crosshair.Scroll.BorderSizePixel = 0
crosshair.Scroll.ScrollBarThickness = 3
crosshair.Scroll.ScrollBarImageColor3 = C.Red
crosshair.Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
crosshair.Scroll.CanvasSize = UDim2.new()
crosshair.Scroll.ZIndex = 91
crosshair.Scroll.Parent = crosshair.Editor

crosshair.Layout = Instance.new("UIListLayout")
crosshair.Layout.Padding = UDim.new(0, 6)
crosshair.Layout.Parent = crosshair.Scroll

local function addCrosshairEditorLabel(text: string)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -4, 0, 17)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = C.Gray
	label.TextSize = 9
	label.Font = Enum.Font.GothamBold
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.ZIndex = 92
	label.Parent = crosshair.Scroll
end

local function addCrosshairEditorInput(titleText: string, initial: number, minimum: number, maximum: number, field: string)
	addCrosshairEditorLabel(titleText)
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -4, 0, 28)
	box.BackgroundColor3 = C.Card
	box.TextColor3 = C.White
	box.Text = tostring(initial)
	box.Font = Enum.Font.GothamBold
	box.TextSize = 11
	box.ClearTextOnFocus = false
	box.ZIndex = 92
	box.Parent = crosshair.Scroll
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
	box.FocusLost:Connect(function()
		local number = tonumber(box.Text)
		if not number then
			box.Text = tostring(crosshair[field])
			return
		end
		crosshair[field] = math.clamp(number, minimum, maximum)
		box.Text = tostring(crosshair[field])
		drawDexterCrosshair()
	end)
end

local function addCrosshairEditorButton(text: string, callback: () -> ()): TextButton
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, -4, 0, 29)
	button.BackgroundColor3 = C.RedDark
	button.Text = text
	button.TextColor3 = C.White
	button.TextSize = 10
	button.Font = Enum.Font.GothamBold
	button.ZIndex = 92
	button.Parent = crosshair.Scroll
	Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)
	button.Activated:Connect(callback)
	return button
end

crosshair.StyleButton = addCrosshairEditorButton("STYLE: CROSS", function()
	if crosshair.Style == "Cross" then
		crosshair.Style = "Dot"
	elseif crosshair.Style == "Dot" then
		crosshair.Style = "Circle"
	else
		crosshair.Style = "Cross"
	end
	crosshair.StyleButton.Text = "STYLE: " .. string.upper(crosshair.Style)
	drawDexterCrosshair()
end)

crosshair.Palette = {
	{ Name = "RED", Color = Color3.fromRGB(255, 45, 65) },
	{ Name = "WHITE", Color = Color3.fromRGB(255, 255, 255) },
	{ Name = "CYAN", Color = Color3.fromRGB(0, 220, 255) },
	{ Name = "GREEN", Color = Color3.fromRGB(70, 255, 130) },
	{ Name = "YELLOW", Color = Color3.fromRGB(255, 220, 50) },
	{ Name = "PURPLE", Color = Color3.fromRGB(190, 90, 255) },
	{ Name = "PINK", Color = Color3.fromRGB(255, 100, 190) },
}
crosshair.PaletteIndex = 1
crosshair.ColorButton = addCrosshairEditorButton("COLOR: RED", function()
	crosshair.PaletteIndex = (crosshair.PaletteIndex % #crosshair.Palette) + 1
	crosshair.Color = crosshair.Palette[crosshair.PaletteIndex].Color
	crosshair.ColorButton.Text = "COLOR: " .. crosshair.Palette[crosshair.PaletteIndex].Name
	drawDexterCrosshair()
end)

addCrosshairEditorInput("SIZE (2-60)", crosshair.Size, 2, 60, "Size")
addCrosshairEditorInput("GAP (0-30)", crosshair.Gap, 0, 30, "Gap")
addCrosshairEditorInput("THICKNESS (1-8)", crosshair.Thickness, 1, 8, "Thickness")
addCrosshairEditorInput("POSITION X (-300 TO 300)", crosshair.OffsetX, -300, 300, "OffsetX")
addCrosshairEditorInput("POSITION Y (-300 TO 300)", crosshair.OffsetY, -300, 300, "OffsetY")
addCrosshairEditorButton("RESET", function()
	crosshair.Size, crosshair.Gap, crosshair.Thickness = 18, 6, 2
	crosshair.OffsetX, crosshair.OffsetY, crosshair.Style = 0, 0, "Cross"
	crosshair.StyleButton.Text = "STYLE: CROSS"
	drawDexterCrosshair()
end)

crosshair.Toggle.Activated:Connect(function()
	crosshair.Enabled = not crosshair.Enabled
	crosshair.Toggle.Text = crosshair.Enabled and "ON" or "OFF"
	crosshair.Toggle.BackgroundColor3 = crosshair.Enabled and C.Red or C.RedDark
	drawDexterCrosshair()
	applyCrosshairShiftLockState()
end)

crosshair.EditorButton.Activated:Connect(function()
	crosshair.EditorOpen = not crosshair.EditorOpen
	crosshair.Editor.Visible = crosshair.EditorOpen
end)

crosshair.EditorClose.Activated:Connect(function()
	crosshair.EditorOpen = false
	crosshair.Editor.Visible = false
end)

crosshair.Header.InputBegan:Connect(function(input: InputObject)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		crosshair.Dragging = true
		crosshair.DragStart = input.Position
		crosshair.StartPosition = crosshair.Editor.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				crosshair.Dragging = false
			end
		end)
	end
end)

UIS.InputChanged:Connect(function(input: InputObject)
	if crosshair.Dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - crosshair.DragStart
		crosshair.Editor.Position = UDim2.new(
			crosshair.StartPosition.X.Scale,
			crosshair.StartPosition.X.Offset + delta.X,
			crosshair.StartPosition.Y.Scale,
			crosshair.StartPosition.Y.Offset + delta.Y
		)
	end
end)

drawDexterCrosshair()
applyCrosshairShiftLockState()

--// KEYBINDS GLOBALES
local keybinds: { [TextButton]: Enum.KeyCode } = {}
local keybindByCode: { [Enum.KeyCode]: TextButton } = {}
local keybindRows: { [TextButton]: { Status: TextLabel, SetButton: TextButton, ActionName: string } } = {}
local boundActionNames: { [Enum.KeyCode]: string } = {}

local function unbindShortcut(keyCode: Enum.KeyCode)
	local actionName = boundActionNames[keyCode]
	if actionName then
		CAS:UnbindAction(actionName)
		boundActionNames[keyCode] = nil
	end
end

local function bindShortcut(keyCode: Enum.KeyCode, targetButton: TextButton)
	unbindShortcut(keyCode)
	local actionName = "DexterMenu_Key_" .. keyCode.Name
	boundActionNames[keyCode] = actionName
	CAS:BindActionAtPriority(actionName, function(_, inputState: Enum.UserInputState)
		if inputState ~= Enum.UserInputState.Begin or bindingCapture or UIS:GetFocusedTextBox() then
			return Enum.ContextActionResult.Pass
		end
		if not targetButton or not targetButton.Parent or not targetButton:IsDescendantOf(Screen) then
			unbindShortcut(keyCode)
			keybindByCode[keyCode] = nil
			if targetButton then
				keybinds[targetButton] = nil
			end
			return Enum.ContextActionResult.Pass
		end
		local directAction = toggleKeyActions[targetButton]
		if directAction then
			pcall(directAction)
		else
			pcall(function()
				targetButton:Activate()
			end)
		end
		return Enum.ContextActionResult.Pass
	end, false, 3000, keyCode)
end

section(KeybindsPage, "BUTTON SHORTCUTS", 4)

local function readableButtonName(button: TextButton): string
	local name = button.Name or "Button"
	name = string.gsub(name, "^Toggle_", "")
	name = string.gsub(name, "^Nav_", "OPEN ")
	name = string.gsub(name, "^HeaderButton_", "WINDOW ")
	name = string.gsub(name, "_", " ")
	if name == "" or name == "TextButton" then
		name = button.Text ~= "" and button.Text or "GUI ACTION"
	end
	return string.upper(name)
end

local bindableButtons: { TextButton } = {}
for _, object in ipairs(Screen:GetDescendants()) do
	if object:IsA("TextButton") then
		table.insert(bindableButtons, object)
	end
end

for index, targetButton in ipairs(bindableButtons) do
	local actionName = readableButtonName(targetButton)
	local row = createCard(KeybindsPage, actionName, "Shortcut: none", 4 + index)
	row.Name = "KeybindRow_" .. tostring(index)

	local shortcutLabel = row:FindFirstChildWhichIsA("TextLabel")
	if shortcutLabel then
		shortcutLabel.Text = actionName
	end

	local status = Instance.new("TextLabel")
	status.Name = "KeybindStatus"
	status.Position = UDim2.fromOffset(13, 38)
	status.Size = UDim2.new(1, -170, 0, 17)
	status.BackgroundTransparency = 1
	status.Text = "Shortcut: NONE"
	status.TextColor3 = C.Gray
	status.TextSize = 10
	status.Font = Enum.Font.Gotham
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Parent = row

	local setButton = Instance.new("TextButton")
	setButton.Name = "SetKeybind"
	setButton.Size = UDim2.fromOffset(48, 27)
	setButton.Position = UDim2.new(1, -108, 0.5, -13)
	setButton.BackgroundColor3 = C.RedDark
	setButton.Text = "SET"
	setButton.TextColor3 = C.White
	setButton.TextSize = 10
	setButton.Font = Enum.Font.GothamBold
	setButton.AutoButtonColor = false
	setButton.Parent = row
	Instance.new("UICorner", setButton).CornerRadius = UDim.new(0, 6)

	local clearButton = Instance.new("TextButton")
	clearButton.Name = "ClearKeybind"
	clearButton.Size = UDim2.fromOffset(42, 27)
	clearButton.Position = UDim2.new(1, -54, 0.5, -13)
	clearButton.BackgroundColor3 = C.Panel
	clearButton.Text = "CLR"
	clearButton.TextColor3 = C.White
	clearButton.TextSize = 10
	clearButton.Font = Enum.Font.GothamBold
	clearButton.AutoButtonColor = false
	clearButton.Parent = row
	Instance.new("UICorner", clearButton).CornerRadius = UDim.new(0, 6)

	keybindRows[targetButton] = { Status = status, SetButton = setButton, ActionName = actionName }

	setButton.Activated:Connect(function()
		bindingCapture = { Target = targetButton, Status = status, SetButton = setButton }
		setButton.Text = "PRESS"
		status.Text = "Press a key... (ESC cancels)"
		status.TextColor3 = C.Red
	end)

	clearButton.Activated:Connect(function()
		local oldCode = keybinds[targetButton]
		if oldCode then
			keybindByCode[oldCode] = nil
			unbindShortcut(oldCode)
		end
		keybinds[targetButton] = nil
		status.Text = "Shortcut: NONE"
		status.TextColor3 = C.Gray
		setButton.Text = "SET"
		if bindingCapture and bindingCapture.Target == targetButton then
			bindingCapture = nil
		end
	end)
end

UIS.InputBegan:Connect(function(input: InputObject)
	if input.UserInputType ~= Enum.UserInputType.Keyboard or not bindingCapture then
		return
	end

	local capture = bindingCapture
	bindingCapture = nil

	if input.KeyCode == Enum.KeyCode.RightShift then
		skipRightShiftToggle = true
		capture.SetButton.Text = "SET"
		capture.Status.Text = "RightShift is reserved for the menu"
		capture.Status.TextColor3 = C.Red
		return
	end

	if input.KeyCode == Enum.KeyCode.Escape then
		capture.SetButton.Text = "SET"
		capture.Status.Text = "Shortcut: unchanged"
		capture.Status.TextColor3 = C.Gray
		return
	end

	if input.KeyCode == Enum.KeyCode.Unknown then
		capture.SetButton.Text = "SET"
		capture.Status.Text = "That key cannot be assigned"
		capture.Status.TextColor3 = C.Red
		return
	end

	local previousCode = keybinds[capture.Target]
	if previousCode then
		keybindByCode[previousCode] = nil
		unbindShortcut(previousCode)
	end

	local previousButton = keybindByCode[input.KeyCode]
	if previousButton and previousButton ~= capture.Target then
		keybinds[previousButton] = nil
		unbindShortcut(input.KeyCode)
		local previousRow = keybindRows[previousButton]
		if previousRow then
			previousRow.SetButton.Text = "SET"
			previousRow.Status.Text = "Shortcut: NONE"
			previousRow.Status.TextColor3 = C.Gray
		end
	end

	keybinds[capture.Target] = input.KeyCode
	keybindByCode[input.KeyCode] = capture.Target
	bindShortcut(input.KeyCode, capture.Target)
	capture.SetButton.Text = input.KeyCode.Name
	capture.Status.Text = "Shortcut: " .. input.KeyCode.Name
	capture.Status.TextColor3 = C.Green
end)

CAS:BindActionAtPriority("DexterMenu_RightShift", function(_, inputState: Enum.UserInputState)
	if inputState == Enum.UserInputState.Begin then
		if skipRightShiftToggle then
			skipRightShiftToggle = false
		elseif not bindingCapture then
			guiOpen = not guiOpen
			Main.Visible = guiOpen
		end
	end
	return Enum.ContextActionResult.Pass
end, false, 3100, Enum.KeyCode.RightShift)

showPage("VISUALS")

--// LOOPS DE ACTUALIZACIÓN Y LIMPIEZA
RunService.Heartbeat:Connect(function()
	if not Screen.Parent then
		return
	end

	if not cachedHumanoid or not cachedHumanoid.Parent then
		local humanoid = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			cachedHumanoid = humanoid
		end
	end
	applyMovementValues(cachedHumanoid)

	if HitboxPreviewEnabled then
		updateHitboxPreview()
	else
		restoreAllHitboxes()
	end
end)

RunService.RenderStepped:Connect(function()
	if not Screen.Parent then
		return
	end
	local camera = workspace.CurrentCamera
	if camera then
		crosshair.Layer.Position = UDim2.fromOffset(camera.ViewportSize.X * 0.5, camera.ViewportSize.Y * 0.5)
	end
	updateAimCircle()
	updateAimCamera()
end)

task.spawn(function()
	while Screen.Parent do
		if enabled.Murderer or enabled.Sheriff or enabled.Innocent or enabled.Hero then
			updateESP()
			task.wait(2)
		else
			task.wait(1)
		end
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	removeHighlight(plr)
	restoreHitboxPart(plr)
end)

--// PANTALLA DE CARGA (7s)
local loadingStarted = os.clock()
local loadingDuration = 7

TweenService:Create(
	LoadingBar,
	TweenInfo.new(loadingDuration, Enum.EasingStyle.Linear),
	{ Size = UDim2.new(1, 0, 1, 0) }
):Play()

local loadingMessages = {
	"Preparing Dexter Menu...",
	"Loading visual modules...",
	"Setting up player panel...",
	"Configuring interface...",
	"Almost ready...",
}

for i, message in ipairs(loadingMessages) do
	LoadingStatus.Text = message
	task.wait(loadingDuration / #loadingMessages)
	LoadingPercent.Text = tostring(math.min(100, math.floor((i / #loadingMessages) * 100))) .. "%"
end

local remaining = loadingDuration - (os.clock() - loadingStarted)
if remaining > 0 then
	task.wait(remaining)
end

LoadingPercent.Text = "100%"
LoadingStatus.Text = "DEXTER MENU READY"
TweenService:Create(LoadingPanel, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
task.wait(0.25)
Loading:Destroy()
Main.Visible = true
