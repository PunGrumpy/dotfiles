function update --description "Update system packages and developer tooling"
    argparse discover -- $argv; or return 1

    # Before brew: fisher 4 deletes every plugin when brew has removed the fish it runs in.
    type -q fisher; and fisher update

    if type -q apt
        sudo -v; or return 1
        sudo apt update -y
        sudo apt full-upgrade -y
        sudo apt autoremove --purge -y
        sudo apt autoclean -y
    end

    if type -q brew
        sudo -v; or return 1
        brew update; and brew upgrade; and brew cleanup
    end

    type -q mise; and mise upgrade --bump

    type -q pipx; and pipx upgrade-all

    if type -q bun
        bun update -g --latest
        # --discover also installs every skill a picked-subset source added, so it waits for a flag.
        set -l update_skills bunx skills update -g
        set -q _flag_discover; and set -a update_skills --discover

        if isatty stdin
            $update_skills
        else
            # Without a terminal the CLI keeps skills deleted upstream, so `yes | update` answers here.
            set -l deleted ($update_skills -y --json | jq -r '.[]
                | select(.reason == "Deleted upstream" and (.source | test("PunGrumpy/agents"; "i") | not)).name')
            if set -q deleted[1]
                read -l -P "Remove $deleted? [y/N] " reply
                string match -qi 'y*' -- $reply; and bunx skills remove $deleted -g -y </dev/null
            end
        end
    end
end
