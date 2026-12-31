-- Complete Cloud UI showcase. Third-party credits: THIRD_PARTY_NOTICES.md.
local CloudUI
local ok, result = pcall(function() return require("../src/Init") end)
if ok then CloudUI = result else
    CloudUI = assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/QilexCrown/Cloud-Ui/main/dist/main.lua")))()
end
local unlocked = false
local keySystem = CloudUI:KeySystem({
    Title = "Cloud UI", Author = "Qilex",
    Icon = "solar:cloud-bold", IconColor = "White",
    ButtonAccentColor = "White", ButtonTitleColor = "Black",
    Body = "password:1234", ShowDetails = true,
    PreviewImage = "https://raw.githubusercontent.com/QilexCrown/Cloud-Ui/main/assets/keysystem-clouds.jpg",
    GetKey = function()
        if setclipboard then setclipboard("1234") end
        CloudUI:Notify({Title = "Cloud UI", Content = "Preview password: 1234", Duration = 3})
    end,
    OnKey = function(password)
        unlocked = password == "1234"
        return unlocked
    end,
})
repeat task.wait() until unlocked or keySystem.Closed
if not unlocked then return end

local Window = CloudUI:CreateWindow({
    Title = "Cloud UI", Author = "Qilex", Folder = "CloudUIExample",
    Icon = "solar:folder-2-bold-duotone", Size = UDim2.fromOffset(680, 506), Radius = 22,
    Topbar = {Height = 44, ButtonsType = "Mac"},
    User = {Enabled = true, Anonymous = false},
})
Window:Tag({Title = "v" .. CloudUI.Version, Icon = "github", Color = Color3.fromHex("#1c1c1c"), Border = true})
local function notify(title, content)
    CloudUI:Notify({Title = title, Content = content, Duration = 4})
end
local Overview = Window:Tab({Title = "Playground", Icon = "solar:home-2-bold-duotone"})
local Tabs = {}
Overview:Label({Text = "COMPONENT STUDIO", TextSize = 11, Weight = "SemiBold", TextColor = "SecondaryForeground", IsPadding = true})
Overview:Label({Text = "Cloud UI playground", TextSize = 27, Weight = "SemiBold", IsPadding = true})
Overview:Label({Text = "Try an interaction. Find your style. Build your next interface.", TextSize = 14, TextColor = "SecondaryForeground", IsPadding = true})
Overview:Space({Height = 12})
local cards = Overview:HStack()
cards:Paragraph({Title = "20 element demos", Content = "Controls, layouts and media", Icon = "solar:widget-2-bold-duotone"})
cards:Paragraph({Title = "Live motion", Content = "Focus, minimize and restore", Icon = "solar:folder-2-bold-duotone"})
Overview:Space({Height = 10})
local status = Overview:Label({Text = "PREVIEW / Ready", TextSize = 12, TextColor = "SecondaryForeground", IsPadding = true})
local preview = Overview:Group()
preview:Input({Title = "Preview name", Value = "Cloud UI", OnChange = function(value) status:Set("PREVIEW / " .. value) end})
preview:Switch({Title = "Live preview", Value = true, OnSwitch = function(value) status:Set(value and "PREVIEW / Live" or "PREVIEW / Paused") end})
preview:Dropdown({Title = "Accent preview", Options = {"Blue", "Yellow", "Green", "Purple"}, Selected = "Blue",
    OnChange = function(value) status:Set("PREVIEW / " .. tostring(value)) end})
Overview:Space({Height = 10})
Overview:ButtonGroup({Title = "Explore", Actions = {
    {Title = "Controls", OnClick = function() Tabs.Button:Select() end},
    {Title = "Layouts", OnClick = function() Tabs.Group:Select() end},
    {Title = "Motion", OnClick = function() Tabs.Motion:Select() end},
}})
local descriptions = {
    Button = "Press, hover and compare button variants.", Checkbox = "Choose a checked state and an accent.",
    Switch = "Small controls with a clear on/off state.", Input = "Edit values and see the preview respond.",
    Dropdown = "Single, multiple, searchable and advanced choices.", Colorpicker = "Explore color and opacity in a focused picker.",
    Keybind = "Choose a shortcut and try it.", Slider = "Continuous, stepped and decimal adjustments.",
    Progress = "A live view of changing values.", Group = "Related controls, joined into one surface.",
    HStack = "Compose horizontal rows.", VStack = "Build vertical compositions.", Accordion = "Progressive disclosure with nested controls.",
    Label = "Type hierarchy, weights and accent colors.", Paragraph = "Titles, icons and supporting content.",
    Space = "Give a composition room to breathe.", Divider = "Separate related sections.",
    Image = "A dedicated image preview.", Viewport = "Drag a three-dimensional preview.", Code = "Readable code with copy and scrolling.",
}
local icons = {
    Button = "solar:cursor-square-bold-duotone", Checkbox = "solar:check-square-bold-duotone",
    Switch = "solar:check-square-bold-duotone", Input = "solar:password-minimalistic-input-bold-duotone",
    Dropdown = "solar:hamburger-menu-bold-duotone", Colorpicker = "solar:folder-2-bold-duotone",
    Keybind = "solar:password-minimalistic-input-bold-duotone", Slider = "solar:square-transfer-horizontal-bold-duotone",
    Progress = "solar:square-transfer-horizontal-bold-duotone", Image = "solar:folder-2-bold-duotone",
    Viewport = "solar:widget-2-bold-duotone", Code = "solar:file-text-bold-duotone",
}
for _, category in ipairs({
    {Title = "INTERACT", Items = {"Button", "Checkbox", "Switch", "Input", "Dropdown", "Colorpicker", "Keybind", "Slider", "Progress"}},
    {Title = "COMPOSE", Items = {"Group", "HStack", "VStack", "Accordion", "Label", "Paragraph", "Space", "Divider"}},
    {Title = "DISPLAY", Items = {"Image", "Viewport", "Code"}},
}) do
    local section = Window:Section({Title = category.Title, Opened = true})
    for _, name in ipairs(category.Items) do
        local tab = section:Tab({Title = name, Icon = icons[name] or "solar:widget-2-bold-duotone"})
        Tabs[name] = tab
        tab:Label({Text = name, TextSize = 24, Weight = "SemiBold", IsPadding = true})
        tab:Label({Text = descriptions[name], TextSize = 13, TextColor = "SecondaryForeground", IsPadding = true})
        tab:Space({Height = 12})
    end
end

-- Example2 accordion composition: simple panels and an expandable row of controls.
Tabs.Accordion:Accordion({Title = "What is Cloud UI?"}):Paragraph({Title = "Cloud UI", Content = "The native controls and effects used by this showcase."})
Tabs.Accordion:Accordion({Title = "Who created this library?"}):Paragraph({Title = "Credits", Content = "Cloud UI by Qilex."})
local AccordionElements = Tabs.Accordion:Accordion({Title = "Show some elements"})
local AccordionRow = AccordionElements:HStack()
AccordionRow:Switch({Title = "Toggle", EnabledAccentColor = "Yellow"})
AccordionRow:Slider({Title = "", FullWidth = true, Min = 0, Max = 100, Value = 50, IsLabel = false,
    IsTooltip = true, AccentColor = "Yellow", TooltipAccentColor = "Yellow", TooltipTitleColor = "Black"})
AccordionRow:ButtonGroup({Title = "Button", Actions = {{Title = "Button", AccentColor = "Yellow", TitleColor = "Black",
    OnClick = function() notify("Accordion", "Nested button clicked") end}}})
AccordionElements:Switch({Title = "Refraction enabled", Value = Window.IsRefraction, OnSwitch = function(value)
    Window.IsRefraction, Window.V2Context.IsRefraction = value, value
end})
local Nested = AccordionElements:Accordion({Title = "Nested accordion"})
Nested:Checkbox({Title = "Nested checkbox"})
Nested:Input({Title = "Nested input", Placeholder = "Type here"})

Tabs.Button:Label({Text = "Buttons", Weight = "Medium", IsPadding = true})
Tabs.Button:Button({Title = "Primary button", Content = "Native press, hover and shadow effects.", AccentColor = "Yellow",
    TitleColor = "Black", ContentColor = "Black", OnClick = function() notify("Button", "Primary clicked") end})
Tabs.Button:Button({Title = "Icon button", Icon = "lucide:mouse-pointer-2", OnClick = function() notify("Button", "Icon button clicked") end})
Tabs.Button:ButtonGroup({Title = "ButtonGroup", Actions = {
    {Title = "First", AccentColor = "Blue", TitleColor = "White", OnClick = function() notify("ButtonGroup", "First") end},
    {Title = "Second", AccentColor = "Yellow", TitleColor = "Black", OnClick = function() notify("ButtonGroup", "Second") end},
}})
Tabs.Checkbox:Checkbox({Title = "Default checkbox", Value = false})
Tabs.Checkbox:Checkbox({Title = "Checked checkbox", Value = true})
Tabs.Checkbox:Checkbox({Title = "Yellow checkbox", Value = true, EnabledAccentColor = "Yellow", EnabledIconColor = "Black"})
Tabs.Code:Code({Code = 'print("Hello, Cloud UI!")'})
Tabs.Code:Code({Title = "Example", Code = 'local selected = true\nif selected then\n    print("Qilex")\nend', CanCopy = true})
Tabs.Code:Code({Title = "Scrollable code", MaxHeight = 180, Code = string.rep('print("Native v2 code")\n', 24)})
Tabs.Colorpicker:Colorpicker({Title = "Accent color", Color = Color3.fromHex("#FFCC00"), IsTransparent = true})
Tabs.Colorpicker:Colorpicker({Title = "Opaque color", Color = Color3.fromRGB(80, 160, 255), IsTransparent = false})
Tabs.Colorpicker:Paragraph({Title = "Focused picker", Content = "Opening either picker fades the window to translucency; closing it restores the window."})
Tabs.Dropdown:Dropdown({Title = "Single selection", Options = {"First", "Second", "Third"}, Selected = "First"})
Tabs.Dropdown:Dropdown({Title = "Multiple selection", Options = {"Red", "Yellow", "Green", "Blue"}, IsMulti = true, Selected = {"Blue"}})
Tabs.Dropdown:Dropdown({Title = "Searchable options", IsSearchBar = true, Options = {"Apple", "Banana", "Cherry", "Grape", "Orange", "Peach"}, Selected = "Apple"})
local advancedOptions = {}
for _, item in ipairs({{"New File", "Create a new file", "solar:file-text-bold"},
    {"Open file", "Open an existing file", "solar:folder-bold"}, {"Save file", "Save the current file", "solar:diskette-bold"},
    {"Delete file", "Move to trash", "solar:trash-bin-trash-bold"}}) do
    table.insert(advancedOptions, {Title = item[1], Content = item[2], Icon = item[3],
        IconColor = item[1] == "Delete file" and "Red" or nil,
        OnClick = function(menu) menu:Close(); notify("Dropdown preview", item[1]) end})
end
Tabs.Dropdown:Dropdown({Title = "Advanced dropdown example", Advanced = true, ButtonTitle = "Dropdown Example", Options = advancedOptions})
local group = Tabs.Group:Group()
group:Switch({Title = "Grouped switch", Value = true})
group:Checkbox({Title = "Grouped checkbox"})
group:Input({Title = "Grouped input", Placeholder = "Type here"})
group:Dropdown({Title = "Grouped dropdown", Options = {"One", "Two"}, Selected = "One"})
Tabs.Group:Space({Height = 12})
local secondGroup = Tabs.Group:Group()
secondGroup:Paragraph({Title = "Another group", Content = "Native grouped corners and separators."})
secondGroup:Button({Title = "Grouped button", OnClick = function() notify("Group", "Clicked") end})
local row = Tabs.HStack:HStack()
row:Button({Title = "Left", OnClick = function() notify("HStack", "Left") end})
row:Button({Title = "Right", OnClick = function() notify("HStack", "Right") end})
local mixed = Tabs.HStack:HStack()
mixed:Switch({Title = "Switch"})
mixed:Checkbox({Title = "Checkbox"})
local column = Tabs.VStack:VStack()
column:Paragraph({Title = "First in VStack"})
column:Paragraph({Title = "Second in VStack"})
local innerRow = column:HStack()
innerRow:Button({Title = "Nested left"})
innerRow:Button({Title = "Nested right"})
Tabs.Image:Image({Image = "rbxassetid://83586272272791", Height = 180})
Tabs.Image:Paragraph({Title = "Image", Content = "Image rendering, rounded masks and borders use the native v2 component."})
Tabs.Input:Input({Title = "Text input", Placeholder = "Type here", Value = "Cloud UI"})
Tabs.Input:Input({Title = "Empty input", Placeholder = "Enter a value"})
Tabs.Input:Input({Title = "Value callback", Placeholder = "Try typing", OnChange = function(value) print("Cloud UI input:", value) end})
Tabs.Keybind:Keybind({Title = "Press K", KeyCode = Enum.KeyCode.K, OnKeyCode = function() notify("Keybind", "K pressed") end})
Tabs.Keybind:Keybind({Title = "Toggle keybind", KeyCode = Enum.KeyCode.H, CanToggled = true, Enabled = true})
Tabs.Label:Label({Text = "Large label", TextSize = 24, Weight = "SemiBold", IsPadding = true})
Tabs.Label:Label({Text = "Regular label", IsPadding = true})
Tabs.Label:Label({Text = "Secondary label", TextColor = "SecondaryForeground", IsPadding = true})
Tabs.Label:Label({Text = "Accent label", TextColor = "Yellow", IsPadding = true})
Tabs.Paragraph:Paragraph({Title = "Paragraph", Content = "A standard content paragraph."})
Tabs.Paragraph:Paragraph({Title = "Icon paragraph", Content = "An icon, title and supporting content.", Icon = "solar:info-square-bold-duotone"})
Tabs.Paragraph:Paragraph({Title = "Title only"})
local progress = Tabs.Progress:Progress({Title = "Progress", Min = 0, Max = 100, Value = 35})
Tabs.Progress:Button({Title = "Advance progress", OnClick = function() progress:Set((progress.Value + 15) % 101) end})
Tabs.Progress:Progress({Title = "Yellow progress", Min = 0, Max = 100, Value = 70, AccentColor = "Yellow"})
Tabs.Slider:Slider({Title = "Default slider", Min = 0, Max = 100, Value = 40})
Tabs.Slider:Slider({Title = "Tooltip slider", Min = 0, Max = 100, Value = 50, IsTooltip = true})
Tabs.Slider:Slider({Title = "Decimal slider", Min = 0, Max = 1, Value = 0.5, Step = 0.01, IsLabel = true})
Tabs.Space:Label({Text = "Above a 12 px space", IsPadding = true})
Tabs.Space:Space({Height = 12})
Tabs.Space:Label({Text = "Between spaces", IsPadding = true})
Tabs.Space:Space({Height = 32})
Tabs.Space:Label({Text = "Below a 32 px space", IsPadding = true})
Tabs.Divider:Label({Text = "Before divider", IsPadding = true})
Tabs.Divider:Divider()
Tabs.Divider:Label({Text = "After divider", IsPadding = true})
Tabs.Switch:Switch({Title = "Default switch", Value = false})
Tabs.Switch:Switch({Title = "Enabled switch", Value = true})
Tabs.Switch:Switch({Title = "Yellow switch", Value = true, EnabledAccentColor = "Yellow"})
local cube = Instance.new("Part")
cube.Name = "CloudUIViewportCube"; cube.Anchored = true; cube.Size = Vector3.new(3, 3, 3); cube.Color = Color3.fromRGB(80, 160, 255)
Tabs.Viewport:Viewport({Object = cube, Height = 240, Interactive = true})
Tabs.Viewport:Paragraph({Title = "Interactive viewport", Content = "Drag and scroll to inspect the preview object."})

local Effects = Window:Section({Title = "WINDOW", Opened = true})
local Motion = Effects:Tab({Title = "Motion", Icon = "solar:square-transfer-horizontal-bold-duotone"})
Tabs.Motion = Motion
Motion:Label({Text = "Window motion", TextSize = 24, Weight = "SemiBold", IsPadding = true})
Motion:Paragraph({Title = "Minimize and restore", Content = "A small drop falls from the Island and grows into the window. Cards appear one by one. Hide is a simple fade-out."})
Motion:Button({Title = "Minimize window", Icon = "lucide:minus", OnClick = function() Window:Close() end})
Motion:Button({Title = "Toggle sidebar icon rail", Icon = "solar:panel-left-linear", OnClick = function() Window:ToggleSidebar() end})
Motion:Paragraph({Title = "Keep context in view", Content = "Dropdowns, color pickers and expanded Island make the window translucent while the focused surface stays clear."})
Motion:Button({Title = "Preview Island focus", OnClick = function() Window.WindowActivity:ShowAsBig() end})
local Notifications = Effects:Tab({Title = "Notification", Icon = "solar:info-square-bold-duotone"})
Notifications:Dropdown({Title = "Notification position", Values = {"down", "up"}, Value = "down", Callback = function(value) CloudUI:SetNotificationPosition(value) end})
Notifications:Button({Title = "Show notification", OnClick = function() notify("Cloud UI", "Native notification with timed dismissal.") end})
Notifications:Button({Title = "Notification with action", OnClick = function()
    CloudUI:Notify({Title = "Action notification", Content = "Choose Done to dismiss.", Duration = 8,
        Actions = {{Title = "Done", OnClick = function(notification) notification:Hide() end}}})
end})
local Island = Effects:Tab({Title = "Island", Icon = "solar:folder-2-bold-duotone"})
Island:Paragraph({Title = "Window activity", Content = "Click the compact Island to show or hide Cloud UI. Hold to reveal Show and Unload."})
Island:Button({Title = "Expand Island", OnClick = function() Window.WindowActivity:ShowAsBig() end})
Island:Button({Title = "Hide window", OnClick = function() Window:ToggleFromIsland() end})
local Dialogs = Effects:Tab({Title = "Dialog", Icon = "solar:info-square-bold-duotone"})
Dialogs:Button({Title = "Open confirmation", OnClick = function()
    Window:Dialog({Title = "Confirmation", Content = "Cancel restores the window without closing it.",
        Buttons = {{Title = "Cancel", Callback = function() end}, {Title = "Done", Variant = "Primary", Callback = function() end}}})
end})
Dialogs:Button({Title = "Close Window dialog", OnClick = function()
    Window:Dialog({Title = "Close Window", Content = "Close this window?", Buttons = {
        {Title = "Cancel", Callback = function() end},
        {Title = "Close Window", Variant = "Primary", Callback = function() Window:Destroy() end},
    }})
end})
Dialogs:Button({Title = "Advanced dialog", OnClick = function()
    local dialog = Window:AdvancedDialog({Title = "Advanced dialog", CanClose = true})
    dialog:Paragraph({Title = "Dialog controls", Content = "The window becomes translucent while this dialog stays clear."})
    dialog:Switch({Title = "Dialog switch", Value = true})
    dialog:Checkbox({Title = "Dialog checkbox"})
    dialog:Open()
end})
local Styles = Window:Section({Title = "Tab styles"})
local General = Styles:Tab({Title = "General", Icon = "lucide:house"})
General:Paragraph({Title = "Default", Content = "Plain icon with no icon background."})
local Colored = Styles:Tab({Title = "Colored icon", Icon = "lucide:house", IconColor = "Yellow", SelectedIconColor = "Yellow"})
Colored:Paragraph({Title = "Colored icon", Content = "Yellow before and after selection."})
local Accent = Styles:Tab({Title = "Colored background", Icon = "lucide:house", IconColor = "Yellow", SelectedIconColor = "Black", SelectedTitleColor = "Black", SelectedAccentColor = "Yellow"})
Accent:Paragraph({Title = "Colored background", Content = "Black text and icon on a yellow selected tab."})
Overview:Select()
CloudUI:Notify({Title = "Cloud UI ready", Content = "Your component playground is ready.", Duration = 4})
