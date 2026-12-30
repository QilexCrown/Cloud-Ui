-- Complete native-v2 construction and close/cancel integration smoke test.
-- Arguments: bundle source, optional report callback.
local source, report = ...
report = report or function(result) warn('[Cloud UI V2 test] '..result.name..': '..result.status..' '..(result.error or '')) end
local failures, UI, W = {}, nil, nil
local function check(name, callback)
    local ok, result = xpcall(callback, debug.traceback)
    report({name=name, status=ok and 'PASS' or 'FAIL', error=not ok and tostring(result) or nil})
    if not ok then table.insert(failures,name) end
    return ok and result or nil
end
check('Load runtime and create Cloud UI window', function()
    UI=assert(loadstring(source))()
    W=UI:CreateWindow({Title='Cloud UI - V2 integration test', Author='Qilex', User={Enabled=true,Anonymous=false}})
    assert(UI.V2 and UI.Island and W.V2Context)
    task.wait(0.8)
end)
if not W then return false end
local T=W:Tab({Title='All V2 elements',Icon='lucide:component'})
T:Select()
local function create(name,properties)
    return check(name,function() local object=T[name](T,properties or {});assert(object);return object end)
end
create('Button',{Title='Button',OnClick=function()end})
local checkbox=create('Checkbox',{Title='Checkbox',Value=false})
check('Checkbox Set',function() checkbox:Set(true);assert(checkbox.Value==true) end)
create('Code',{Title='Code',Code='local hello = "Cloud UI"\nprint(hello)'})
local picker=create('Colorpicker',{Title='Colorpicker',Color=Color3.fromRGB(80,160,255)})
check('Colorpicker focus and restore',function()
    picker:Open();task.wait(0.3)
    assert(picker.Opened and W.V2Context.FadeSurface.GroupTransparency > 0.70 and W.V2Context.FadeSurface.GroupTransparency < 0.85)
    picker:Close();task.wait(0.35)
    assert(not picker.Opened and W.V2Context.FadeSurface.GroupTransparency < 0.01)
end)
local dropdown=create('Dropdown',{Title='Dropdown',Options={'First','Second'},Selected='First'})
check('Dropdown focus and restore',function()
    local position=W.UIElements.Main.AbsolutePosition
    dropdown:Open();task.wait(0.3)
    assert(W.V2Context.FadeSurface.GroupTransparency > 0.70 and W.V2Context.FadeSurface.GroupTransparency < 0.85, 'Window must remain visible behind dropdown')
    assert((W.UIElements.Main.AbsolutePosition-position).Magnitude < 2, 'Focus fade must not move window')
    dropdown:Close();task.wait(0.35)
    assert(W.V2Context.FadeSurface.GroupTransparency < 0.01, 'Window must restore after dropdown')
end)
local group=create('Group',{})
check('Group nested controls',function() assert(group:Button({Title='Grouped button'}));assert(group:Switch({Title='Grouped switch'})) end)
local horizontal=create('HStack',{})
check('HStack nested controls',function() assert(horizontal:Button({Title='Left'}));assert(horizontal:Button({Title='Right'})) end)
local vertical=create('VStack',{})
check('VStack nested controls',function() assert(vertical:Paragraph({Title='Stacked paragraph'})) end)
create('Image',{Image='rbxassetid://83586272272791',Height=100})
local input=create('Input',{Title='Input',Value='hello',Placeholder='Type here'})
check('Input Set',function() input:Set('updated');assert(input.Value=='updated') end)
create('Keybind',{Title='Keybind',KeyCode=Enum.KeyCode.K})
local label=create('Label',{Text='Native v2 label'})
check('Label Set and Destroy',function() label:Set('Updated label');assert(label.Text=='Updated label');label:Destroy() end)
create('Paragraph',{Title='Paragraph',Content='All native animations and effects are retained.'})
local progress=create('Progress',{Title='Progress',Value=25,Min=0,Max=100})
check('Progress Set',function() progress:Set(60);assert(progress.Value==60) end)
create('Space',{Height=12})
create('Divider',{})
local switch=create('Switch',{Title='Switch',Value=false})
check('Switch Set',function() switch:Set(true);assert(switch.Value==true) end)
create('Slider',{Title='Slider',Value=40,Min=0,Max=100})
local part=Instance.new('Part');part.Anchored=true;part.Size=Vector3.new(3,3,3)
create('Viewport',{Object=part,Height=140,Interactive=true})
local accordion=create('Accordion',{Title='Accordion',Opened=true})
check('Accordion nested controls',function() assert(accordion:Paragraph({Title='Inside accordion'}));accordion:Close();accordion:Open() end)
check('Notification',function() assert(UI:Notify({Title='V2 notification',Content='Construction test',Duration=2})) end)
check('Island',function() assert(UI.Island:Activity({ID='cloud-v2-test',SmallTitle='Cloud UI V2',SmallIcon='lucide:check'})) end)
check('Rounded shadow and overlay',function()
    assert(W.UIElements.Main.Blur.Image=='', 'Legacy sliced shadow must be disabled')
    assert(W.UIElements.Main.V2WindowShadow:FindFirstChildOfClass('UICorner').CornerRadius.Offset==22)
    assert(W.UIElements.Main.V2WindowShadow:FindFirstChild('Shadow'))
    assert(W.V2Context.DarkeningFrame:FindFirstChildOfClass('UICorner').CornerRadius.Offset==22)
end)
check('Island hold focus and restore',function()
    W.WindowActivity:ShowAsBig();task.wait(0.3)
    assert(UI.Island.BigOpened and W.V2Context.FadeSurface.GroupTransparency>0.70)
    W.WindowActivity:HideBig();task.wait(0.3)
    assert(not UI.Island.BigOpened and W.V2Context.FadeSurface.GroupTransparency<0.01)
    assert(W.IslandActions[1].Title=='Unload' and W.IslandActions[2].Title=='Show')
end)
check('Window water drop reveal and fade hide',function()
    task.spawn(function() W.WindowActivity.OnClick() end)
    task.wait(0.07)
    local alpha=W.V2Context.FadeSurface.GroupTransparency
    assert(alpha>0 and alpha<1, 'Hide must fade')
    task.wait(0.3);assert(W.Closed)
    W.WindowActivity.OnClick();task.wait(0.05)
    assert(W.V2Context.WindowPhase=='drop' and W.V2Context.WindowDrop.Visible)
    local drop=W.V2Context.WindowDrop
    assert(drop.AbsolutePosition.Y>=0, 'Drop must start on screen')
    assert(drop.Parent~=W.V2Context.FadeSurface, 'Drop must render outside fading canvas')
    task.wait(0.15);assert(W.V2Context.WindowPhase=='expand')
    task.wait(1.8)
    assert(not W.Closed and not W.V2Context.WindowDrop.Visible and W.UIElements.Main.Visible)
    assert(W.V2Context.RevealedCards==W.V2Context.RevealCardCount)
    assert(UI.Island.DropMotion==nil, 'Island must keep original hold menu')
end)
check('Animated sidebar icon rail and profile',function()
    local sidebar=W.UIElements.SideBarContainer
    local profile=sidebar:FindFirstChild('SidebarUser')
    assert(profile and profile.Parent==sidebar and profile.Visible, 'Profile belongs inside sidebar')
    assert(math.abs(sidebar.AbsoluteSize.Y-(W.UIElements.Main.Main.AbsoluteSize.Y-W.Topbar.Height))<2, 'Sidebar must extend to window bottom')
    assert(profile.AbsolutePosition.Y+profile.AbsoluteSize.Y<=sidebar.AbsolutePosition.Y+sidebar.AbsoluteSize.Y, 'Profile must fit inside sidebar')
    local width=sidebar.AbsoluteSize.X
    W:SetSidebarCollapsed(true);task.wait(0.1)
    assert(sidebar.AbsoluteSize.X<width and sidebar.AbsoluteSize.X>60, 'Sidebar width must animate')
    task.wait(0.2)
    assert(W.SidebarCollapsed and not profile.Visible and math.abs(sidebar.AbsoluteSize.X-60)<2)
    assert(not T.UIElements.Main.Frame.TextLabel.Visible and T.UIElements.Icon.Visible, 'Collapsed tabs show icons only')
    T:Select();assert(T.Selected, 'Icon-only tabs remain selectable')
    W:SetSidebarCollapsed(false);task.wait(0.35)
    assert(not W.SidebarCollapsed and profile.Visible and T.UIElements.Main.Frame.TextLabel.Visible)
end)
check('Overlapping dropdown and Island focus',function()
    dropdown:Open();W.WindowActivity:ShowAsBig();task.wait(0.3)
    dropdown:Close();task.wait(0.3);assert(W.V2Context.FadeSurface.GroupTransparency>0.70)
    W.WindowActivity:HideBig();task.wait(0.3);assert(W.V2Context.FadeSurface.GroupTransparency<0.01)
end)

check('Dialog cancel flow',function()
    local canceled=false
    local dialog=W:Dialog({Title='Close Window',Content='Cancel test',Buttons={
        {Title='Cancel',Callback=function() canceled=true end},
        {Title='Close Window',Callback=function() error('Cancel must not close the window') end},
    }})
    task.wait(0.25)
    assert(dialog.Opened)
    local root=W.UIElements.Main
    local function checkCenter()
        local modal
        for _, child in W.V2Context.DarkeningFrame:GetChildren() do
            if child:IsA('GuiObject') and child.Visible then modal=child;break end
        end
        assert(modal, 'Dialog must have a visible modal')
        local center=root.AbsolutePosition+root.AbsoluteSize/2
        assert((modal.AbsolutePosition+modal.AbsoluteSize/2-center).Magnitude<2, 'Dialog must be centered on the window')
    end
    checkCenter()
    local position,size=root.Position,root.Size
    root.Position=position+UDim2.fromOffset(80,-40)
    task.wait(0.2);checkCenter()
    root.Size=UDim2.fromOffset(720,520)
    task.wait(0.2);checkCenter()
    root.Position,root.Size=position,size
    task.wait(0.2)
    dialog.Actions[1].OnClick(dialog)
    task.wait(0.25)
    assert(canceled and not dialog.Opened and not W.Destroyed)
end)
check('Advanced dialog',function()
    local dialog=W:AdvancedDialog({Title='Advanced dialog',CanClose=true})
    dialog:Paragraph({Title='Native v2 content'})
    dialog:Open();task.wait(0.25);dialog:Close()
end)
check('Dialog close window flow',function()
    local dialog=W:Dialog({Title='Close Window',Buttons={
        {Title='Cancel',Callback=function()end},
        {Title='Close Window',Callback=function() W:Destroy() end},
    }})
    assert(dialog.Actions[2].AccentColor=='Red', 'Close Window must be destructive red')
    task.wait(0.25);dialog.Actions[2].OnClick(dialog);task.wait(0.5)
    assert(W.Destroyed)
end)
report({name='SUMMARY',status=#failures==0 and 'PASS' or 'FAIL',failures=failures})
return #failures==0
