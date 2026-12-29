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
    W=UI:CreateWindow({Title='Cloud UI - V2 integration test', Author='Qilex'})
    assert(UI.V2 and UI.Island and W.V2Context)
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
create('Colorpicker',{Title='Colorpicker',Color=Color3.fromRGB(80,160,255)})
create('Dropdown',{Title='Dropdown',Options={'First','Second'},Selected='First'})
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
check('Dialog cancel flow',function()
    local canceled=false
    local dialog=W:Dialog({Title='Close Window',Content='Cancel test',Buttons={
        {Title='Cancel',Callback=function() canceled=true end},
        {Title='Close Window',Callback=function() error('Cancel must not close the window') end},
    }})
    task.wait(0.25)
    assert(dialog.Opened)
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
    task.wait(0.25);dialog.Actions[2].OnClick(dialog);task.wait(0.5)
    assert(W.Destroyed)
end)
report({name='SUMMARY',status=#failures==0 and 'PASS' or 'FAIL',failures=failures})
return #failures==0
