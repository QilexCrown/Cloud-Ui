--[[
Adapted from Footagesus/WindUI-v2 src/components/ui/Tab.luau
MIT License

Copyright (c) 2026 .ftgs

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

]]
-- Tab presentation and state colors adapted from Footagesus/WindUI-v2 (MIT).
-- See THIRD_PARTY_NOTICES.md for copyright and license.
local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local Players = game:GetService("Players")

local UserInputService = cloneref(game:GetService("UserInputService"))
local Mouse = Players.LocalPlayer:GetMouse()

local Creator = require("../../modules/Creator")
local New = Creator.New

local CreateToolTip = require("../ui/Tooltip").New
local CreateScrollSlider = require("../ui/ScrollSlider").New

local Window, WindUI, UIScale

local TabModule = {
	--Window = nil,
	--WindUI = nil,
	Tabs = {},
	Containers = {},
	SelectedTab = nil,
	TabCount = 0,
	ToolTipParent = nil,
	TabHighlight = nil,

	OnChangeFunc = function(v) end,
}

function TabModule.Init(WindowTable, WindUITable, ToolTipParent, TabHighlight)
	Window = WindowTable
	WindUI = WindUITable
	TabModule.ToolTipParent = ToolTipParent
	TabModule.TabHighlight = TabHighlight
	return TabModule
end

function TabModule.New(Config, UIScale)
	local Tab = {
		__type = "Tab",
		Title = Config.Title or "Tab",
		Desc = Config.Desc,
		Icon = Config.Icon,
		IconColor = Config.IconColor,
		TitleColor = Config.TitleColor,
		AccentColor = Config.AccentColor,
		SelectedIconColor = Config.SelectedIconColor,
		SelectedTitleColor = Config.SelectedTitleColor,
		SelectedAccentColor = Config.SelectedAccentColor,
		IconSize = Config.IconSize or 16,
		IconThemed = Config.IconThemed,
		Locked = Config.Locked,
		ShowTabTitle = Config.ShowTabTitle,
		TabTitleAlign = Config.TabTitleAlign or "Left",
		CustomEmptyPage = (Config.CustomEmptyPage and next(Config.CustomEmptyPage) ~= nil) and Config.CustomEmptyPage
			or { Icon = "lucide:frown", IconSize = 48, Title = "This tab is Empty", Desc = nil },
		Border = Config.Border,
		Selected = false,
		Index = nil,
		Parent = Config.Parent,
		UIElements = {},
		Elements = {},
		ContainerFrame = nil,
		UICorner = Window.UICorner - (Window.UIPadding / 2),

		Gap = Window.NewElements and 1 or 6,

		TabPaddingX = 4 + (Window.UIPadding / 2),
		TabPaddingY = 3 + (Window.UIPadding / 2),
		TitlePaddingY = 0,
	}

	-- if Tab.TabTitleAlign == "Left" then
	-- 	Tab.TabTitleAlign = "Top"
	-- elseif Tab.TabTitleAlign == "Right" then
	-- 	Tab.TabTitleAlign = "Bottom"
	-- elseif Tab.TabTitleAlign == "Center" then
	-- 	Tab.TabTitleAlign = "Center"
	-- end


	TabModule.TabCount = TabModule.TabCount + 1

	local TabIndex = TabModule.TabCount
	Tab.Index = TabIndex

	-- V2 plain-icon tab presentation, retaining Cloud UI content containers.
	Tab.UIElements.Main = Creator.NewRoundFrame(Tab.UICorner, "Squircle", {
		Name = "Tab", Size = UDim2.new(1, -7, 0, 36),
		Parent = Config.Parent, ImageTransparency = 1,
	}, {
		Creator.NewRoundFrame(Tab.UICorner, "Squircle", {
			Name = "Outline", Size = UDim2.fromScale(1, 1), ImageTransparency = 1,
			ThemeTag = {ImageColor3 = "TabBorder"},
		}),
		Creator.NewRoundFrame(Tab.UICorner, "Squircle", {
			Name = "Frame", Size = UDim2.fromScale(1, 1), ImageTransparency = 1,
			ThemeTag = {ImageColor3 = "TabBackgroundHover"},
		}, {
			New("UIListLayout", {FillDirection = "Horizontal", SortOrder = "LayoutOrder",
				Padding = UDim.new(0, 10), VerticalAlignment = "Center"}),
			New("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}),
			New("TextLabel", {
				Name = "TextLabel", Text = Tab.Title, TextSize = 15,
				FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
				BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0),
				TextXAlignment = "Left", TextTruncate = "AtEnd", LayoutOrder = 2,
			}),
		}),
	}, true)
	local TextOffset = 0
	local Icon2
	if Tab.Icon then
		local Icon = Creator.Image(Tab.Icon, Tab.Icon .. ":" .. Tab.Title,
			0, Window.Folder, Tab.__type, false, Tab.IconThemed)
		Icon.Size = UDim2.fromOffset(Tab.IconSize, Tab.IconSize)
		Icon.LayoutOrder = 1
		Icon.Parent = Tab.UIElements.Main.Frame
		Tab.UIElements.Icon = Icon
		TextOffset = -Tab.IconSize - 10
		Tab.UIElements.Main.Frame.TextLabel.Size = UDim2.new(1, TextOffset, 1, 0)
		Icon2 = Creator.Image(Tab.Icon, Tab.Icon .. ":" .. Tab.Title,
			0, Window.Folder, Tab.__type, true, Tab.IconThemed)
		Icon2.Size = UDim2.fromOffset(Tab.IconSize, Tab.IconSize)
	end

	-- V2 named colors and selected/hidden state split, adapted to v1 themes.
	local Palette = {
		Yellow = Color3.fromHex("#FFCC00"), Black = Color3.fromHex("#000000"),
		White = Color3.fromHex("#FFFFFF"), Red = Color3.fromHex("#FF383C"),
		Orange = Color3.fromHex("#FF8D28"), Green = Color3.fromHex("#34C759"),
		Blue = Color3.fromHex("#0088FF"), Purple = Color3.fromHex("#CB30E0"),
		Pink = Color3.fromHex("#FF2D55"), Cyan = Color3.fromHex("#00C0E8"),
	}
	local function color(value, fallback)
		if typeof(value) == "Color3" then return value end
		if type(value) == "string" then
			if value:sub(1, 1) == "#" then return Color3.fromHex(value) end
			return Creator.GetThemeProperty(value, Creator.Theme) or Palette[value]
				or Creator.GetThemeProperty(fallback, Creator.Theme)
		end
		return Creator.GetThemeProperty(fallback, Creator.Theme)
	end
	local function transparency(key, fallback)
		return Creator.GetThemeProperty(key, Creator.Theme) or fallback
	end
	local iconLayers = {}
	if Tab.UIElements.Icon then
		for _, object in Tab.UIElements.Icon:GetDescendants() do
			if object:IsA("ImageLabel") or object:IsA("ImageButton") then
				iconLayers[object] = object.ImageTransparency
			end
		end
	end
	function Tab:ApplyStyle(selected, immediate)
		self.Selected = selected
		local duration = selected and 0.07 or 0.11
		local function apply(object, properties)
			if immediate then
				for property, value in pairs(properties) do object[property] = value end
			else Creator.Tween(object, duration, properties):Play() end
		end
		local accent
		if selected then accent = self.SelectedAccentColor else accent = self.AccentColor end
		apply(self.UIElements.Main, {
			ImageColor3 = color(accent, selected and "TabBackgroundActive" or "TabBackground"),
			ImageTransparency = accent ~= nil and 0 or (selected
				and transparency("TabBackgroundActiveTransparency", 0.93) or 1),
		})
		local titleColor, iconColor
		if selected then
			titleColor, iconColor = self.SelectedTitleColor, self.SelectedIconColor
		else titleColor, iconColor = self.TitleColor, self.IconColor end
		apply(self.UIElements.Main.Frame.TextLabel, {
			TextColor3 = color(titleColor, selected and "Text" or "TabTitle"),
			TextTransparency = self.Locked and 0.7 or ((selected or titleColor ~= nil) and 0 or
				transparency(selected and "TabTextTransparencyActive" or "TabTextTransparency", selected and 0 or 0.3)),
		})
		local fade = self.Locked and 0.7 or ((selected or iconColor ~= nil) and 0 or
			transparency(selected and "TabIconTransparencyActive" or "TabIconTransparency", selected and 0.1 or 0.4))
		for object, base in pairs(iconLayers) do
			apply(object, {ImageColor3 = color(iconColor, selected and "Text" or "TabIcon"), ImageTransparency = base + (1 - base) * fade})
		end
	end
	Tab:ApplyStyle(false, true)
	Creator:OnThemeChange(function()
		if Tab.UIElements.Main.Parent then Tab:ApplyStyle(Tab.Selected, true) end
	end)

	Tab.UIElements.ContainerFrame = New("ScrollingFrame", {
		Size = UDim2.new(1, 0, 1, Tab.ShowTabTitle and -((Window.UIPadding * 2.4) + 12) or 0),
		BackgroundTransparency = 1,
		ScrollBarThickness = 0,
		ElasticBehavior = "Never",
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		AutomaticCanvasSize = "Y",
		--Visible = false,
		ScrollingDirection = "Y",
	}, {
		New("UIPadding", {
			PaddingTop = UDim.new(0, not Window.HidePanelBackground and 20 or 10),
			PaddingLeft = UDim.new(0, not Window.HidePanelBackground and 20 or 10),
			PaddingRight = UDim.new(0, not Window.HidePanelBackground and 20 or 10),
			PaddingBottom = UDim.new(0, not Window.HidePanelBackground and 20 or 10),
		}),
		New("UIListLayout", {
			SortOrder = "LayoutOrder",
			Padding = UDim.new(0, Tab.Gap),
			HorizontalAlignment = "Center",
		}),
	})

	-- Tab.UIElements.ContainerFrame.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	--     Tab.UIElements.ContainerFrame.CanvasSize = UDim2.new(0,0,0,Tab.UIElements.ContainerFrame.UIListLayout.AbsoluteContentSize.Y+Window.UIPadding*2)
	-- end)

	Tab.UIElements.ContainerFrameCanvas = New("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = Window.UIElements.MainBar,
		ZIndex = 5,
	}, {
		Tab.UIElements.ContainerFrame,
		New("Frame", {
			Size = UDim2.new(1, -14, 1, -14),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Name = "ScrollSliderHolder",
		}),
		New("Frame", {
			Size = UDim2.new(1, 0, 0, ((Window.UIPadding * 2.4) + 12)),
			BackgroundTransparency = 1,
			Visible = Tab.ShowTabTitle or false,
			Name = "TabTitle",
		}, {
			Icon2,
			New("TextLabel", {
				Text = Tab.Title,
				ThemeTag = {
					TextColor3 = "Text",
				},
				TextSize = 20,
				TextTransparency = 0.1,
				Size = UDim2.new(0, 0, 1, 0),
				FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
				--TextTruncate = "AtEnd",
				RichText = true,
				LayoutOrder = 2,
				TextXAlignment = "Left",
				BackgroundTransparency = 1,
				AutomaticSize = "X",
			}),
			New("UIPadding", {
				PaddingTop = UDim.new(0, 20),
				PaddingLeft = UDim.new(0, 20),
				PaddingRight = UDim.new(0, 20),
				PaddingBottom = UDim.new(0, 20),
			}),
			New("UIListLayout", {
				SortOrder = "LayoutOrder",
				Padding = UDim.new(0, 10),
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
				HorizontalAlignment = Tab.TabTitleAlign,
			}),
		}),
		New("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundTransparency = 0.9,
			ThemeTag = {
				BackgroundColor3 = "Text",
			},
			Position = UDim2.new(0, 0, 0, ((Window.UIPadding * 2.4) + 12)),
			Visible = Tab.ShowTabTitle or false,
		}),
	})

	TabModule.Containers[TabIndex] = Tab.UIElements.ContainerFrameCanvas
	TabModule.Tabs[TabIndex] = Tab

	Tab.ContainerFrame = Tab.UIElements.ContainerFrameCanvas

	Creator.AddSignal(Tab.UIElements.Main.MouseButton1Click, function()
		if not Tab.Locked then
			TabModule:SelectTab(TabIndex)
		end
	end)

	if Window.ScrollBarEnabled then
		CreateScrollSlider(
			Tab.UIElements.ContainerFrame,
			Tab.UIElements.ContainerFrameCanvas.ScrollSliderHolder,
			Window,
			4,
			WindUI
		)
	end

	local ToolTip
	local hoverTimer
	local MouseConn
	local IsHovering = false

	-- ToolTip
	if Tab.Desc then
		Creator.AddSignal(Tab.UIElements.Main.InputBegan, function()
			IsHovering = true
			hoverTimer = task.spawn(function()
				task.wait(0.35)
				if IsHovering and not ToolTip then
					ToolTip = CreateToolTip(Tab.Desc, TabModule.ToolTipParent, true)
					ToolTip.Container.AnchorPoint = Vector2.new(0.5, 0.5)

					local function updatePosition()
						if ToolTip then
							ToolTip.Container.Position = UDim2.new(0, Mouse.X, 0, Mouse.Y - 4)
						end
					end

					updatePosition()
					MouseConn = Mouse.Move:Connect(updatePosition)
					ToolTip:Open()
				end
			end)
		end)
	end

	Creator.AddSignal(Tab.UIElements.Main.MouseEnter, function()
		if not Tab.Locked then
			Creator.SetThemeTag(Tab.UIElements.Main.Frame, {
				ImageTransparency = "TabBackgroundHoverTransparency",
				ImageColor3 = "TabBackgroundHover",
			}, 0.1)
		end
	end)
	Creator.AddSignal(Tab.UIElements.Main.InputEnded, function()
		if Tab.Desc then
			IsHovering = false
			if hoverTimer then
				task.cancel(hoverTimer)
				hoverTimer = nil
			end
			if MouseConn then
				MouseConn:Disconnect()
				MouseConn = nil
			end
			if ToolTip then
				ToolTip:Close()
				ToolTip = nil
			end
		end

		if not Tab.Locked then
			Creator.SetThemeTag(Tab.UIElements.Main.Frame, {
				ImageTransparency = "TabBorderTransparency",
			}, 0.1)
		end
	end)

	function Tab:ScrollToTheElement(elemindex)
		Tab.UIElements.ContainerFrame.ScrollingEnabled = false

		Creator.Tween(Tab.UIElements.ContainerFrame, 0.45, {
			CanvasPosition = Vector2.new(
				0,
				Tab.Elements[elemindex].ElementFrame.AbsolutePosition.Y
					- Tab.UIElements.ContainerFrame.AbsolutePosition.Y
					- Tab.UIElements.ContainerFrame.UIPadding.PaddingTop.Offset
			),
		}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()

		task.spawn(function()
			task.wait(0.48)

			if Tab.Elements[elemindex].Highlight then
				Tab.Elements[elemindex]:Highlight()
			end
			Tab.UIElements.ContainerFrame.ScrollingEnabled = true
		end)

		return Tab
	end

	-- yo

	local ElementsModule = require("../../elements/Init")

	ElementsModule.Load(
		Tab,
		Tab.UIElements.ContainerFrame,
		ElementsModule.Elements,
		Window,
		WindUI,
		nil,
		ElementsModule,
		UIScale,
		Tab
	)

	function Tab:LockAll()
		--print("LockAll called, number of elements: " .. #self.Elements)
		for _, element in next, Window.AllElements do
			if element.Tab and element.Tab.Index and element.Tab.Index == Tab.Index and element.Lock then
				element:Lock()
			end
		end
	end
	function Tab:UnlockAll()
		for _, element in next, Window.AllElements do
			if element.Tab and element.Tab.Index and element.Tab.Index == Tab.Index and element.Unlock then
				element:Unlock()
			end
		end
	end
	function Tab:GetLocked()
		local LockedElements = {}

		for _, element in next, Window.AllElements do
			if element.Tab and element.Tab.Index and element.Tab.Index == Tab.Index and element.Locked == true then
				table.insert(LockedElements, element)
			end
		end

		return LockedElements
	end
	function Tab:GetUnlocked()
		local UnlockedElements = {}

		for _, element in next, Window.AllElements do
			if element.Tab and element.Tab.Index and element.Tab.Index == Tab.Index and element.Locked == false then
				table.insert(UnlockedElements, element)
			end
		end

		return UnlockedElements
	end

	function Tab:Select()
		return TabModule:SelectTab(Tab.Index)
	end

	task.spawn(function()
		local EmptyPageIcon
		if Tab.CustomEmptyPage.Icon then
			EmptyPageIcon =
				Creator.Image(Tab.CustomEmptyPage.Icon, Tab.CustomEmptyPage.Icon, 0, "Temp", "EmptyPage", true)
			EmptyPageIcon.Size =
				UDim2.fromOffset(Tab.CustomEmptyPage.IconSize or 48, Tab.CustomEmptyPage.IconSize or 48)
		end

		local Empty = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, -Window.UIElements.Main.Main.Topbar.AbsoluteSize.Y),
			Parent = Tab.UIElements.ContainerFrame,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 8),
				SortOrder = "LayoutOrder",
				VerticalAlignment = "Center",
				HorizontalAlignment = "Center",
				FillDirection = "Vertical",
			}),
			-- New("ImageLabel", {
			-- 	Size = UDim2.new(0, 48, 0, 48),
			-- 	Image = Creator.Icon("frown")[1],
			-- 	ImageRectOffset = Creator.Icon("frown")[2].ImageRectPosition,
			-- 	ImageRectSize = Creator.Icon("frown")[2].ImageRectSize,
			-- 	ThemeTag = {
			-- 		ImageColor3 = "Icon",
			-- 	},
			-- 	BackgroundTransparency = 1,
			-- 	ImageTransparency = 0.6,
			-- }),
			EmptyPageIcon,
			Tab.CustomEmptyPage.Title and New("TextLabel", { -- Title
				AutomaticSize = "XY",
				Text = Tab.CustomEmptyPage.Title,
				ThemeTag = {
					TextColor3 = "Text",
				},
				TextSize = 18,
				TextTransparency = 0.5,
				BackgroundTransparency = 1,
				FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			}) or nil,
			Tab.CustomEmptyPage.Desc and New("TextLabel", { -- Desc
				AutomaticSize = "XY",
				Text = Tab.CustomEmptyPage.Desc,
				ThemeTag = {
					TextColor3 = "Text",
				},
				TextSize = 15,
				TextTransparency = 0.65,
				BackgroundTransparency = 1,
				FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
			}) or nil,
		})

		-- Empty.TextLabel:GetPropertyChangedSignal("TextBounds"):Connect(function()
		--     Empty.TextLabel.Size = UDim2.new(0,Empty.TextLabel.TextBounds.X,0,Empty.TextLabel.TextBounds.Y)
		-- end)

		local CreationConn
		CreationConn = Creator.AddSignal(Tab.UIElements.ContainerFrame.ChildAdded, function()
			Empty.Visible = false
			CreationConn:Disconnect()
		end)
	end)

	return Tab
end

function TabModule:OnChange(func)
	TabModule.OnChangeFunc = func
end

function TabModule:SelectTab(TabIndex)
	if TabModule.Tabs[TabIndex] and not TabModule.Tabs[TabIndex].Locked then
		TabModule.SelectedTab = TabIndex

		for index, tab in next, TabModule.Tabs do
			tab:ApplyStyle(index == TabIndex)
		end

		task.spawn(function()
			for _, ContainerObject in next, TabModule.Containers do
				ContainerObject.AnchorPoint = Vector2.new(0, 0.05)
				ContainerObject.Visible = false
			end
			TabModule.Containers[TabIndex].Visible = true
			local TweenService = game:GetService("TweenService")

			local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
			local tween = TweenService:Create(TabModule.Containers[TabIndex], tweenInfo, {
				AnchorPoint = Vector2.new(0, 0),
			})
			tween:Play()
		end)

		TabModule.OnChangeFunc(TabIndex)
	end
end

return TabModule
