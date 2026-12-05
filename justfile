root := justfile_directory()

run:
    code --user-data-dir "{{root}}/.data" \
         --extensions-dir "{{root}}/.extensions"

build-keybindings:
    npm run build
