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

install_link() {
    local source=$1 target=$2 backup
    if [[ -L "$target" && "$target" -ef "$source" ]]; then
        return
    fi
    if [[ -e "$target" || -L "$target" ]]; then
        backup=$(mktemp -d -- "${target}.backup.XXXXXX")
        mv -T -- "$target" "$backup/${target##*/}"
        printf 'Предыдущий конфиг сохранён: %s\n' "$backup/${target##*/}"
    fi
    create_link "$source" "$target"
}

link_config() {
    local profile=$1 link=$2

    if [[ "$link" == create_link ]]; then
        check_link "$root/config/settings.json" "$profile/settings.json"
        check_link "$root/config/keybindings.json" "$profile/keybindings.json"
        check_link "$root/nvim" "$nvim_config"
    fi

    mkdir -p -- "$profile" "$(dirname -- "$nvim_config")"
    "$link" "$root/config/settings.json" "$profile/settings.json"
    "$link" "$root/config/keybindings.json" "$profile/keybindings.json"
    "$link" "$root/nvim" "$nvim_config"
}

install_extensions() {
    local extension
    local -a extensions extension_args=()
    mapfile -t extensions < "$root/extensions.txt"
    for extension in "${extensions[@]}"; do
        [[ -n "$extension" ]] || continue
        extension_args+=(--install-extension "$extension")
    done
    code "$@" "${extension_args[@]}"
}

link_theme() {
    local extensions_dir=$1
    local source="$root/themes/astrodark" target="$extensions_dir/de333mond.astrodark"

    check_link "$source" "$target"
    mkdir -p -- "$extensions_dir"
    create_link "$source" "$target"
}

restore_layout() {
    python3 "$root/scripts/vscode-layout.py" restore "$1" "$root/config/ui-layout.json"
}

if [[ $# == 1 && ( "$1" == --local || "$1" == --run-local ) ]]; then
    root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
    export XDG_CONFIG_HOME="$root/.data/xdg-config"
    export XDG_DATA_HOME="$root/.data/xdg-data"
    export XDG_STATE_HOME="$root/.data/xdg-state"
    export XDG_CACHE_HOME="$root/.data/xdg-cache"
    unset VSCODE_IPC_HOOK_CLI

    code_args=(--user-data-dir "$root/.data" --extensions-dir "$root/.extensions")
    if [[ "$1" == --run-local ]]; then
        exec code "${code_args[@]}" --new-window
    fi

    nvim_config="$XDG_CONFIG_HOME/nvim-vscode"
    link_config "$root/.data/User" create_link
    mkdir -p -- "$XDG_DATA_HOME" "$XDG_STATE_HOME" "$XDG_CACHE_HOME" "$root/.extensions"
    link_theme "$root/.extensions"
    install_extensions "${code_args[@]}"
    restore_layout "$root/.data/User"
    exit 0
fi
[[ $# == 0 ]] || fail "Использование: bash install.sh"

config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
nvim_config="$config_home/nvim-vscode"

for command in git code nvim python3; do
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

extensions_dir="$HOME/.vscode/extensions"
if [[ -n "${VSCODE_PORTABLE:-}" ]]; then
    extensions_dir="$VSCODE_PORTABLE/extensions"
fi

link_theme "${VSCODE_EXTENSIONS:-$extensions_dir}"
link_config "$config_home/Code/User" install_link
install_extensions
restore_layout "$config_home/Code/User"

printf '\nКонфиг установлен в основной профиль VS Code. Запуск: code\n'
