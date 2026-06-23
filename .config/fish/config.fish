if status is-interactive
    # Commands to run in interactive sessions can go here
    set -x MANPAGER 'nvim +Man!'
    set -x MANWIDTH 100
    set -g fish_greeting
    set -gx BAT_THEME "Catppuccin Mocha"
end

function fish_user_key_bindings
    bind --erase --mode default ctrl-v
    bind ctrl-alt-v '_fzf_search_variables (set --show | psub) (set --names | psub)'
end

alias ea_toggle "com.github.wwmm.easyeffects --bypass 1 && com.github.wwmm.easyeffects --bypass 2"

function ftoclip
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

alias updlog='bat ~/Scripts/update_log.txt'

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
alias grub-update='sudo grub-mkconfig -o /boot/grub/grub.cfg'

set ping_IP "8.8.8.8"
alias pingi="ping $ping_IP"
alias ping1="ping -c 10 $ping_IP"
alias ping2="ping -c 25 $ping_IP"

function xbox
    xboxdrv \
        --evdev-absmap ABS_X=x1,ABS_Y=y1,ABS_RZ=y2,ABS_Z=x2,ABS_HAT0X=dpad_x,ABS_HAT0Y=dpad_y \
        --axismap -Y1=Y1,-Y2=Y2 \
        --evdev-keymap BTN_TOP=x,BTN_TRIGGER=y,BTN_THUMB2=a,BTN_THUMB=b,BTN_BASE3=back,BTN_BASE4=start,BTN_BASE=lt,BTN_BASE2=rt,BTN_TOP2=lb,BTN_PINKIE=rb,BTN_BASE5=tl,BTN_BASE6=tr \
        --mimic-xpad --silent --deadzone 55 \
        --evdev /dev/input/event$argv[1]
end

alias reflect_custom="sudo reflector --country 'Germany,Russia' --sort rate --verbose --fastest 15 --save /etc/pacman.d/mirrorlist"
alias lute="z lute && source myenv/bin/activate.fish && python -m lute.main && z"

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
    -o "%(title)s.%(ext)s" \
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
