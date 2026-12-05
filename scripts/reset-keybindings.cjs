const fs = require("node:fs");
const path = require("node:path");
const { parse } = require("jsonc-parser");
const { stringify } = require("yaml");

const config = path.resolve(__dirname, "..", "config");

const defaults = parse(
    fs.readFileSync(path.join(config, "default-keybindings.json"), "utf8")
);

const disabled = new Map();
for (const { key, command, ...properties } of defaults) {
    if (command.startsWith("-")) {
        continue;
    }

    const removal = `-${command}`;
    const binding = Object.keys(properties).length
        ? { command: removal, ...properties }
        : removal;
    const entries = disabled.get(key) ?? [];
    entries.push(binding);
    disabled.set(key, entries);
}

for (const [key, entries] of disabled) {
    if (entries.length === 1) {
        disabled.set(key, entries[0]);
    }
}

fs.writeFileSync(
    path.join(config, "keybindings", "disabled.yaml"),
    stringify(disabled, { lineWidth: 0 })
);

require("./build-keybindings.cjs");
