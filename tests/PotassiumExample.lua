-- Run the real example against one revision, preserving its original tag.
local revision = ... or "main"
local base = "https://raw.githubusercontent.com/QilexCrown/Cloud-Ui/" .. revision .. "/"
local ok, err = xpcall(function()
    local source = game:HttpGet(base .. 'main.client.lua')
    local bundleUrl = 'https://raw.githubusercontent.com/QilexCrown/Cloud-Ui/main/dist/main.lua'
    local first, last = source:find(bundleUrl, 1, true)
    assert(first, 'Missing Cloud UI bundle loader')
    source = source:sub(1, first - 1) .. base .. 'dist/main.lua' .. source:sub(last + 1)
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
assert(count == 1, 'Expected only the original version tag; no reference tags')
assert(topbar.Center.AnchorPoint.X == 1, 'Tag holder must anchor to right edge')
warn('[Cloud UI tag placement] PASS: original version tag only, aligned right')
WindUI:Notify({Title='Tag placement test passed',Content='Original version tag only, aligned right. No added screenshot tags.',Duration=8})
]]
    local chunk, compileError = loadstring(source)
    assert(chunk, compileError)
    chunk()
end, debug.traceback)
if not ok then warn('[Cloud UI tag placement] FAIL ' .. tostring(err)) end
