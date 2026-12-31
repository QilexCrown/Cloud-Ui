-- Cloud UI adapter for the pinned, MIT-licensed WindUI v2 controls.
local Runtime = require("./Runtime")
local DialogFactory = require("./Dialog")
local Sidebar = require("./Sidebar")
local Bridge = {}
local sessions = setmetatable({}, {__mode = "k"})
local names = {"Button", "Checkbox", "Code", "Colorpicker", "Dropdown", "Group", "HStack", "VStack",
    "Image", "Input", "Keybind", "Label", "Paragraph", "Progress", "Space", "Divider", "Switch",
    "Viewport", "Accordion", "Slider", "ButtonGroup"}
local aliases = {Toggle = "Switch", ProgressBar = "Progress"}

local function normalize(name, properties)
    local p = table.clone(properties)
    p.Content = p.Content or p.Desc
    if p.Callback then
        if name == "Button" then p.OnClick = p.OnClick or p.Callback
        elseif name == "Switch" then p.OnSwitch = p.OnSwitch or p.Callback
        elseif name == "Checkbox" then p.OnToggle = p.OnToggle or p.Callback
        elseif name == "Keybind" then p.OnKeyCode = p.OnKeyCode or p.Callback
        else p.OnChange = p.OnChange or p.Callback end
    end
    if name == "Slider" or name == "Progress" then
        if type(p.Value) == "table" then
            p.Min, p.Max, p.Value = p.Value.Min or 0, p.Value.Max or 100, p.Value.Default or 0
        end
        p.Step = p.Step or p.Increment
    elseif name == "Dropdown" then
        p.Options = p.Options or p.Values
        if p.Selected == nil then p.Selected = p.Value end
        if p.IsMulti == nil then p.IsMulti = p.Multi end
    elseif name == "Colorpicker" then p.Color = p.Color or p.Default
    elseif name == "Code" then p.Code = p.Code or p.Content or ""
    elseif name == "Label" then p.Text = p.Text or p.Title or ""
    elseif name == "Space" then p.Height = p.Height or (p.Columns and p.Columns * 8)
    elseif name == "Keybind" and type(p.Value) == "string" then p.KeyCode = p.KeyCode or Enum.KeyCode[p.Value] end
    return p
end
Bridge.Normalize = normalize

function Bridge.Get(library)
    if sessions[library] then return sessions[library] end
    local v2 = Runtime(library.Creator.Icons)
    v2._CloudNormalize(normalize)
    v2.ScreenGui.DisplayOrder = library.ScreenGui.DisplayOrder + 1
    sessions[library] = v2
    if library.Theme and v2.Creator.ThemeModule.AllThemes[library.Theme] then
        v2.Creator.ThemeModule:SetTheme(library.Theme)
    end
    library.V2, library.Island = v2, v2.Island
    Bridge.SetNotificationPosition(library, library.NotificationPosition or "down")
    local originalSetTheme = library.SetTheme
    function library:SetTheme(theme)
        local result = originalSetTheme(self, theme)
        if v2.Creator.ThemeModule.AllThemes[theme] then v2.Creator.ThemeModule:SetTheme(theme) end
        return result
    end
    return v2
end

function Bridge.Context(window, library)
    if window.V2Context then return window.V2Context end
    local v2 = Bridge.Get(library)
    local creator = v2.Creator
    local root = window.UIElements.Main
    root.Visible = false
    local originalParent = root.Parent
    local surface = Instance.new("CanvasGroup")
    surface.Name = "V2WindowFade"
    surface.Size = UDim2.fromScale(1, 1)
    surface.BackgroundTransparency = 1
    surface.Visible = false
    surface.Parent = originalParent
    local overlay = creator:New("Frame", {
        Name = "V2DialogOverlay", Parent = v2.ScreenGui.Overlay,
        BackgroundTransparency = 1, BackgroundColor3 = Color3.new(0, 0, 0),
        Visible = false, Active = true, ZIndex = 10000,
    }, {creator:New("UICorner", {CornerRadius = UDim.new(0, window.Radius)})})
    -- A rounded native shadow replaces the legacy nine-slice texture.
    -- Clipping that sliced texture creates visible wedges at its corners.
    if root:FindFirstChild("Blur") then root.Blur.Image = "" end
    local shadow = creator:New("Frame", {
        Name = "V2WindowShadow", Parent = root, Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, ZIndex = -1,
    }, {
        creator:New("UICorner", {CornerRadius = UDim.new(0, window.Radius)}),
        creator:New("UIShadow", {Name = "Shadow", BlurRadius = UDim.new(0, 48), ThemeTag = {Color = "Shadow"}}),
    })
    -- Measure the portal's actual coordinate space, including GUI insets and UIScale.
    local origin = creator:New("Frame", {
        Name = "V2PortalCoordinates", Parent = v2.ScreenGui.Overlay,
        Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(100, 100),
        BackgroundTransparency = 1, Visible = false,
    })
    local lastPosition, lastSize, lastOrigin, lastScale
    local function alignOverlay()
        if not root.Parent then return end
        local position, size, parentOrigin = root.AbsolutePosition, root.AbsoluteSize, origin.AbsolutePosition
        local scale = math.max(origin.AbsoluteSize.X / 100, 0.001)
        if position == lastPosition and size == lastSize and parentOrigin == lastOrigin and scale == lastScale then return end
        lastPosition, lastSize, lastOrigin, lastScale = position, size, parentOrigin, scale
        overlay.Position = UDim2.fromOffset((position.X - parentOrigin.X) / scale, (position.Y - parentOrigin.Y) / scale)
        overlay.Size = UDim2.fromOffset(size.X / scale, size.Y / scale)
    end
    creator:AddSignal(root:GetPropertyChangedSignal("AbsolutePosition"), alignOverlay)
    creator:AddSignal(root:GetPropertyChangedSignal("AbsoluteSize"), alignOverlay)
    -- Reparenting into the fade canvas settles during layout, after property callbacks.
    creator:AddSignal(creator.Services.RunService.RenderStepped, alignOverlay)
    alignOverlay()
    local context = {
        Radius = window.Radius, ElementRadius = window.Radius - 4, Padding = window.UIPadding,
        IsFlat = window.IsFlat or false, IsRefraction = window.IsRefraction or false,
        DarkeningFrame = overlay, ActiveDialogs = {}, FadeSurface = surface,
        AllElements = window.AllElements, AllElementsWithFlag = {}, Config = nil,
        AccentColor = "Blue", AccentForegroundColor = "White", ShowingSomething = false, IslandExpanded = false, FocusTransparency = 0.75, Minimized = false,
    }
    function context:UpdateFade()
        if self.Destroying or self.LifecycleTransition or not root.Parent then return end
        local focused = self.ShowingSomething or self.IslandExpanded
        local faded = focused or self.Minimized
        overlay.Active = focused and not self.Minimized
        if faded then
            overlay.Visible = true
            surface.Visible = true
            root.Parent = surface
        end
        creator.TweenModule:Tween(surface, 0.18, {GroupTransparency = self.Minimized and 1 or (focused and self.FocusTransparency or 0)},
            Enum.EasingStyle.Exponential, Enum.EasingDirection.Out):Play()
        if not faded then
            task.delay(0.19, function()
                if not self.Destroying and not self.LifecycleTransition and not self.ShowingSomething and not self.IslandExpanded and not self.Minimized and root.Parent then
                    root.Parent = originalParent
                    surface.Visible = false
                    overlay.Visible = false
                end
            end)
        end
    end
    function context:ShowSomething()
        self.ShowingSomething = true
        self:UpdateFade()
    end
    function context:HideSomething()
        self.ShowingSomething = false
        self:UpdateFade()
    end
    local nativeClose = window.Close
    local transition = 0
    local scaleObject = library.UIScaleObj
    local blur = creator:New("UIBlur", {Name = "WindowMotionBlur", Parent = root,
        Strength = "Medium", Transparency = 1})
    context.MotionBlur = blur
    local drop = creator:New("Frame", {Name = "WindowWaterDrop", Parent = originalParent, ZIndex = 100,
        BackgroundTransparency = 0, BackgroundColor3 = root.Background.ImageColor3,
        AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(30, 30), Visible = false}, {
        creator:New("UICorner", {Name = "Corner", CornerRadius = UDim.new(0, 15)}),
        creator:New("UIScale", {Scale = library.UIScale or 1}),
        creator:New("UIShadow", {BlurRadius = UDim.new(0, 36), ThemeTag = {Color = "Shadow"}}),
    })
    context.WindowDrop, context.RestorePosition = drop, root.Position
    local pendingCards = {}
    local function restoreCards()
        for _, card in ipairs(pendingCards) do
            for _, item in ipairs(card) do
                if item.object.Parent then creator.TweenModule:Tween(item.object, 0, item.properties):Play() end
            end
        end
        table.clear(pendingCards)
    end
    local function prepareCards()
        restoreCards()
        local tab = window.TabModule and window.TabModule.Tabs[window.TabModule.SelectedTab]
        if not tab then return {} end
        local cards = {}
        for _, element in ipairs(tab.Elements or {}) do
            if element.__type ~= "Label" and element.__type ~= "Space" and element.__type ~= "Divider" then
                local object = element.Holder or element.HolderFrame or element.ElementFrame or element.ImageFrame
                if typeof(object) == "table" then object = object._Instance end
                if typeof(object) == "Instance" and object:IsA("GuiObject") then
                    local card = {}
                    local objects = object:GetDescendants()
                    table.insert(objects, 1, object)
                    for _, child in ipairs(objects) do
                        local props = {}
                        if child:IsA("GuiObject") then props.BackgroundTransparency = child.BackgroundTransparency end
                        if child:IsA("ImageLabel") or child:IsA("ImageButton") then props.ImageTransparency = child.ImageTransparency end
                        if child:IsA("TextLabel") or child:IsA("TextButton") or child:IsA("TextBox") then props.TextTransparency = child.TextTransparency end
                        if child:IsA("UIStroke") or child:IsA("UIShadow") then props.Transparency = child.Transparency end
                        if next(props) then
                            table.insert(card, {object = child, properties = props})
                            for property in pairs(props) do child[property] = 1 end
                        end
                    end
                    table.insert(cards, card)
                end
            end
        end
        pendingCards = cards
        return cards
    end
    local function closeController()
        return {Destroy = function()
            if not window.Destroyed then return nativeClose(window):Destroy() end
        end}
    end
    function window:Close()
        if self.Destroyed or context.Minimized then return closeController() end
        if not context.LifecycleTransition then context.RestorePosition = root.Position end
        transition = transition + 1
        local token = transition
        self.Closed, self.CanDropdown = true, false
        context.Minimized, context.LifecycleTransition = true, true
        overlay.Visible, overlay.Active = false, false
        surface.Visible = true
        root.Parent = surface
        if v2.Island.BigCurrentActivity then v2.Island.BigCurrentActivity:HideBig() end
        for _, dialog in pairs(context.ActiveDialogs) do dialog:Close() end
        creator.TweenModule:Tween(surface, 0.16, {GroupTransparency = 1},
            Enum.EasingStyle.Quad, Enum.EasingDirection.Out):Play()
        task.wait(0.17)
        if token == transition then
            root.Visible, drop.Visible = false, false
            restoreCards()
            context.WindowPhase = "hidden"
            context.LifecycleTransition = false
            library:ToggleAcrylic(false)
            if self.OnCloseCallback and not context.Destroying then task.spawn(library.Creator.SafeCallback, self.OnCloseCallback) end
        end
        return closeController()
    end
    function window:Open()
        if self.Destroyed or context.Destroying then return end
        if not self.Closed and not context.Minimized and context.MotionReady then context:UpdateFade(); return self end
        transition = transition + 1
        local token = transition
        restoreCards()
        context.MotionReady = true
        context.Minimized, context.LifecycleTransition = false, true
        context.WindowPhase, context.RevealedCards = "drop", 0
        self.Closed, self.CanDropdown, self.CanResize = false, false, false
        surface.Visible, root.Visible, root.Main.Visible = true, false, false
        root.Parent = surface
        root.Position = context.RestorePosition
        creator.TweenModule:Tween(root, 0, {Size = self.Size}):Play()
        root.Background.ImageTransparency = self.Transparent and library.TransparencyValue or 0
        for _, child in root.Background:GetChildren() do
            if child:IsA("GuiObject") and child.Position.Y.Scale == 1 and child.Size.Y.Offset == 4 then
                child.Size = UDim2.fromOffset(self.DragFrameSize or 160, 4)
            elseif child:IsA("Frame") and child.Position.X.Scale == 1 and child.Position.Y.Scale == 1 and child:FindFirstChild("ImageLabel") then
                child.ImageLabel.ImageTransparency = self.Resizable and 0.8 or 1
            end
        end
        creator.TweenModule:Tween(surface, 0, {GroupTransparency = 0}):Play()
        local baseScale = library.UIScale or 1
        if scaleObject then scaleObject.Scale = baseScale end
        drop.UIScale.Scale = baseScale
        drop.BackgroundColor3 = root.Background.ImageColor3
        local compact = v2.Island.CompactFrame
        local startPosition = compact and (compact.AbsolutePosition + compact.AbsoluteSize / 2 - surface.AbsolutePosition)
            or Vector2.new(surface.AbsoluteSize.X / 2, 40)
        startPosition = Vector2.new(math.clamp(startPosition.X, 20 - surface.AbsolutePosition.X, math.max(20 - surface.AbsolutePosition.X, surface.AbsoluteSize.X - 20)), math.max(32 - surface.AbsolutePosition.Y, startPosition.Y))
        drop.Position, drop.Size = UDim2.fromOffset(startPosition.X, startPosition.Y), UDim2.fromOffset(30, 30)
        drop.Corner.CornerRadius, drop.Visible = UDim.new(0, 15), true
        creator.TweenModule:Tween(drop, 0.18, {Position = UDim2.fromOffset(startPosition.X, startPosition.Y + 54)},
            Enum.EasingStyle.Quad, Enum.EasingDirection.In):Play()
        if self.OpenButtonMain and self.IsOpenButtonEnabled then self.OpenButtonMain:Visible(false) end
        library:ToggleAcrylic(true)
        if self.OnOpenCallback then task.spawn(library.Creator.SafeCallback, self.OnOpenCallback) end
        task.delay(0.18, function()
            if token ~= transition or context.Destroying then return end
            context.WindowPhase = "expand"
            creator.TweenModule:Tween(drop, 0.28, {Size = self.Size, Position = context.RestorePosition},
                Enum.EasingStyle.Quart, Enum.EasingDirection.Out):Play()
            creator.TweenModule:Tween(drop.Corner, 0.28, {CornerRadius = UDim.new(0, self.Radius)}):Play()
        end)
        task.delay(0.47, function()
            if token ~= transition or context.Destroying then return end
            context.WindowPhase = "cards"
            local cards = prepareCards()
            context.RevealCardCount, context.CardRevealTimes = #cards, {}
            root.Visible, root.Main.Visible, drop.Visible = true, true, false
            self.CanDropdown, self.CanResize = true, self.Resizable
            blur.Transparency = 0.15
            creator.TweenModule:Tween(blur, 0.15, {Transparency = 1}):Play()
            context.LifecycleTransition = false
            context:UpdateFade()
            for index, card in ipairs(cards) do
                task.delay((index - 1) * 0.05, function()
                    if token ~= transition or context.Destroying then return end
                    context.RevealedCards = index
                    context.CardRevealTimes[index] = os.clock()
                    for _, item in ipairs(card) do
                        if item.object.Parent then creator.TweenModule:Tween(item.object, 0.16, item.properties):Play() end
                    end
                end)
            end
            task.delay(#cards * 0.05 + 0.18, function()
                if token == transition and not context.Destroying then
                    context.WindowPhase = "shown"
                    table.clear(pendingCards)
                end
            end)
        end)
        return self
    end
    window.V2Context = context
    DialogFactory(context, v2)
    local oldDestroy = window.Destroy
    function window:Destroy(...)
        context.Destroying = true
        if self.WindowActivity then self.WindowActivity:Hide(true) end
        for _, dialog in pairs(context.ActiveDialogs) do dialog:Close() end
        local result = oldDestroy(self, ...)
        task.delay(0.5, function()
            for _, connection in ipairs(creator.Signals) do connection:Disconnect() end
            table.clear(creator.Signals)
            if v2.ScreenGui then v2.ScreenGui:Destroy() end
        end)
        return result
    end
    return context
end

local function adaptResult(result, kind)
    if not result then return result end
    result.__type = kind
    result.ElementFrame = result.Holder or result.HolderFrame or result.LabelFrame
    if not result.SetDesc and result.SetContent then result.SetDesc = result.SetContent end
    if not result.Get then function result:Get() return self.Value end end
    if kind == "Progress" and not result.GetPercentage then
        function result:GetPercentage()
            return self.Max == self.Min and 0 or (self.Value - self.Min) / (self.Max - self.Min) * 100
        end
    end
    return result
end

function Bridge.Load(target, container, elements, window, library, onCreate, elementsModule, scale, tab)
    local v2, context = Bridge.Get(library), Bridge.Context(window, library)
    target.Elements = target.Elements or {}
    local function add(kind, config)
        config = normalize(kind, config or {})
        config.Parent, config.Window, config.Library, config.Creator = container, context, v2, v2.Creator
        config.ScrollFrame, config.ListPadding = container, 6
        local result = v2._CloudRequire("components/elements/" .. kind):New(config)
        adaptResult(result, kind)
        if config.Flag then context.AllElementsWithFlag[config.Flag] = result end
        table.insert(target.Elements, result)
        table.insert(window.AllElements, result)
        if tab and tab ~= target then table.insert(tab.Elements, result) end
        if onCreate then onCreate(result, target.Elements) end
        return result
    end
    for _, name in ipairs(names) do target[name] = function(_, config) return add(name, config) end end
    for alias, name in pairs(aliases) do target[alias] = function(_, config) return add(name, config) end end
    function target:Section(config)
        config = config or {}
        local stack = add("VStack", {})
        if config.Title then stack:Label({Text = config.Title, Weight = "SemiBold", IsPadding = true}) end
        stack.Section = function(self, options)
            return self:Label({Text = (options or {}).Title or "", Weight = "SemiBold", IsPadding = true})
        end
        return stack
    end
    function target:UpdateAllElementShapes() end -- Native v2 groups own their shapes.
end

function Bridge.AttachWindow(window, library, properties)
    properties = properties or {}
    window.IsFlat, window.IsRefraction = properties.IsFlat or false, properties.IsRefraction or false
    local v2, context = Bridge.Get(library), Bridge.Context(window, library)
    function window:Dialog(properties)
        properties = table.clone(properties or {})
        if properties.Buttons then
            properties.Actions = {}
            for _, button in ipairs(properties.Buttons) do
                local action = table.clone(button)
                local destructive = button.Title == "Close Window" or button.Destructive
                action.AccentColor = action.AccentColor or (destructive and "Red" or (button.Variant == "Primary" and "Blue" or "Button"))
                if destructive then action.TitleColor = action.TitleColor or "White" end
                action.OnClick = function(dialog)
                    dialog:Close()
                    if button.Callback then button.Callback() end
                end
                table.insert(properties.Actions, action)
            end
        end
        local dialog = context:Dialog(properties)
        dialog:Open()
        return dialog
    end
    function window:AdvancedDialog(properties)
        properties = table.clone(properties or {})
        properties.Window, properties.Library = context, v2
        return v2._CloudRequire("components/ui/AdvancedDialog"):New(properties)
    end
    if window.SetUIScale then
        local originalScale = window.SetUIScale
        function window:SetUIScale(value)
            local result = originalScale(self, value)
            v2.Creator:SetUIScale(value)
            return result
        end
    end
    local island = v2.Island
    local refresh = island.RefreshActivities
    function island:RefreshActivities(...)
        local result = refresh(self, ...)
        context.IslandExpanded = self.BigOpened == true
        context:UpdateFade()
        return result
    end
    local activity
    local function collapseIsland()
        if activity then activity:HideBig() end
    end
    function window:ToggleFromIsland()
        collapseIsland()
        if self.Closed or context.Minimized then self:Open() else self:Close() end
    end
    local actions = {
        {Title = "Unload", AccentColor = "RedHalf2Transparent", TitleColor = "Red", OnClick = function()
            collapseIsland()
            window:Destroy()
        end},
        {Title = "Show", AccentColor = "Blue", TitleColor = "White", OnClick = function()
            collapseIsland()
            window:Open()
        end},
    }
    activity = island:Activity({
        ID = "CloudUIWindow", SmallLeftIcon = window.Icon or "lucide:cloud", SmallRightTitle = window.Title,
        SmallIcon = window.Icon or "lucide:cloud", SmallTitle = window.Title, OpenBigOnHold = true,
        BigSize = Vector2.new(360, 66),
        BigLeft = {island.Templates:Title({Icon = window.Icon or "lucide:cloud", Title = window.Title, Content = window.Author})},
        BigRight = {island.Templates:Buttons({Actions = actions})},
        OnClick = function() window:ToggleFromIsland() end,
    })
    window.WindowActivity, window.IslandActions = activity, actions
    window.Island = island
    Sidebar.Attach(window, library)
    -- The initial v1 constructor has a deferred open; supersede its size tween.
    task.delay(0.08, function()
        if not window.Destroyed and not context.Destroying then window:Open() end
    end)
    return window
end

function Bridge.SetNotificationPosition(library, position)
    assert(type(position) == "string", 'Notification position must be "up" or "down"')
    position = string.lower(position)
    assert(position == "up" or position == "down", 'Notification position must be "up" or "down"')
    library.NotificationPosition = position
    local v2 = Bridge.Get(library)
    local module = v2._CloudRequire("components/ui/Notification")
    module.Container.UIListLayout.VerticalAlignment = position == "down" and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top
    return library
end

function Bridge.KeySystem(library, properties)
    local config = table.clone(properties or {})
    config.Title = config.Title or "Cloud UI"
    config.Author = config.Author or "Qilex"
    config.Body = config.Body or config.Desc or config.Description
    config.Icon = config.Icon or "solar:cloud-bold"
    config.IconColor = config.IconColor or "White"
    config.ButtonAccentColor = config.ButtonAccentColor or "White"
    config.ButtonTitleColor = config.ButtonTitleColor or "Black"
    if config.ShowDetails and not config.Size then config.Size = Vector2.new(720, 450) end
    return Bridge.Get(library):KeySystem(config)
end

function Bridge.Notify(library, properties)
    return Bridge.Get(library):Notification(properties or {})
end

Bridge.Names = names
return Bridge
