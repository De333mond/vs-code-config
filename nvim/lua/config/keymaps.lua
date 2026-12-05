local vscode = require("vscode")

local mappings = {
    ["gd"] = "editor.action.revealDefinition",
    ["gr"] = "editor.action.referenceSearch.trigger",
    ["gI"] = "editor.action.goToImplementation",
    ["gy"] = "editor.action.goToTypeDefinition",
    ["K"] = "editor.action.showHover",

    ["]d"] = "editor.action.marker.next",
    ["[d"] = "editor.action.marker.prev",

    ["]D"] = "editor.action.marker.nextInFiles",
    ["[D"] = "editor.action.marker.prevInFiles",
}

for key, command in pairs(mappings) do
    vim.keymap.set("n", key, function()
        vscode.action(command)
    end, { silent = true })
end