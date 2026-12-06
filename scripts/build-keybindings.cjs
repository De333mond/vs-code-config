const fs = require("node:fs");
const path = require("node:path");
const { isMap, parseDocument } = require("yaml");

const root = path.resolve(__dirname, "..");
const directory = path.join(root, "config", "keybindings");

const disabledFile = "disabled.yaml";
const files = ["", "views"].flatMap(folder =>
    fs.readdirSync(path.join(directory, folder), { withFileTypes: true })
        .filter(entry => !entry.isDirectory())
        .map(entry => entry.name)
        .filter(file => file !== disabledFile && /\.ya?ml$/.test(file))
        .map(file => ({ file, relativePath: path.join(folder, file) }))
).sort((a, b) => a.file.localeCompare(b.file))
    .map(entry => entry.relativePath);

if (fs.existsSync(path.join(directory, disabledFile))) {
    files.unshift(disabledFile);
}

const bindings = files.flatMap(file => {
    const document = parseDocument(
        fs.readFileSync(path.join(directory, file), "utf8"),
        { stringKeys: true }
    );

    const [error] = document.errors;
    if (error) {
        throw new Error(`Invalid keybindings in ${file}: ${error.message}`);
    }

    if (document.contents === null) {
        return [];
    }

    if (!isMap(document.contents)) {
        throw new Error(`Invalid keybindings in ${file}: expected a YAML mapping`);
    }

    const content = document.toJS();
    return document.contents.items.flatMap(({ key: { value: key } }) => {
        const value = content[key];
        const entries = Array.isArray(value) ? value : [value];

        return entries.map(entry => {
            const binding = typeof entry === "string" ? { command: entry } : entry;
            if (typeof binding?.command !== "string" || !binding.command.trim()) {
                throw new Error(`Invalid keybindings in ${file} for "${key}": expected a command`);
            }

            const { command, when, args } = binding;
            return { key, command, when, args };
        });
    });
});

fs.writeFileSync(
    path.join(root, "config", "keybindings.json"),
    JSON.stringify(bindings, null, 4) + "\n"
);

console.log(`Built ${bindings.length} bindings from ${files.length} files`);
