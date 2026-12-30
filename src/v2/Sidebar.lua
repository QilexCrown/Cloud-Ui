local Sidebar = {}

function Sidebar.Attach(window, library)
    local creator = library.Creator
    local TweenService = game:GetService("TweenService")
    local sidebar = window.UIElements.SideBarContainer
    local scroll = window.UIElements.SideBar
    local header = window.UIElements.SidebarHeader
    local panel = window.UIElements.MainBar
    local expandedWidth, railWidth = window.SideBarWidth, 60
    local serial, collapsed = 0, false
    local sections, tabSizes, iconPositions = {}, {}, {}
    local profile
    for _, child in window.UIElements.Main.Main:GetChildren() do
        if child:IsA("TextButton") and child:FindFirstChild("UserIcon") then profile = child; break end
    end
    if profile then
        profile.Name = "SidebarUser"
        profile.Parent = sidebar
        profile.ClipsDescendants = true
    end
    sidebar.ClipsDescendants = true
    local width = Instance.new("NumberValue")
    width.Name, width.Value, width.Parent = "SidebarWidthMotion", expandedWidth, sidebar
    local function layout()
        local value = width.Value
        window.SideBarWidth = value
        sidebar.Size = UDim2.new(0, value, 1, -window.Topbar.Height)
        panel.Size = UDim2.new(1, -value, 1, -window.Topbar.Height)
        local footer = window.User.Enabled and not collapsed and 62 or 0
        scroll.AnchorPoint, scroll.Position = Vector2.new(0, 0), UDim2.fromOffset(0, 58)
        scroll.Size = UDim2.new(1, 0, 1, -58 - footer)
        sidebar.Content.AnchorPoint, sidebar.Content.Position = Vector2.new(0, 0), UDim2.fromOffset(0, 58)
        sidebar.Content.Size = scroll.Size
        if profile then
            profile.AnchorPoint = Vector2.new(0, 1)
            profile.Size = UDim2.new(1, -window.UIPadding, 0, 52)
            profile.ZIndex = 5
            profile.Position = UDim2.new(0, window.UIPadding / 2, 1, -window.UIPadding / 2)
            profile.Visible = window.User.Enabled and not collapsed
        end
    end
    creator.AddSignal(width.Changed, layout)
    local function applyTab(tab, animate)
        local main = tab.UIElements.Main
        local frame, label = main.Frame, main.Frame.TextLabel
        tabSizes[tab] = tabSizes[tab] or main.Size
        main.ClipsDescendants = true
        frame.UIListLayout.HorizontalAlignment = collapsed and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Left
        frame.UIListLayout.Padding = UDim.new(0, collapsed and 0 or 10)
        main.Size = collapsed and UDim2.new(1, 0, 0, 36) or tabSizes[tab]
        if collapsed then
            if animate then
                creator.Tween(label, 0.1, {TextTransparency = 1}):Play()
                local token = serial
                task.delay(0.11, function() if token == serial and collapsed and label.Parent then label.Visible = false end end)
            else label.Visible = false end
        else
            label.Visible = true
            tab:ApplyStyle(tab.Selected, true)
            if animate then
                local alpha = label.TextTransparency
                label.TextTransparency = 1
                creator.Tween(label, 0.15, {TextTransparency = alpha}):Play()
            end
        end
    end
    local function resizeSection(frame)
        if collapsed and frame.Parent then
            local size = UDim2.new(1, 0, 0, frame.Content.AbsoluteSize.Y)
            if frame.Size ~= size then frame.Size = size end
        end
    end
    local function scanSections()
        for _, frame in scroll.Frame:GetChildren() do
            if frame:IsA("Frame") and frame:FindFirstChild("Content") and frame:FindFirstChild("TextButton") then
                if not sections[frame] then
                    sections[frame] = {Size = frame.Size, Position = frame.Content.Position}
                    creator.AddSignal(frame:GetPropertyChangedSignal("Size"), function() resizeSection(frame) end)
                    creator.AddSignal(frame.Content:GetPropertyChangedSignal("AbsoluteSize"), function() resizeSection(frame) end)
                end
                if collapsed then
                    frame.TextButton.Visible = false
                    frame.Content.Position = UDim2.fromOffset(0, 0)
                    resizeSection(frame)
                else
                    frame.TextButton.Visible = true
                    frame.Content.Position = sections[frame].Position
                end
            end
        end
    end
    creator.AddSignal(scroll.Frame.ChildAdded, function() task.defer(scanSections) end)
    local newTab = window.TabModule.New
    window.TabModule.New = function(config, scale)
        local tab = newTab(config, scale)
        applyTab(tab, false)
        return tab
    end
    function window:SetSidebarCollapsed(value)
        value = value == true
        if value == collapsed then return self end
        serial = serial + 1
        if value then
            for frame, state in pairs(sections) do if frame.Parent then state.Size = frame.Size end end
        end
        collapsed, self.SidebarCollapsed = value, value
        if header then
            header.Title.Visible = not collapsed
            for _, child in header:GetChildren() do
                if child:IsA("GuiObject") and child.Name ~= "Title" then
                    iconPositions[child] = iconPositions[child] or {child.Position, child.AnchorPoint}
                    child.Position = collapsed and UDim2.fromScale(0.5, 0.5) or iconPositions[child][1]
                    child.AnchorPoint = collapsed and Vector2.new(0.5, 0.5) or iconPositions[child][2]
                end
            end
        end
        if sidebar:FindFirstChild("Search") then sidebar.Search.Visible = not collapsed end
        for _, tab in pairs(self.TabModule.Tabs) do applyTab(tab, true) end
        scanSections()
        if not collapsed then
            for frame, state in pairs(sections) do if frame.Parent then frame.Size = state.Size end end
        end
        TweenService:Create(width, TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
            {Value = collapsed and railWidth or expandedWidth}):Play()
        layout()
        return self
    end
    function window:ToggleSidebar() return self:SetSidebarCollapsed(not collapsed) end
    function window.User:Enable() self.Enabled = true; layout(); return self end
    function window.User:Disable() self.Enabled = false; layout(); return self end
    creator.Tween(sidebar, 0, {Size = UDim2.new(0, expandedWidth, 1, -window.Topbar.Height)}):Play()
    window.SidebarCollapsed = false
    scanSections()
    layout()
end

return Sidebar
