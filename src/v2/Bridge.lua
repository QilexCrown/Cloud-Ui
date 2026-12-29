-- Cloud UI adapter for the pinned, MIT-licensed WindUI v2 controls.
local Runtime = require("./Runtime")
local DialogFactory = require("./Dialog")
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
    local overlay = creator:New("Frame", {
        Name = "V2DialogOverlay", Parent = window.UIElements.Main.Main,
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BackgroundColor3 = Color3.new(0, 0, 0), Visible = false, Active = true, ZIndex = 10000,
    })
    local context = {
        Radius = window.Radius, ElementRadius = window.Radius - 4, Padding = window.UIPadding,
        IsFlat = window.IsFlat or false, IsRefraction = window.IsRefraction or false, DarkeningFrame = overlay, ActiveDialogs = {},
        AllElements = window.AllElements, AllElementsWithFlag = {}, Config = nil,
        AccentColor = "Blue", AccentForegroundColor = "White", ShowingSomething = false,
    }
    function context:ShowSomething()
        self.ShowingSomething = true
        overlay.Visible = true
        creator.TweenModule:Tween(overlay, 0.18, {BackgroundTransparency = 0.45}):Play()
    end
    function context:HideSomething()
        self.ShowingSomething = false
        creator.TweenModule:Tween(overlay, 0.18, {BackgroundTransparency = 1}):Play()
        task.delay(0.19, function()
            if not self.ShowingSomething and overlay.Parent then overlay.Visible = false end
        end)
    end
    window.V2Context = context
    DialogFactory(context, v2)
    local oldDestroy = window.Destroy
    function window:Destroy(...)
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
                action.AccentColor = action.AccentColor or (button.Variant == "Primary" and "Blue" or "Button")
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
    window.Island = v2.Island
    return window
end

function Bridge.Notify(library, properties)
    return Bridge.Get(library):Notification(properties or {})
end

Bridge.Names = names
return Bridge
