# ~/.config/fish/config.fish

# Aliases
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias ff 'fastfetch'
alias update 'sudo pacman -Syu'
alias off 'shutdown now'
alias cache 'sudo pacman -Scc'
alias storage='df -h /'
alias blue 'pkill gammastep'
alias red 'gammastep'
alias thispc 'cat /sys/devices/virtual/dmi/id/product_name'
alias pape 'pkill hyprpaper; nohup hyprpaper >/dev/null 2>&1 &'
alias p 'yazi'
alias unlockhdd='sudo cryptsetup open /dev/disk/by-uuid/01170fe6-3056-4d54-b74a-7e07ce29039f mydrive && sudo mount /home/mario/MyDrive'

alias reway 'pkill -x waybar; sleep 0.3; hyprctl dispatch "hl.dsp.exec_cmd(\"waybar\")"'

function repaste
    pkill -fx 'wl-paste --type (text|image) --watch cliphist store'
    for type in text image
        wl-paste --type $type --watch cliphist store &
        disown $last_pid
    end
end

function wallup
    pkill hyprpaper
    hyprpaper & disown
end

set fish_greeting

# Yazi wrapper: preserve directory on exit
function p
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    command yazi $argv --cwd-file="$tmp"

    if read -z cwd < "$tmp"
        if test -d "$cwd"; and test "$cwd" != "$PWD"
            builtin cd -- "$cwd"
        end
    end

    command rm -f -- "$tmp"
end

# Automatically start Yazi in new terminals
if status is-interactive; and not set -q AUTO_YAZI_ACTIVE
    set -gx AUTO_YAZI_ACTIVE 1
    p
    set -e AUTO_YAZI_ACTIVE
end
