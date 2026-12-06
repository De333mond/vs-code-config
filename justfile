root := justfile_directory()

setup:
    bash "{{root}}/install.sh" --local

run:
    code --user-data-dir "{{justfile_directory()}}/.data" \
         --extensions-dir "{{justfile_directory()}}/.extensions" \
         --new-window {{ root }}


build-keybindings:
    npm run build
