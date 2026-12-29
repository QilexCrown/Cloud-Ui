-- Integration test: invoke this chunk with a published commit hash.
local revision = ... or "main"
local ok, err = xpcall(function()
    local UI = assert(loadstring(game:HttpGet(
        'https://raw.githubusercontent.com/QilexCrown/Cloud-Ui/' .. revision .. '/dist/main.lua'
    )))()
    local W = UI:CreateWindow({Title='Cloud UI - Tab styles', Icon='solar:folder-2-bold-duotone'})
    local normal = W:Tab({Title='General', Icon='lucide:house'})
    local colored = W:Tab({Title='Colored', Icon='lucide:house', IconColor='Yellow', SelectedIconColor='Yellow'})
    local background = W:Tab({Title='Colored background', Icon='lucide:house', IconColor='Yellow',
        SelectedIconColor='Black', SelectedTitleColor='Black', SelectedAccentColor='Yellow'})
    local locked = W:Tab({Title='Locked', Icon='lucide:lock', Locked=true})
    for _, tab in ipairs({normal, colored, background}) do
        assert(tab.UIElements.Icon.Parent == tab.UIElements.Main.Frame, 'Icon must have no background wrapper')
        tab:Paragraph({Title=tab.Title, Desc='WindUI v2 tab presentation in Cloud UI.'})
    end
    local yellow, black = Color3.fromHex('#FFCC00'), Color3.new(0,0,0)
    local function iconColor(tab)
        for _, child in tab.UIElements.Icon:GetDescendants() do
            if child:IsA('ImageLabel') then return child.ImageColor3 end
        end
        error('Tab icon did not render')
    end
    normal:Select(); task.wait(0.25)
    assert(normal.Selected and not colored.Selected and not background.Selected)
    assert(iconColor(normal) == UI.Creator.GetThemeProperty('Text', UI.Creator.Theme), 'Selected default icon must use bright foreground')
    assert(normal.UIElements.Main.Frame.TextLabel.TextTransparency == 0, 'Selected title must be fully visible')
    colored:Select(); task.wait(0.25)
    assert(iconColor(colored) == yellow, 'Named icon color while selected')
    assert(not normal.Selected and colored.ContainerFrame.Visible)
    background:Select(); task.wait(0.25)
    assert(background.UIElements.Main.ImageColor3 == yellow, 'Selected accent color')
    assert(background.UIElements.Main.ImageTransparency == 0, 'Selected background must be opaque')
    assert(background.UIElements.Main.Frame.TextLabel.TextColor3 == black, 'Selected title color')
    assert(iconColor(background) == black, 'Selected icon color')
    normal:Select(); task.wait(0.25)
    assert(iconColor(background) == yellow, 'Unselected icon color must restore')
    assert(background.UIElements.Main.ImageTransparency == 1, 'Unselected background must restore')
    assert(iconColor(colored) == yellow, 'Colored icon while unselected')
    locked:Select(); task.wait(0.25)
    assert(normal.Selected and not locked.Selected, 'Locked tab must not select')
    UI:SetTheme('Light'); task.wait(0.25)
    background:Select(); task.wait(0.25)
    assert(background.UIElements.Main.ImageColor3 == yellow and iconColor(background) == black, 'Named colors after theme change')
    UI:SetTheme('Dark'); task.wait(0.25)
    normal:Select()
    warn('[Cloud UI tabs] PASS default, colored, colored background, deselection, locked tab, theme change')
    UI:Notify({Title='Tab styles test passed', Content='Default, colored and colored-background tabs verified.', Duration=10})
end, debug.traceback)
if not ok then warn('[Cloud UI tabs] FAIL ' .. tostring(err)) end
