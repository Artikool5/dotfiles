if status is-interactive
    # Commands to run in interactive sessions can go here
    set -x MANPAGER 'nvim +Man!'
    set -x MANWIDTH 100
    set -g fish_greeting
    set -gx BAT_THEME "Catppuccin Mocha"

    function fish_user_key_bindings
        bind --erase --mode default ctrl-v
        bind ctrl-alt-v '_fzf_search_variables (set --show | psub) (set --names | psub)'
    end

    fish_config theme choose catppuccin-mocha
end




# ALIASES
abbr sys "sudo systemctl"
abbr sysu "systemctl --user"
alias yy=yazi
alias gic='git clone'
alias ez='eza --all --icons --group-directories-first --color --hyperlink'
alias ezl='ez --long'
alias nv=nvim
alias vim=nvim
alias vi=nvim
alias hx=helix
alias mkdir='mkdir -p'


# UTILITIES
alias ea_toggle "com.github.wwmm.easyeffects --bypass 1 && com.github.wwmm.easyeffects --bypass 2"
alias grub-update='sudo grub-mkconfig -o /boot/grub/grub.cfg'
alias updlog='bat ~/Scripts/update_log.txt'

set ping_IP "8.8.8.8"
alias pingi="ping $ping_IP"
alias ping1="ping -c 10 $ping_IP"
alias ping2="ping -c 25 $ping_IP"

alias reflect_custom="sudo reflector --country 'Germany,Russia' --sort rate --verbose --fastest 15 --save /etc/pacman.d/mirrorlist"


# CONFIGS
set -x EDITOR nvim
set -x SUDO_EDITOR nvim
set -x VISUAL_EDITOR kwrite
alias nvtest 'NVIM_APPNAME="nvim-test" nvim'

alias fishconf="$EDITOR ~/.config/fish/config.fish"
alias fishsrc='source ~/.config/fish/config.fish'
alias gitconf="$EDITOR ~/.config/git/config"
alias sshconf="$EDITOR ~/.ssh/config"
alias nvimconf="z nvim &&$EDITOR ~/.config/nvim/ &&cd -"
alias kanataconf="$EDITOR ~/.config/kanata/"
alias kittyconf="$EDITOR ~/.config/kitty/kitty.conf"
alias hyprconf="$EDITOR ~/.config/hypr/hyprland.conf"


# FUNCTIONS

function toclip
    bat --style header --decorations always $argv | fish_clipboard_copy
end

function checksum
    if test "$(count $argv)" -ne 2
        echo "Usage: checksum [FILE] [CHECKSUM]"
        return 1
    end

    set file_to_check $argv[1]
    set user_cksum $argv[2]
    set computed_cksum (cksum -a sha2 -l 256 --untagged $file_to_check | string split ' ' | head -n1)
    if test $user_cksum = $computed_cksum
        echo "✅ Checksums match"
    else
        echo "❌ Checksums do not match!"
    end
end

function kanataconf_commit 
  set layout ( fd . ~/.config/kanata/ |  xargs basename -s .kbd | fzf | xargs -IXX fd -a XX ~/.config/kanata/ )
  sudo cp $layout /etc/kanata/kanata-config.kbd
  sudo systemctl restart kanata.service
end

function y
	set tmp (mktemp -t "yazi-cwd.XXXXXX")
	command yazi $argv --cwd-file="$tmp"
	if read -z cwd < "$tmp"; and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
		builtin cd -- "$cwd"
	end
	rm -f -- "$tmp"
end

function convert_audio
    argparse 'r/recent' -- $argv

    if test (count $argv) -ne 1
        echo "Usage: convert_audio [FLAGS] EXTENSION"
        echo "Available flags:"
        echo
        printf "-r, --recent:\t Convert only recently added files\n"
        return 1
    end

    if set -q _flag_recent
        set -f recent --changed-within 1min
    end

    set ext $argv[1]
    set files (fd -e $ext $recent)

    for f in $files
        set is_opus
        if test $ext = "opus"
            set is_opus 1
            set output (string replace -r "\.$ext\$" '.tmp.opus' "$f")
        else
            set output (string replace -r "\.$ext\$" '.opus' "$f")
        end

        ffmpeg -n -i "$f" -c:a libopus -vbr on -b:a 64k "$output"
        if test $status -eq 0
            trash "$f"
            if test is_opus
                mv $output $f
            end
        end
    end
end

function get_audio
    z ASMR && \
    yt-dlp --cookies-from-browser firefox -x \
    --no-playlist --download-archive archive.txt \
    --audio-format opus --audio-quality 64K \
    -o "%(channel)s - %(title)s.%(ext)s" \
    "$argv[1]" && \
    convert_audio -r opus && \
    cd -
end

function clean_cache_arch
    echo "Cleaning pacman cache (keep last version)..."
    sudo paccache -rk1

    echo "Removing cache of uninstalled packages..."
    sudo paccache -ruk0

    echo "Removing leftover build directories..."
    rm -rf ~/.cache/paru/clone/*

    echo "Done."
end


# PATH

# pnpm
set -gx PNPM_HOME "/home/artem/.local/share/pnpm"
if not string match -q -- $PNPM_HOME $PATH
    set -gx PATH "$PNPM_HOME" $PATH
end
# pnpm end

if not string match -q -- $CARGO_HOME/bin/ $PATH
    set -gx PATH $CARGO_HOME/bin/ $PATH
end

if not string match -q -- $HOME/.local/bin/ $PATH
    set -gx PATH $HOME/.local/bin/ $PATH
end

zoxide init fish | source
starship init fish | source
