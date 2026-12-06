root := justfile_directory()

run: link-config
    code --user-data-dir "{{root}}/.data" \
         --extensions-dir "{{root}}/.extensions"

link-config:
    bash "{{root}}/install.sh" --link-local

build-keybindings:
    npm run build
