const fs = require("node:fs");
const path = require("node:path");
const { applyEdits, findNodeAtLocation, getNodeValue, modify, parseTree } = require("jsonc-parser");
const { parseDocument } = require("yaml");

const config = path.resolve(__dirname, "..", "config");
const directory = path.join(config, "keybindings", "whichkey");

function buildBindings(entries, location, bindingLocations = new Map()) {
    if (!Array.isArray(entries)) {
        throw new Error(`Invalid Which Key bindings in ${location}: expected a list`);
    }

    return entries.map((entry, index) => {
        const entryLocation = `${location} [${index + 1}]`;
        if (typeof entry?.key !== "string" || !entry.key.trim()) {
            throw new Error(`Invalid Which Key binding in ${entryLocation}: expected a key`);
        }

        const { key, name, bindings, command, args } = entry;
        const bindingLocation = `${entryLocation} > ${JSON.stringify(key)}`;
        if (typeof name !== "string" || !name.trim()) {
            throw new Error(`Invalid Which Key binding in ${bindingLocation}: expected a name`);
        }
        if (bindingLocations.has(key)) {
            throw new Error(`Duplicate Which Key key ${JSON.stringify(key)} in ${entryLocation} and ${bindingLocations.get(key)}`);
        }
        bindingLocations.set(key, entryLocation);

        if ((command === undefined) === (bindings === undefined)) {
            throw new Error(`Invalid Which Key binding in ${bindingLocation}: expected exactly one of command or bindings`);
        }
        if (bindings !== undefined) {
            if (args !== undefined) {
                throw new Error(`Invalid Which Key binding in ${bindingLocation}: args requires a command`);
            }
            return { key, name, type: "bindings", bindings: buildBindings(bindings, bindingLocation) };
        }
        if (typeof command !== "string" || !command.trim()) {
            throw new Error(`Invalid Which Key binding in ${bindingLocation}: expected a command`);
        }
        return { key, name, type: "command", command, args };
    });
}

const files = fs.readdirSync(directory, { withFileTypes: true })
    .filter(entry => entry.isFile() && /\.ya?ml$/.test(entry.name))
    .map(entry => entry.name)
    .sort();

const rootLocations = new Map();
const bindings = files.flatMap(file => {
    const document = parseDocument(
        fs.readFileSync(path.join(directory, file), "utf8"),
        { stringKeys: true }
    );

    const [error] = document.errors;
    if (error) {
        throw new Error(`Invalid Which Key binding in ${file}: ${error.message}`);
    }

    return buildBindings(document.toJS(), file, rootLocations);
});

const settingsPath = path.join(config, "settings.json");
const settings = fs.readFileSync(settingsPath, "utf8");
const errors = [];
const tree = parseTree(settings, errors, { allowTrailingComma: true });
if (errors.length || tree?.type !== "object") {
    throw new Error("Invalid config/settings.json: expected a JSONC object");
}

const setting = ["whichkey.bindings"];
const current = findNodeAtLocation(tree, setting);
if (!current || JSON.stringify(getNodeValue(current)) !== JSON.stringify(bindings)) {
    const edits = modify(settings, setting, bindings, {
        formattingOptions: { insertSpaces: true, tabSize: 4, eol: settings.includes("\r\n") ? "\r\n" : "\n" }
    });
    fs.writeFileSync(settingsPath, applyEdits(settings, edits));
}

console.log(`Built ${bindings.length} Which Key bindings from ${files.length} files`);
