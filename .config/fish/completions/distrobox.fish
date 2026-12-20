function __fish_distrobox_containers
    distrobox list --no-color 2>/dev/null | tail -n +2 | awk -F'|' '{print $2}' | tr -d ' '
end

complete -c distrobox -f
complete -c distrobox -n "__fish_use_subcommand" -a "create enter list rm stop upgrade generate-entry ephemeral assemble" -d "Distrobox command"
complete -c distrobox -n "__fish_seen_subcommand_from enter stop rm generate-entry ephemeral" -a "(__fish_distrobox_containers)" -d "Distrobox container"
complete -c distrobox-enter -f -a "(__fish_distrobox_containers)" -d "Distrobox container"
complete -c distrobox-stop -f -a "(__fish_distrobox_containers)" -d "Distrobox container"
complete -c distrobox-rm -f -a "(__fish_distrobox_containers)" -d "Distrobox container"
