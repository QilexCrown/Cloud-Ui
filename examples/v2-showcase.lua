-- Cloud UI window with native WindUI v2 controls and effects.
local CloudUI
local ok, result = pcall(function() return require("../src/Init") end)
if ok then CloudUI = result else
    CloudUI = assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/QilexCrown/Cloud-Ui/main/dist/main.lua")))()
end
local WindUI = CloudUI -- Compatibility for existing example runners.
local Window = CloudUI:CreateWindow({
    Title = "Cloud UI", Author = "Qilex", Folder = "CloudUIExample",
    Icon = "solar:folder-2-bold-duotone", Size = UDim2.fromOffset(680, 506), Radius = 22,
    Topbar = {Height = 44, ButtonsType = "Mac"},
})
Window:Tag({Title = "v" .. CloudUI.Version, Icon = "github", Color = Color3.fromHex("#1c1c1c"), Border = true})

local Overview = Window:Tab({Title = "Overview", Icon = "solar:home-2-bold-duotone"})
Overview:Paragraph({Title = "Cloud UI + v2 elements", Content = "Native v2 controls, animations and effects inside the Cloud UI window."})
Overview:Button({Title = "Show notification", Icon = "lucide:bell", OnClick = function()
    CloudUI:Notify({Title = "Cloud UI", Content = "Native v2 notification with actions and dismissal.", Duration = 6,
        Actions = {{Title = "Done", OnClick = function(notification) notification:Hide() end}}})
end})
local activity
Overview:Button({Title = "Show Island activity", Icon = "lucide:pill", OnClick = function()
    if activity then activity:Hide(true) end
    activity = CloudUI.Island:Activity({
        ID = "cloud-ui-showcase", SmallIcon = "lucide:cloud", SmallTitle = "Cloud UI",
        SmallRightTitle = "V2", OpenBigOnHold = true,
        BigLeft = {CloudUI.Island.Templates:Title({Title = "Cloud UI", Content = "Native v2 Island"})},
        BigRight = {CloudUI.Island.Templates:Buttons({Actions = {{Title = "Hide", OnClick = function()
            if activity then activity:Hide(true) end
        end}}})},
    })
end})
Overview:Button({Title = "Open dialog", Icon = "lucide:message-square", OnClick = function()
    Window:Dialog({Title = "Cloud UI dialog", Content = "The same v2 dialog powers the window close confirmation.",
        Buttons = {{Title = "Cancel", Callback = function() end}, {Title = "Done", Variant = "Primary", Callback = function() end}}})
end})
Overview:Button({Title = "Open advanced dialog", OnClick = function()
    local dialog = Window:AdvancedDialog({Title = "Advanced dialog", CanClose = true})
    dialog:Paragraph({Title = "Native dialog elements", Content = "Controls keep their v2 behavior inside dialogs."})
    dialog:Switch({Title = "Dialog switch", Value = true})
    dialog:Open()
end})

local Controls = Window:Tab({Title = "Controls", Icon = "solar:check-square-bold-duotone"})
Controls:Button({Title = "Button", Content = "Hover and press to see native effects.", OnClick = function()
    CloudUI:Notify({Title = "Button clicked", Duration = 3})
end})
Controls:Switch({Title = "Switch", Value = true})
Controls:Checkbox({Title = "Checkbox", Value = false})
Controls:Slider({Title = "Slider", Min = 0, Max = 100, Value = 40, IsTooltip = true})
local progress = Controls:Progress({Title = "Progress", Min = 0, Max = 100, Value = 35})
Controls:Button({Title = "Advance progress", OnClick = function() progress:Set((progress.Value + 15) % 101) end})

local Inputs = Window:Tab({Title = "Input", Icon = "solar:password-minimalistic-input-bold-duotone"})
Inputs:Input({Title = "Input", Placeholder = "Type here", Value = "Cloud UI"})
Inputs:Keybind({Title = "Keybind", KeyCode = Enum.KeyCode.K, OnKeyCode = function()
    CloudUI:Notify({Title = "K pressed", Duration = 2})
end})
Inputs:Dropdown({Title = "Dropdown", Options = {"First", "Second", "Third"}, Selected = "First"})
Inputs:Dropdown({Title = "Multiple selection", Options = {"Red", "Green", "Blue"}, IsMulti = true, Selected = {"Blue"}})
Inputs:Colorpicker({Title = "Colorpicker", Color = Color3.fromRGB(80, 160, 255), IsTransparent = true})

local Layout = Window:Tab({Title = "Layouts", Icon = "solar:widget-2-bold-duotone"})
Layout:Label({Text = "Label", Weight = "SemiBold", IsPadding = true})
Layout:Paragraph({Title = "Paragraph", Content = "Layouts use the original v2 grouping, padding and shape behavior."})
Layout:Divider({})
Layout:Space({Height = 12})
local group = Layout:Group({})
group:Switch({Title = "Grouped switch"})
group:Checkbox({Title = "Grouped checkbox"})
group:Input({Title = "Grouped input", Placeholder = "Type here"})
Layout:Space({Height = 12})
local row = Layout:HStack({})
row:Button({Title = "HStack left"})
row:Button({Title = "HStack right"})
local column = Layout:VStack({})
column:Paragraph({Title = "VStack first"})
column:Paragraph({Title = "VStack second"})

local Media = Window:Tab({Title = "Media & code", Icon = "solar:file-text-bold-duotone"})
Media:Image({Image = "rbxassetid://83586272272791", Height = 150})
Media:Code({Title = "Code", Code = 'local CloudUI = "Qilex"\nprint(CloudUI)', CanCopy = true})
local cube = Instance.new("Part")
cube.Name = "CloudUIViewportCube"
cube.Anchored = true
cube.Size = Vector3.new(3, 3, 3)
cube.Color = Color3.fromRGB(80, 160, 255)
Media:Viewport({Object = cube, Height = 180, Interactive = true})

local AccordionTab = Window:Tab({Title = "Accordion", Icon = "solar:hamburger-menu-bold-duotone"})
local accordion = AccordionTab:Accordion({Title = "Expandable controls", Content = "Click to expand or collapse.", Opened = true})
accordion:Paragraph({Title = "Inside the accordion", Content = "Native v2 expansion and collapse effects are preserved."})
accordion:Switch({Title = "Nested switch"})
accordion:Checkbox({Title = "Nested checkbox"})

local Styles = Window:Section({Title = "Tab styles"})
local General = Styles:Tab({Title = "General", Icon = "lucide:house"})
General:Paragraph({Title = "Default", Content = "Plain icon, no icon background."})
local Colored = Styles:Tab({Title = "Colored icon", Icon = "lucide:house", IconColor = "Yellow", SelectedIconColor = "Yellow"})
Colored:Paragraph({Title = "Colored", Content = "Yellow icon before and after selection."})
local Accent = Styles:Tab({Title = "Colored background", Icon = "lucide:house", IconColor = "Yellow",
    SelectedIconColor = "Black", SelectedTitleColor = "Black", SelectedAccentColor = "Yellow"})
Accent:Paragraph({Title = "Colored background", Content = "Black title and icon on a yellow selected tab."})
Overview:Select()
CloudUI:Notify({Title = "Cloud UI ready", Content = "V2 elements and dialogs loaded.", Duration = 4})
