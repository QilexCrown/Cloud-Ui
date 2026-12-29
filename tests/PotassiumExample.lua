-- Full Cloud UI example plus tag placement checks.
local ok, err = xpcall(function()
    local source = game:HttpGet('https://raw.githubusercontent.com/QilexCrown/Cloud-Ui/main/main.client.lua')
    source = source .. [[
task.wait(2)
assert(Window.Title == 'Cloud UI' and Window.Author == 'Qilex', 'Example identity')
assert(Window.NewElements == true, 'Example element style')
local topbar = Window.UIElements.Main.Main.Topbar
local holder = topbar.Center.Holder
assert(holder.UIListLayout.HorizontalAlignment == Enum.HorizontalAlignment.Right, 'Tag alignment')
local count = 0
for _, child in holder:GetChildren() do
    if child:IsA('GuiObject') then
        count = count + 1
        assert(child.AbsolutePosition.X >= topbar.Navigation.AbsolutePosition.X + topbar.Navigation.AbsoluteSize.X - 1, 'Tag overlaps navigation')
        assert(child.AbsolutePosition.X + child.AbsoluteSize.X <= topbar.AbsolutePosition.X + topbar.AbsoluteSize.X + 1, 'Tag outside window')
    end
end
assert(count == 1, 'Expected the original version tag')
warn('[Cloud UI example] PASS identity, new elements, original right-aligned version tag')
WindUI:Notify({Title='Example test passed',Content='Cloud UI, Qilex, new elements and right-aligned tags verified.',Duration=8})
]]
    local chunk, compileError = loadstring(source)
    assert(chunk, compileError)
    chunk()
end, debug.traceback)
if not ok then warn('[Cloud UI example] FAIL ' .. tostring(err)) end
