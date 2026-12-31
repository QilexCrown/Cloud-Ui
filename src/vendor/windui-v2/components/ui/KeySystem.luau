local Creator = require(script.Parent.Parent.Parent.modules.creator)
local Types = require(script.Parent.Parent.Parent.types)

local StretchButtonModule = require(script.Parent.StretchButton)
local ButtonModule = require(script.Parent.Button)
local InputModule = require(script.Parent.Input)
local ModalModule = require(script.Parent.Modal)
local ImageModule = require(script.Parent.Image)
--local ThreeDModule = require(script.Parent.Parent.Parent.modules.threed)

type KeySystemModuleType = {
	New: (
		self: KeySystemModuleType,
		Properties: Types.KeySystemPropertiesType,
		Library: Types.LibraryType
	) -> Types.KeySystemType,
}
local KeySystemModule: KeySystemModuleType = {
	New = nil,
}

function KeySystemModule:New(Properties, Library)
	local KeySystem: Types.KeySystemType = {
		Icon = Properties.Icon,
		Title = Properties.Title or "Key System",
		Author = Properties.Author,
		Body = Properties.Body,
		GetKey = Properties.GetKey,
		OnKey = Properties.OnKey,

		IsFlat = Properties.IsFlat or false,

		Thumbnail = Properties.Thumbnail or nil,
		Size = Properties.Size
			or Vector2.new(math.round(360 * Creator.GlobalScale), math.round(230 * Creator.GlobalScale)),
		ButtonAccentColor = Properties.ButtonAccentColor or "Red",
		ButtonTitleColor = Properties.ButtonTitleColor or "White",
		IconColor = Properties.IconColor or "Red",

		IconSize = Properties.IconSize or 22,

		Radius = Properties.Radius or math.round(19 * Creator.GlobalScale),
		Padding = 4 * Creator.GlobalScale,

		Closed = false,
	}

	local TopbarHeight = math.round(19 * Creator.GlobalScale) * 2
	local ButtonsPadding = math.round(7.8 * Creator.GlobalScale) + 1

	local IsThumbnail = KeySystem.Thumbnail and KeySystem.Thumbnail.Enabled or false
	local ThumbnailWidth = IsThumbnail and KeySystem.Thumbnail and KeySystem.Thumbnail.Width
		or KeySystem.Size.X / 2 - KeySystem.Padding - 16
	local IsThumbnailRight = KeySystem.Thumbnail and KeySystem.Thumbnail.Side and KeySystem.Thumbnail.Side == "Right"

	local ThreeDPart = nil
	--ThreeDPart = ThreeDModule:New(Library)

	--[[local KeySystemFolder = Creator:New("Folder", {
		Name = "KeySystem",
		--Parent = ThreeDPart.SurfaceGui,
		Parent = Library.ScreenGui,
	})]]
	local KeySystemFolder = Library.ScreenGui.KeySystem

	local Icon = KeySystem.Icon
			and Creator.IconsModule:GetImage({
				Icon = KeySystem.Icon,
				IconSize = KeySystem.IconSize,
				IconTheme = KeySystem.IconColor,
			})
		or nil

	local Title = Creator:New("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		BackgroundTransparency = 1,
		Text = Properties.Title,
		TextSize = 17,
		--TextSize = KeySystem.Author ~= nil and 15 or 17,
		FontFace = Creator:SetFont("Medium"),
		TextXAlignment = "Left",
		ThemeTag = {
			TextColor3 = "KeySystemTitle",
		},
	})

	local Author = KeySystem.Author
			and Creator:New("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = "Y",
				BackgroundTransparency = 1,
				Text = Properties.Author,
				TextSize = 13,
				FontFace = Creator:SetFont("Regular"),
				TextXAlignment = "Left",
				ThemeTag = {
					TextColor3 = "KeySystemAuthor",
				},
			})
		or nil

	local Body = KeySystem.Body
			and Creator:New("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = "Y",
				BackgroundTransparency = 1,
				Text = Properties.Body,
				TextSize = 16,
				FontFace = Creator:SetFont("Regular"),
				TextXAlignment = "Left",
				ThemeTag = {
					TextColor3 = "KeySystemAuthor",
				},
				TextWrapped = true,
			})
		or nil

	local Topbar = Creator:New("Frame", {
		Name = "Topbar",
		Size = UDim2.new(1, 0, 0, TopbarHeight),
		BackgroundTransparency = 1,
		ZIndex = 99999,
	}, {
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			ClipsDescendants = true,
			BackgroundTransparency = 1,
			Name = "Mask",
		}, {
			Creator:DynamicShape(
				KeySystem.Radius,
				KeySystem.Thumbnail
						and KeySystem.Thumbnail.Enabled
						and (IsThumbnailRight and "Squircle-TL-BL" or "Squircle-TR-BR")
					or "Squircle",
				{
					Size = UDim2.new(1, 0, 4, 0),
					Name = "Cut",
					ThemeTag = {
						ImageColor3 = "Background",
					},
				},
				{
					Creator:New("UIGradient", {
						ThemeTag = {
							Color = "HeaderHalfHalfHalfGradient",
						},
						Rotation = -90,
					}),
				}
			),
		}),
		Creator:New("Frame", {
			Name = "Content",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			Creator:New("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				Name = "Left",
				BackgroundTransparency = 1,
			}, {
				Icon,
				Creator:New("Frame", {
					Size = UDim2.new(1, 0, 1, 0),
					Name = "Title",
					BackgroundTransparency = 1,
				}, {
					Title,
					Author,
					Creator:New("UIListLayout", {
						FillDirection = "Vertical",
						HorizontalAlignment = "Left",
						VerticalAlignment = "Center",
						Padding = UDim.new(0, 0),
					}),
				}),
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					HorizontalAlignment = "Left",
					VerticalAlignment = "Center",
					Padding = UDim.new(0, KeySystem.Padding * 2),
				}),
				Creator:New("UIPadding", {
					PaddingLeft = UDim.new(0, math.round(9 * Creator.GlobalScale)),
					PaddingRight = UDim.new(0, math.round(9 * Creator.GlobalScale)),
				}),
			}),
			Creator:New("Frame", {
				Size = UDim2.new(0, 0, 1, 0),
				Name = "Right",
				BackgroundTransparency = 1,
				AutomaticSize = "X",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				ZIndex = 999999,
			}, {
				--SidebarToggleButton.HolderFrame,
				Creator:New("UIPadding", {
					PaddingLeft = UDim.new(0, math.round(7.6 * Creator.GlobalScale)),
					PaddingRight = UDim.new(0, math.round(7.6 * Creator.GlobalScale)),
				}),
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					HorizontalAlignment = "Right",
					VerticalAlignment = "Center",
				}),
			}),
		}),
	})

	local Footer = Creator:New("Frame", {
		Name = "Footer",
		Size = UDim2.new(1, 0, 0, TopbarHeight * 2 - (ButtonsPadding * 1)),
		BackgroundTransparency = 1,
		ZIndex = 99999,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
	}, {
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			ClipsDescendants = true,
			BackgroundTransparency = 1,
			Name = "Mask",
		}, {
			Creator:DynamicShape(
				KeySystem.Radius,
				KeySystem.Thumbnail
						and KeySystem.Thumbnail.Enabled
						and (IsThumbnailRight and "Squircle-TL-BL" or "Squircle-TR-BR")
					or "Squircle",
				{
					Size = UDim2.new(1, 0, 4, 0),
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 0, 1, 0),
					Name = "Cut",
					ThemeTag = {
						ImageColor3 = "Background",
					},
				},
				{
					Creator:New("UIGradient", {
						ThemeTag = {
							Color = "HeaderHalfHalfHalfGradient",
						},
						Rotation = 90,
					}),
				}
			),
		}),
		Creator:New("Frame", {
			Size = UDim2.new(1, 0, 0, TopbarHeight),
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.new(0, 0, 0, 0),
			Name = "InputHolder",
			BackgroundTransparency = 1,
		}, {
			Creator:New("UIPadding", {
				PaddingTop = UDim.new(0, ButtonsPadding),
				PaddingLeft = UDim.new(0, ButtonsPadding),
				PaddingRight = UDim.new(0, ButtonsPadding),
				PaddingBottom = UDim.new(0, ButtonsPadding),
			}),
		}),
		Creator:New("Frame", {
			Name = "Content",
			Size = UDim2.new(1, 0, 0, TopbarHeight),
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
		}, {
			Creator:New("Frame", {
				Size = UDim2.new(0, 0, 1, 0),
				Name = "Left",
				BackgroundTransparency = 1,
				AutomaticSize = "X",
				ZIndex = 999999,
			}, {
				Creator:New("UIPadding", {
					PaddingTop = UDim.new(0, ButtonsPadding),
					PaddingLeft = UDim.new(0, ButtonsPadding),
					PaddingRight = UDim.new(0, ButtonsPadding),
					PaddingBottom = UDim.new(0, ButtonsPadding),
				}),
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					HorizontalAlignment = "Right",
					VerticalAlignment = "Center",
				}),
			}),
			Creator:New("Frame", {
				Size = UDim2.new(0, 0, 1, 0),
				Name = "Right",
				BackgroundTransparency = 1,
				AutomaticSize = "X",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				ZIndex = 999999,
			}, {
				--SidebarToggleButton.HolderFrame,
				Creator:New("UIPadding", {
					PaddingTop = UDim.new(0, ButtonsPadding),
					PaddingLeft = UDim.new(0, ButtonsPadding),
					PaddingRight = UDim.new(0, ButtonsPadding),
					PaddingBottom = UDim.new(0, ButtonsPadding),
				}),
				Creator:New("UIListLayout", {
					FillDirection = "Horizontal",
					HorizontalAlignment = "Right",
					VerticalAlignment = "Center",
					Padding = UDim.new(0, math.round(3.6 * Creator.GlobalScale) + 5),
				}),
			}),
		}),
	})

	--InputFrame.InputFrame.AutomaticSize = "None"
	--InputFrame.InputFrame.Size = UDim2.new(1, 0, 1, 0)

	local Frame = ModalModule:New({
		Size = Vector2.new(KeySystem.Size.X, KeySystem.Size.Y),
		Window = KeySystem,
		Parent = KeySystemFolder,
	})
	Frame.HolderFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	Frame.HolderFrame.Position = UDim2.new(0.5, 0, 0.5, 0)

	local function CheckKey(Key)
		if KeySystem.Closed then return false end
		if KeySystem.OnKey and KeySystem.OnKey(Key) then
            if KeySystem.DetailsFrame then
                KeySystem.DetailsFrame.Verification.Text = "Verified"
                KeySystem.DetailsFrame.Status.Text = "Verified"
                KeySystem.DetailsFrame.StatusDot.BackgroundColor3 = Color3.fromRGB(56, 208, 111)
            end
			KeySystem.Closed = true
			Frame:Close(true)
			return true
		end

        if KeySystem.DetailsFrame then
            KeySystem.DetailsFrame.Verification.Text = "Invalid key"
            KeySystem.DetailsFrame.Status.Text = "Invalid key"
            KeySystem.DetailsFrame.StatusDot.BackgroundColor3 = Color3.fromRGB(255, 82, 82)
        end
		return false
	end

	local InputFrame = InputModule:New({
		Placeholder = "Enter a key...",
		Icon = "solar:key-minimalistic-bold",

		FullWidth = true,

		StrokeColor = KeySystem.ButtonAccentColor,

		IsBlur = true,

		AutoTitleSize = false,
		OnChange = function(Value, EnterPressed)
			if EnterPressed then
				CheckKey(Value)
			end
		end,

		Window = KeySystem,
		Library = Library,
		Parent = Footer.InputHolder,
	})


    -- Keep the native input; the clear action occupies its trailing padding.
    local textBox=InputFrame.InputFrame.Highlight.TextBox
    textBox.AutomaticSize=Enum.AutomaticSize.None
    textBox.Size=UDim2.fromScale(1,1)
    local clear=StretchButtonModule:New({Icon="solar:close-circle-bold",IconSize=12,Size=20,
        Parent=InputFrame.HolderFrame,Window=KeySystem,IsBlur=true,IconColor="White",
        OnClick=function()
            InputFrame:Set("")
            textBox:CaptureFocus()
        end})
    clear.HolderFrame.Name="ClearKey"
    clear.HolderFrame.AnchorPoint=Vector2.new(1,0.5)
    clear.HolderFrame.Position=UDim2.new(1,-5,0.5,0)
    clear.HolderFrame.ZIndex=1000000
    local inputPadding=InputFrame.InputFrame.Highlight.UIPadding
    local nativeRightPadding=inputPadding.PaddingRight
    local function updateClear()
        local hasText=textBox.Text~=""
        clear.HolderFrame.Visible=hasText
        inputPadding.PaddingRight=hasText and UDim.new(0,nativeRightPadding.Offset+26) or nativeRightPadding
    end
    Creator:AddSignal(textBox:GetPropertyChangedSignal("Text"),updateClear)
    updateClear()
    KeySystem.ClearButton=clear
    KeySystem.Input=InputFrame

	--left and right
	do
		if IsThumbnail then
			--[[Creator:New("Frame", {
				Size = UDim2.new(
					0,
					IsThumbnail and KeySystem.Thumbnail and ThumbnailWidth + (KeySystem.Padding * 2)
						or KeySystem.Size.X + (KeySystem.Padding * 2),
					1,
					0
				),
				BackgroundTransparency = 1,
				Name = "Left",
				Parent = Frame.ModalFrame,
			}, {
				Creator:New("ImageLabel", {
					Size = UDim2.new(1, -KeySystem.Padding * 2, 1, -KeySystem.Padding * 2),
					BackgroundTransparency = 1,
					Image = IsThumbnail and KeySystem.Thumbnail and KeySystem.Thumbnail.Image or nil,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					ScaleType = "Crop",
					Name = "Image",
				}, {
					Creator:New("UICorner", {
						CornerRadius = UDim.new(0, KeySystem.Radius - KeySystem.Padding),
					}),
					Creator:New("Frame", {
						Size = UDim2.new(1, 0, 1, 0),
						BackgroundTransparency = 1,
					}, {
						Creator:New("UICorner", {
							CornerRadius = UDim.new(0, KeySystem.Radius - KeySystem.Padding),
						}),
						Creator:New("UIStroke", {
							Thickness = 1,
							BorderStrokePosition = "Inner",
							ThemeTag = {
								Color = "Hover",
							},
						}),
					}),
					Creator:DynamicShape(KeySystem.Radius - KeySystem.Padding, "SquircleSubtract", {
						Name = "Mask",
						Size = UDim2.new(1, 0, 1, 0),
						ThemeTag = {
							ImageColor3 = "Background",
						},
					}),
				}),
			})]]

			local LeftFrame = Creator:New("Frame", {
				Size = UDim2.new(
					0,
					IsThumbnail and KeySystem.Thumbnail and ThumbnailWidth + (KeySystem.Padding * 2)
						or KeySystem.Size.X + (KeySystem.Padding * 2),
					1,
					0
				),
				BackgroundTransparency = 1,
				Name = "Left",
				AnchorPoint = IsThumbnailRight and Vector2.new(1, 0) or Vector2.new(0, 0),
				Position = IsThumbnailRight and UDim2.new(1, 0, 0, 0) or UDim2.new(0, 0, 0, 0),
				Parent = Frame.ModalFrame,
			})

			local ImageFrame = ImageModule:New({
				Parent = LeftFrame,
				Image = KeySystem.Thumbnail and KeySystem.Thumbnail.Image or "",
				ScaleType = "Crop",
				Radius = KeySystem.Radius - KeySystem.Padding,
				IsStroke = true,
				Window = KeySystem,
			})
			ImageFrame.ImageFrame.Size = UDim2.new(1, -KeySystem.Padding * 2, 1, -KeySystem.Padding * 2)
			ImageFrame.ImageFrame.AnchorPoint = Vector2.new(0.5, 0.5)
			ImageFrame.ImageFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		end

		Creator:New("Frame", {
			Size = UDim2.new(1, IsThumbnail and -ThumbnailWidth - KeySystem.Padding or 0, 1, 0),
			BackgroundTransparency = 1,
			AnchorPoint = IsThumbnailRight and Vector2.new(0, 0) or Vector2.new(1, 0),
			Position = IsThumbnailRight and UDim2.new(0, 0, 0, 0) or UDim2.new(1, 0, 0, 0),
			Name = "Right",
			Parent = Frame.ModalFrame,
		}, {
			Topbar,
			Creator:New("ScrollingFrame", {
				Size = UDim2.new(1, 0, 1, -TopbarHeight / 2),
				Position = UDim2.new(0, 0, 0, TopbarHeight / 4),
				ScrollingDirection = "Y",
				ScrollBarThickness = 0,
				ScrollBarImageTransparency = 1,
				BackgroundTransparency = 1,
				CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = "Y",
			}, {
				Creator:New("UIListLayout", {
					FillDirection = "Vertical",
					VerticalAlignment = "Top",
					HorizontalAlignment = "Left",
					Padding = UDim.new(0, KeySystem.Padding),
				}),
				Creator:New("UIPadding", {
					PaddingTop = UDim.new(0, TopbarHeight - (TopbarHeight / 4)),
					PaddingLeft = UDim.new(0, math.round(9 * Creator.GlobalScale)),
					PaddingRight = UDim.new(0, math.round(9 * Creator.GlobalScale)),
					PaddingBottom = UDim.new(0, (TopbarHeight * 2) - (TopbarHeight / 4) - ButtonsPadding),
				}),
				Body,
			}),
			Footer,
		})
	end

	--[[
	local Frame = Creator:DynamicShape(KeySystem.Radius, "Squircle", {
		Size = UDim2.new(0, KeySystem.Size.X, 0, KeySystem.Size.Y),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ThemeTag = {
			ImageColor3 = "Background",
		},
		Name = "KeySystem",
		Active = true,
		Parent = KeySystemFolder,
		ZIndex = 9999,
	}, {

	})
	]]

	-- close btn
	StretchButtonModule:New({
		Icon = "solar:close-circle-bold",
		IconSize = math.round(13 * Creator.GlobalScale),
		Size = math.round(24 * Creator.GlobalScale),
		Parent = Topbar.Content.Right,
		Window = KeySystem,
		IsBlur = true,
		OnClick = function()
			if KeySystem.Closed then
				return
			end

			KeySystem.Closed = true

			--[[local Deg = 90

			for I = 1, Deg do
				ThreeDPart:SetOffset(CFrame.Angles(math.rad(I), 0, 0))
				task.wait(1 / 120)
			end]]

			--[[if ThreeDPart then
				Creator.TweenModule
					:Tween(
						ThreeDPart.Part.Offset,
						0.5,
						{ Value = CFrame.Angles(math.rad(90), 0, 0) },
						Enum.EasingStyle.Quart,
						Enum.EasingDirection.In
					)
					:Play()
			end]]

			Frame:Close(true)
		end,
	})

	-- contineue
	local ContinueButton = ButtonModule:New({
		Title = "Continue",
		Parent = Footer.Content.Right,
		PaddingX = math.round(6 * Creator.GlobalScale),
		AccentColor = KeySystem.ButtonAccentColor,
		TitleColor = KeySystem.ButtonTitleColor,
		Window = KeySystem,

		IsBlur = true,

		OnClick = function()
			CheckKey(InputFrame.InputFrame.Highlight.TextBox.Text)
		end,
	})

    KeySystem.ContinueButton = ContinueButton
    function KeySystem:GetKeyAction()
        if self.Closed then return end
        if type(self.GetKey) == "function" then return self.GetKey() end
        if type(self.GetKey) == "string" and setclipboard then setclipboard(self.GetKey) end
    end
    -- getkey btn
	if KeySystem.GetKey then
		KeySystem.GetKeyButton = ButtonModule:New({
			Title = "Get Key",
			Parent = Footer.Content.Left,
			PaddingX = math.round(6 * Creator.GlobalScale),
			AccentColor = "Button",
			Window = KeySystem,

			IsBlur = true,

			OnClick = function()
				KeySystem:GetKeyAction()
			end,
		})
	end

	Creator.DragModule:New(
		Frame.HolderFrame,
		{ Topbar, Frame.ModalFrame:FindFirstChild("Left") },
		function(Frame: Instance) end,
		function(Frame: Instance) end,
		function(Frame: Instance) end
	)

    if Properties.ShowDetails then
        local content = Frame.ModalFrame.Right
        Topbar.Size = UDim2.new(1, 0, 0, 60)
        Topbar.Content.Left.Size = UDim2.new(1, -60, 1, 0)
        Topbar.Content.Left.UIPadding.PaddingLeft = UDim.new(0, 20)
        local description = content:FindFirstChildOfClass("ScrollingFrame")
        description.Position = UDim2.fromOffset(20, 76)
        description.Size = UDim2.new(0.58, -32, 1, -155)
        description.UIPadding.PaddingTop = UDim.new(0, 0)
        description.UIPadding.PaddingLeft = UDim.new(0, 0)
        description.UIPadding.PaddingBottom = UDim.new(0, 0)
        Footer.Size = UDim2.new(1, 0, 0, TopbarHeight + 12)
        Footer.InputHolder.Position = UDim2.fromOffset(20, 0)
        Footer.InputHolder.Size = UDim2.new(0.58, -32, 0, TopbarHeight)
        Footer.InputHolder.UIPadding.PaddingLeft = UDim.new(0, 0)
        Footer.InputHolder.UIPadding.PaddingRight = UDim.new(0, 0)
        Footer.Content.Position = UDim2.new(0, 0, 1, -12)
        Footer.Content.Right.UIPadding.PaddingRight = UDim.new(0, 20)
        Footer.Content.Right.UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
        ContinueButton.HolderFrame.LayoutOrder = 2
        if KeySystem.GetKeyButton then
            KeySystem.GetKeyButton.HolderFrame.Parent = Footer.Content.Right
            KeySystem.GetKeyButton.HolderFrame.LayoutOrder = 1
        end
        Creator:New("Frame", {Parent=content,Name="DetailsDivider",Position=UDim2.new(0.58,0,0,56),
            Size=UDim2.new(0,1,1,-135),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=0.93,BorderSizePixel=0})
        local details=Creator:New("Frame", {Parent=content,Name="GameDetails",BackgroundTransparency=1,
            Position=UDim2.new(0.58,14,0,66),Size=UDim2.new(0.42,-34,1,-135)})
        local function text(parent,name,value,y,height,color)
            return Creator:New("TextLabel", {Parent=parent,Name=name,Text=value,TextSize=13,
                FontFace=Creator:SetFont("Regular"),BackgroundTransparency=1,TextXAlignment="Left",
                TextTruncate="AtEnd",Position=UDim2.fromOffset(0,y),Size=UDim2.new(1,0,0,height),
                ThemeTag={TextColor3=color or "Foreground"}})
        end
        text(details,"Heading","Detected game",0,24)
        local card=Creator:New("Frame",{Parent=details,Name="GameCard",Position=UDim2.fromOffset(0,26),
            Size=UDim2.new(1,0,0,60),BackgroundColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=0.94,
            BorderSizePixel=0,ClipsDescendants=true},{
            Creator:New("UICorner",{CornerRadius=UDim.new(0,12)}),
            Creator:New("UIStroke",{Thickness=1,Color=Color3.new(1,1,1),Transparency=0.87}),
            Creator:New("UIGradient",{Rotation=110,Transparency=NumberSequence.new({
                NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,0.45)})}),
            Creator:New("UIBlur",{Strength="Light"}),
        })
        KeySystem.GameCard={HolderFrame=card,IsBlur=true}
        local gameIcon=Creator:New("ImageLabel", {Parent=card,Name="GameIcon",BackgroundTransparency=1,
            Position=UDim2.fromOffset(10,10),Size=UDim2.fromOffset(40,40),
            Image="rbxthumb://type=GameIcon&id="..game.GameId.."&w=150&h=150"}, {
            Creator:New("UICorner",{CornerRadius=UDim.new(0,10)})})
        local gameName=text(card,"GameName","Current experience",17,22)
        gameName.Position=UDim2.fromOffset(60,8);gameName.Size=UDim2.new(1,-70,0,22);gameName.TextSize=12
        local place=text(card,"PlaceId","Roblox - "..game.PlaceId,39,20,"Placeholder2")
        place.Position=UDim2.fromOffset(60,31);place.Size=UDim2.new(1,-70,0,20);place.TextSize=10
        task.spawn(function()
            local ok,info=pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
            if ok and gameName.Parent then
                gameName.Text=info.Name
                if info.IconImageAssetId and info.IconImageAssetId > 0 then
                    gameIcon.Image="rbxassetid://"..info.IconImageAssetId
                end
            end
        end)
        text(details,"ExecutorLabel","Executor",96,24,"Placeholder2")
        local executor="Roblox"
        local identify=identifyexecutor or getexecutorname
        if identify then local ok,name=pcall(identify);if ok then executor=tostring(name) end end
        local executorText=text(details,"Executor",executor,96,24)
        executorText.Position=UDim2.new(0.44,0,0,96);executorText.Size=UDim2.new(0.56,0,0,24)
        text(details,"StatusLabel","Status",120,24,"Placeholder2")
        local status=text(details,"Status","Key required",120,24)
        status.Position=UDim2.new(0.44,14,0,120);status.Size=UDim2.new(0.56,-14,0,24)
        Creator:New("Frame",{Parent=details,Name="StatusDot",Position=UDim2.new(0.44,0,0,129),
            Size=UDim2.fromOffset(6,6),BorderSizePixel=0,BackgroundColor3=Color3.fromRGB(255,185,45)}, {
            Creator:New("UICorner",{CornerRadius=UDim.new(1,0)})})
        Creator:New("Frame",{Parent=details,Position=UDim2.fromOffset(0,148),Size=UDim2.new(1,0,0,1),
            BorderSizePixel=0,BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=0.85})
        text(details,"VerificationLabel","Verification",158,24)
        text(details,"Verification","Awaiting key",180,24,"Placeholder2")
        local function detailIcon(labelName,iconName,y)
            local icon=Creator.IconsModule:GetImage({Icon=iconName,IconSize=16,IconTheme="White"})
            icon.Name=labelName.."Icon";icon.Parent=details;icon.Position=UDim2.fromOffset(0,y+4)
            details[labelName].Position=UDim2.fromOffset(22,y)
            details[labelName].Size=UDim2.new((labelName=="Heading" or labelName=="VerificationLabel") and 1 or 0.44,-22,0,24)
        end
        detailIcon("Heading","solar:gamepad-bold",0)
        detailIcon("ExecutorLabel","solar:cpu-bold",96)
        detailIcon("StatusLabel","solar:info-circle-bold",120)
        detailIcon("VerificationLabel","solar:shield-check-bold",158)
        KeySystem.DetailsFrame=details
        KeySystem.Input=InputFrame
        if Properties.PreviewImage then
            local uri=Properties.PreviewImage
            local remote=type(uri)=="string" and uri:match("^https?://")
            local preview=ImageModule:New({Parent=content,Window=KeySystem,Image=remote and "" or uri,
                Radius=16,ScaleType="Crop",IsStroke=true})
            preview.ImageFrame.Name="PreviewImage"
            preview.ImageFrame.Position=UDim2.fromOffset(20,112)
            preview.ImageFrame.Size=UDim2.new(0.62,-40,1,-112-(TopbarHeight*2+32))
            preview.ImageFrame.BackgroundTransparency=1
            KeySystem.PreviewImage=preview.ImageFrame
            if remote then task.spawn(function()
                local ok,asset=pcall(Creator.LoadAsset,Creator,uri)
                if ok and preview.ImageFrame.Parent then preview:Set(asset) end
            end) end
        end
    end
	KeySystem.HolderFrame = Frame.HolderFrame
	function KeySystem:Submit(Key) return CheckKey(Key) end
	function KeySystem:Close()
		if self.Closed then return self end
		self.Closed = true
		Frame:Close(true)
		return self
	end
	Frame:Open()

	return KeySystem
end

return KeySystemModule
