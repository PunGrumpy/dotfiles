function update --description "Update system packages and developer tooling"
    argparse discover -- $argv; or return 1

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

    type -q fisher; and fisher update

    if type -q bun
        bun update -g --latest
        # --discover also installs every skill a picked-subset source added, so it waits for a flag.
        if set -q _flag_discover
            bunx skills update -g --discover
        else
            bunx skills update -g
        end
    end
end
