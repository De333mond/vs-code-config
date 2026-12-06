# Конфигурация VS Code

Отдельный профиль VS Code для Linux с расширением VSCode Neovim, клавишами Which Key и настройками из этого репозитория.

## Установка

Понадобятся Bash, `curl`, Git, VS Code с командой `code` и актуальный Neovim (`nvim` в `PATH`). Для сборки парсеров Neovim на первом запуске нужны компилятор C и `tree-sitter` CLI.

```bash
curl -fsSL https://raw.githubusercontent.com/De333mond/vs-code-config/master/install.sh -o install-vscode-config.sh &&
    bash install-vscode-config.sh
```

Скрипт скачивает ветку `master` в `${XDG_DATA_HOME:-$HOME/.local/share}/vs-code-config`, подключает `settings.json` и `keybindings.json` к отдельному профилю и устанавливает расширения из `extensions.txt`. Существующие файлы на месте ссылок он сохраняет и сообщает о конфликте.

Для запуска используйте команду, которую напечатает скрипт. При стандартном расположении каталога она выглядит так:

```bash
code --user-data-dir "$HOME/.local/share/vs-code-config/.data" \
     --extensions-dir "$HOME/.local/share/vs-code-config/.extensions"
```

Расширение VSCode Neovim запускает системный `nvim` и читает конфиг из `${XDG_CONFIG_HOME:-$HOME/.config}/nvim-vscode`. Установщик создаёт там ссылку на каталог `nvim/` из репозитория. При первом запуске плагин-менеджер Neovim скачает плагины.

Для обновления закройте этот экземпляр VS Code и повторите команду установки. Скрипт обновит checkout через `git pull --ff-only` и установит расширения из актуального списка.

## Работа с локальным checkout

Если репозиторий уже клонирован, `just run` создаст ссылки и запустит профиль из этого checkout. Для установки расширений вручную используйте список `extensions.txt` и каталоги `.data` и `.extensions` этого checkout. Ссылка `nvim-vscode` в каталоге конфигурации может указывать на один checkout. Чтобы переключиться на другой, сначала уберите предыдущую ссылку.

Исходники клавиатурных привязок и меню Which Key находятся в `config/keybindings/`. После правок выполните `npm ci` при первой сборке и `just build-keybindings` для обновления JSON.
