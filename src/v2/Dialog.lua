-- Adapted upstream dialog factory; see src/vendor/windui-v2/LICENSE.
return function(Window, Library)
local Creator = Library.Creator
local ModalModule = Library._CloudRequire('components/ui/Modal')
local ButtonModule = Library._CloudRequire('components/ui/Button')
local DarkeningFrame = Window.DarkeningFrame
local IsOpening = false
local TopbarHeight = math.round(16 * Creator.GlobalScale) * 2
	function Window:Dialog(Properties)
		local Dialog: Types.DialogType = {
			Index = Creator:GenerateGUID(),

			Title = Properties.Title or "Dialog",
			Icon = Properties.Icon,
			Content = Properties.Content,
			Actions = Properties.Actions or {},
			ActionsDirection = Properties.ActionsDirection or "Horizontal",

			IconColor = Properties.IconColor or "StretchButtonIcon",

			Width = Properties.Width or math.round(150 * Creator.GlobalScale),
			Padding = math.round(9 * Creator.GlobalScale),

			Opened = false,

			Close = nil,
			Open = nil,
		}

		local Frame = ModalModule:New({
			Size = Vector2.new(Dialog.Width, 0),
			Parent = DarkeningFrame,
			Window = Window,
			DefaultScale = 1.28,
		})
		Frame.HolderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		Frame.HolderFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		Frame.HolderFrame.AutomaticSize = "Y"
		Frame.ModalFrame.AutomaticSize = "Y"

		Creator:New("UIListLayout", {
			Parent = Frame.ModalFrame,
			FillDirection = "Vertical",
			Padding = UDim.new(0, -Dialog.Padding / 1.5),
		})

		local Icon = Dialog.Icon
				and Creator.IconsModule:GetImage({
					Icon = Dialog.Icon,
					IconSize = math.round(12 * Creator.GlobalScale),
					IconTheme = Dialog.IconColor,
				})
			or nil

		local Title = Creator:New("TextLabel", {
			Size = UDim2.new(1, Icon and (-math.round(12 * Creator.GlobalScale) - (Dialog.Padding / 2)) or 0, 0, 0),
			Text = Dialog.Title,
			AutomaticSize = "Y",
			TextSize = 16,
			FontFace = Creator:SetFont("SemiBold"),
			ThemeTag = {
				TextColor3 = "DialogTitle",
			},
			BackgroundTransparency = 1,
			TextXAlignment = "Left",
			Name = "Title",
			TextWrapped = true,
		})

		local Content = Dialog.Content
				and Creator:New("TextLabel", {
					Size = UDim2.new(1, 0, 0, 0),
					Text = Dialog.Content,
					AutomaticSize = "Y",
					TextSize = 14,
					FontFace = Creator:SetFont("Regular"),
					ThemeTag = {
						TextColor3 = "DialogContent",
					},
					BackgroundTransparency = 1,
					TextXAlignment = "Left",
					Name = "Content",
					TextWrapped = true,
				})
			or nil

		local _Body = Creator:New("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			AutomaticSize = "Y",
			Parent = Frame.ModalFrame,
			Name = "Body",
		}, {
			Creator:New("UIPadding", {
				PaddingTop = UDim.new(0, Dialog.Padding),
				PaddingLeft = UDim.new(0, Dialog.Padding),
				PaddingRight = UDim.new(0, Dialog.Padding),
				PaddingBottom = UDim.new(0, Dialog.Padding),
			}),
			Creator:New("UIListLayout", {
				FillDirection = "Vertical",
				Padding = UDim.new(0, 7),
			}),
			Creator:New("Frame", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = "Y",
				BackgroundTransparency = 1,
			}, {
				Icon,
				Title,
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					Padding = UDim.new(0, Dialog.Padding / 2),
					VerticalAlignment = "Center",
				}),
			}),
			Content,
		})

		local ButtonsStack = Creator:New("Frame", {
			Size = UDim2.new(1, 0, 0, TopbarHeight),
			AutomaticSize = "Y",
			BackgroundTransparency = 1,
			Parent = Frame.ModalFrame,
			Name = "Buttons",
		}, {
			Creator:New("UIListLayout", {
				FillDirection = Dialog.ActionsDirection,
				HorizontalFlex = "Fill",
				Padding = UDim.new(0, Dialog.Padding / 2),
			}),
			Creator:New("UIPadding", {
				PaddingTop = UDim.new(0, math.round(6 * Creator.GlobalScale)),
				PaddingLeft = UDim.new(0, math.round(6 * Creator.GlobalScale)),
				PaddingRight = UDim.new(0, math.round(6 * Creator.GlobalScale)),
				PaddingBottom = UDim.new(0, math.round(6 * Creator.GlobalScale)),
			}),
		})

		local function UpdateButtons()
			for _, Child in next, ButtonsStack:GetChildren() do
				if not table.find({ "UIListLayout", "UIPadding" }, Child.ClassName) then
					Child:Destroy()
				end
			end

			for _, Action in next, Dialog.Actions do
				Action.Parent = ButtonsStack
				Action.Window = Window
				Action.AccentColor = Action.AccentColor or "Button"
				Action.FullWidth = true
				Action.Radius = Window.Radius - math.round(3 * Creator.GlobalScale)

				local OnClickCopy = Action.OnClick

				if OnClickCopy then
					Action.OnClick = function()
						OnClickCopy(Dialog)
					end
				end

				local ActionFrame = ButtonModule:New(Action)
				ActionFrame.ButtonFrame.Size =
					UDim2.new(1, 0, 0, TopbarHeight - (math.round(6 * Creator.GlobalScale) * 2))
				ActionFrame.HolderFrame.Size =
					UDim2.new(1, 0, 0, TopbarHeight - (math.round(6 * Creator.GlobalScale) * 2))
				ActionFrame.ButtonFrame.Highlight.TextLabel.TextSize = math.round(10 * Creator.GlobalScale)
			end
		end

		UpdateButtons()

		-- open
		function Dialog:Open()
			task.spawn(function()
				repeat
					task.wait()
				until not IsOpening

				--task.wait()

				Dialog.Opened = true
				Window.ActiveDialogs[Dialog.Index] = Dialog

				Window:ShowSomething()
				Frame:Open()
			end)

			return self
		end

		function Dialog:Close()
			Dialog.Opened = false
			Window.ActiveDialogs[self.Index] = nil

			if next(Window.ActiveDialogs) == nil then
				Window:HideSomething()
			end
			Frame:Close()

			return self
		end

		return Dialog
	end

return Window.Dialog
end
