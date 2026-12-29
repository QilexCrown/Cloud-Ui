local Bridge = require("../v2/Bridge")
local elements = {}
for _, name in ipairs(Bridge.Names) do elements[name] = true end
elements.Toggle, elements.ProgressBar, elements.Section = true, true, true
return {Elements = elements, Load = Bridge.Load}
