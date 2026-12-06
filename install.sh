#!/usr/bin/env bash
set -euo pipefail

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

check_link() {
    local source=$1 target=$2
    if [[ -e "$target" || -L "$target" ]]; then
        [[ -L "$target" && "$target" -ef "$source" ]] ||
            fail "Путь уже занят: $target"
    fi
}

create_link() {
    local source=$1 target=$2
    if [[ ! -L "$target" ]]; then
        ln -sT -- "$source" "$target"
    fi
}

link_config() {
    local profile="$root/.data/User"
    local nvim_config="${XDG_CONFIG_HOME:-$HOME/.config}/nvim-vscode"

    check_link "$root/config/settings.json" "$profile/settings.json"
    check_link "$root/config/keybindings.json" "$profile/keybindings.json"
    check_link "$root/nvim" "$nvim_config"

    mkdir -p -- "$profile" "$(dirname -- "$nvim_config")"
    create_link "$root/config/settings.json" "$profile/settings.json"
    create_link "$root/config/keybindings.json" "$profile/keybindings.json"
    create_link "$root/nvim" "$nvim_config"
}

if [[ "${1:-}" == "--link-local" && $# == 1 ]]; then
    root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
    link_config
    exit 0
fi
[[ $# == 0 ]] || fail "Использование: bash install.sh"

for command in git code nvim; do
    command -v "$command" >/dev/null || fail "Команда $command отсутствует в PATH."
done

repo=https://github.com/De333mond/vs-code-config.git
root="${XDG_DATA_HOME:-$HOME/.local/share}/vs-code-config"
if [[ -e "$root" || -L "$root" ]]; then
    [[ -d "$root/.git" && "$(git -C "$root" config --local --get remote.origin.url)" == "$repo" &&
        "$(git -C "$root" branch --show-current)" == master ]] ||
        fail "Путь уже занят: $root"
    git -C "$root" pull --ff-only origin master
else
    git clone --branch master -- "$repo" "$root"
fi
root=$(cd -- "$root" && pwd -P)

link_config
mapfile -t extensions < "$root/extensions.txt"
extension_args=()
for extension in "${extensions[@]}"; do
    [[ -n "$extension" ]] || continue
    extension_args+=(--install-extension "$extension")
done
code --user-data-dir "$root/.data" --extensions-dir "$root/.extensions" "${extension_args[@]}"

printf '\nЗапуск VS Code:\ncode --user-data-dir %q --extensions-dir %q\n' \
    "$root/.data" "$root/.extensions"
