root := justfile_directory()

setup:
    bash "{{root}}/install.sh" --local

run:
    bash "{{root}}/install.sh" --run-local

build-keybindings:
    npm run build
