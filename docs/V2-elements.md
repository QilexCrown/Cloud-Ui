# Cloud UI v2 elements

Cloud UI keeps its window, sidebar, toolbar and tab API. Element creation now
uses the pinned WindUI v2 source, including its original animations and effects.

```lua
local Window = CloudUI:CreateWindow({
    Title = "Cloud UI",
    Author = "Qilex",
    Radius = 22,
    -- Optional native v2 render variants:
    IsFlat = false,
    IsRefraction = false,
})
local Tab = Window:Tab({Title = "General", Icon = "lucide:house"})
Tab:Switch({Title = "Enabled", Value = true, OnSwitch = function(value) print(value) end})
Tab:Checkbox({Title = "Checked", Value = false, OnToggle = function(value) print(value) end})
Tab:Dropdown({Title = "Choice", Options = {"One", "Two"}, Selected = "One"})
Tab:Progress({Title = "Progress", Min = 0, Max = 100, Value = 40})
```

Native methods: `Button`, `Checkbox`, `Code`, `Colorpicker`, `Dropdown`, `Group`,
`HStack`, `VStack`, `Image`, `Input`, `Keybind`, `Label`, `Paragraph`, `Progress`,
`Space`, `Divider`, `Switch`, `Viewport`, `Accordion`, `Slider`, `ButtonGroup`.
Group and stack contents use the native v2 methods and shape/layout behavior.

Legacy aliases remain available: `Toggle` maps to `Switch`, `ProgressBar` maps
to `Progress`, and legacy `Callback`, `Desc`, dropdown `Values`/`Multi`, and
slider `{Min, Max, Default}` value tables are translated at the boundary.
These aliases do not add v1-only features absent from the corresponding v2
control; for example, the native v2 progress control uses a numeric value.

## Notifications, Island and dialogs

```lua
CloudUI:Notify({Title = "Saved", Content = "Settings updated.", Duration = 4})
CloudUI.Island:Activity({ID = "status", SmallTitle = "Cloud UI", SmallIcon = "lucide:cloud"})

Window:Dialog({
    Title = "Close Window",
    Content = "Close this window?",
    Buttons = {
        {Title = "Cancel", Callback = function() end},
        {Title = "Close Window", Variant = "Primary", Callback = function() Window:Destroy() end},
    },
})
```

`Window:Dialog` opens immediately, preserving Cloud UI's existing API. Legacy
`Buttons` close the dialog before their callbacks execute. Native `Actions`
are also accepted and retain v2's explicit close behavior. The titlebar close
button uses this same v2 dialog, so Cancel leaves the window open and Close
Window destroys it. `Window:AdvancedDialog` supports native element content;
call `dialog:Open()` after adding controls.

## Window focus, motion and Island

Opening a dropdown, color picker, dialog or expanded Island sets the window
surface to 75% transparency. The focused surface remains opaque in a separate
rounded overlay, and the window restores when focus closes. The window stays
visible through this effect. Minimize fades out. Restore drops a visible circle below the Island, expands
it into the window, and reveals cards at 0.05-second intervals. The original
Island hold menu remains unchanged.

Each window has a compact Island activity. Clicking it toggles the window;
holding it opens Show and Unload actions. Close Window confirmation actions are
red. The window shadow uses a native rounded `UIShadow` rather than a clipped
nine-slice image.

The example is a component playground with a live preview, navigation shortcuts,
categorized interaction/layout/display samples, dedicated Image, Viewport and
Code pages, nested accordions, and a Motion page. Sidebar collapse animates
to an icon rail and hides the profile; expansion restores the profile in the
sidebar footer. The toolbar uses the normal-weight Solar sidebar icon.

The full showcase is `main.client.lua`; the previous example is retained in
`examples/legacy.client.lua`. `examples/v2-showcase.lua` is the standalone copy.

## Build and verification

Run `python build/build-v2.py` after editing the adapter or vendored sources.
It regenerates the source runtime and updates the shipped bundle without
fetching upstream files. Source revision and license details are recorded in
`THIRD_PARTY_NOTICES.md`.

`tests/V2Elements.lua` exercises every control, nested groups/stacks, setters,
notification, Island, advanced dialog and the close/cancel flows in Roblox.
The test accepts bundle source and an optional result callback. For local
Potassium testing, `python build/test-server.py` binds a temporary receiver
to `127.0.0.1:8643`; stop it after testing. It serves only the bundle, showcase
and integration test, and writes test results to `.v2-runtime-results.jsonl`.

## Notification position

Notifications default to the bottom-right with the original 129px bottom gap. Use
`CloudUI:SetNotificationPosition("up")` for top-right, or
`CloudUI:SetNotificationPosition("down")` for bottom-right. Existing notifications
move with the stack. `SetNotificationLower(true/false)` remains supported.

## Key system

`CloudUI:KeySystem({Title = "Cloud UI", Body = "password:1234",
OnKey = function(key) return key == "1234" end})` uses the native v2 key
panel and animations. It closes after `OnKey` accepts a key. `Desc` and
`Description` also map to `Body`. The returned panel supports `Submit(key)`,
`Close()`, and `Closed`. Both showcase examples wait for the preview password
`1234` before creating their windows; closing the prompt cancels the example.

The key panel defaults to a white Continue button with dark text and a white
`solar:cloud-bold` icon. `GetKey` accepts a link string to copy or a callback;
providing it shows a Get Key button. Enable `ShowDetails = true` for the split
layout with current game, executor, and verification details. The example's
Get Key button copies the preview password.

`PreviewImage` accepts a Roblox image URI or an image URL and displays it
in the rounded native image component. The split layout preserves the native
key input dimensions, uses the native glass button surface for the game card,
and shows game/executor metadata with icons. Status is amber while awaiting
a key, red after rejection, and green after acceptance. The compact showcase omits the optional image.

The split key panel defaults to 540 x 345. Continue and Get Key sit beside
the native input in the bottom row. Typing reveals a small glass clear button
inside the input; clearing keeps keyboard focus in the field. The game card
uses one rounded glass surface with a fine border.
