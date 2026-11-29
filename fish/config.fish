if not status --is-interactive;exit;end
if test (math (date +%s) - (stat -c %Y /tmp/gh.not 2>/dev/null||echo 0)) -gt 60&&tty>/dev/null
    sh -c 'timeout 1 ping github.com >/dev/null 2>&1 -c 1||exit
    notif=$(gh api notifications|jq "length")
    test 0 = "$notif"||echo -e "\e[7m\ngithub: you have received $notif notifications\e[0m"'&
    disown
    touch /tmp/gh.not
end

trash-empty 30 -f &;disown

set fish_user_paths $HOME/projects/bin/*

remind &;disown

type -q tmux&&tmux ls 2>/dev/null
type -q zellij&&zellij ls 2>/dev/null
type -q zmx&&zmx l 2>/dev/null

# ;; vars
test -d /tmp/user||mkdir /tmp/user
test -L ~/.cache/temp||ln -s /tmp/user/temp.lua ~/.cache/temp
set fish_greeting
set -x PAGER 'less -RF'
set -x MANPAGER 'nvim --clean +Man!'

set -x HISTFILE ~/.local/state/bash_history
set -x PYTHON_HISTORY ~/.local/state/python_history

set fish_key_bindings fish_hybrid_key_bindings
set fish_cursor_insert      line
set fish_cursor_replace_one underscore
set fish_cursor_replace     underscore
set fish_cursor_visual      block

# ;; sources/hooks
if test ~/.config/fish/config.fish -nt ~/.config/fish/functions/rm.fish
    mkdir -p ~/.config/fish/functions
    function alias_
        alias $argv
        functions $argv[1] > ~/.config/fish/functions/$argv[1].fish
    end
else
    function alias_;end
end

if not test -e ~/.config/fish/completions/
    mkdir -p ~/.config/fish/completions
    mpvc completion fish > ~/.config/fish/completions/mpvc.fish
    echo "complete -c rom -w nix" > ~/.config/fish/completions/rom.fish
    echo "complete -c nir -a '(NIX_GET_COMPLETIONS=2 nix run nixpkgs# 2>/dev/null|cut -d\# -f2)'" > ~/.config/fish/completions/nir.fish
end


alias_ _tide_item_yazi 'test -n "$YAZI_LEVEL"&&_tide_print_item yazi "yazi"'
alias_ _tide_item_zmx 'test -n "$ZMX_SESSION"&&_tide_print_item zmx " $ZMX_SESSION"'
if not test -e ~/.config/fish/functions/tide.fish
  set -l _tide_tmp_dir (command mktemp -d)
  curl https://codeload.github.com/ilancosman/tide/tar.gz/fcda500d2c2996e25456fb46cd1a5532b3157b16 | tar -xzC $_tide_tmp_dir
  command cp -R $_tide_tmp_dir/*/{completions,conf.d,functions} $__fish_config_dir
  tide configure --auto --style=Lean --prompt_colors='True color' --show_time='24-hour format' --lean_prompt_height='One line' --prompt_spacing=Compact --icons='Few icons' --transient=Yes
  set -U tide_right_prompt_items $tide_right_prompt_items[..-2] yazi zmx $tide_right_prompt_items[-1]
end

zoxide init fish|source

if test $NVIM
    function __hook_nvim_lcd -v PWD;nvr -c "silent! lcd $PWD" &;end
    nvr -c "silent! lcd $PWD" &
end

# ;; git
abbr gCA "git commit -a -m (git status --porcelain|string join ';')"
abbr gca "git commit -v -a"
abbr gcaa "git commit -v --amend -a"
abbr gc "git clone"
abbr gcd "git cloned"
abbr gp "git push"
abbr gpf "git push --force-with-lease"
abbr gt "git checkout"
abbr gs "git status"
abbr gd "git diff HEAD"
abbr gsa "git stash push"
abbr gsr "git stash pop"
abbr gaa "git add -A -N"
abbr gb "git branch -vv -a"
abbr gro "rm (git ls-files -o)"
abbr gl "git log"
bind --user -M insert ctrl-g 'cd "$(git rev-parse --show-toplevel)"' repaint

# ;; options
alias_ rm 'rm -I'
alias_ cp 'cp -rib'
alias_ xcp 'xcp -rn'
alias_ mv 'mv -ib'
alias_ ln 'ln -ibs'
alias_ mkdir 'mkdir -p'
alias_ fd 'fd -H'
alias_ zip 'zip -r -v'
alias_ termdown 'termdown -B'
alias_ clear 'TERM=xterm env clear'
alias_ lsblk 'lsblk -o NAME,FSTYPE,FSSIZE,FSUSED,FSUSE%,FSAVAIL,MOUNTPOINTS'
for m in default insert visual;bind -M $m ctrl-l 'clear;commandline -f repaint';end

# ;; namig
## spell mistake
abbr :q exit
abbr :Q exit
abbr unmount umount
## smaller name
abbr - z\ -
abbr ... z\ ../..
abbr .... z\ ../../..
abbr c clear
abbr r yazi
abbr cr touch
abbr mkd mkdir
abbr pow acpi
abbr v nvim
abbr wifi nmtui-connect
## use other
alias_ ed "nvim --clean -E"
function ls;eza -aF $argv;end
function l;eza -F $argv;end
function ll;eza -F -lh --git $argv;end
alias_ la 'eza -aF -lh --git'
alias_ more "$PAGER"
alias_ less "$PAGER"
alias_ cat "bat -pp"
alias_ lolcat 'dotacat -F 0.05'
abbr cp xcp
abbr cd z
abbr tree "eza -T"
abbr find fd
abbr du dua
abbr wget wget2
abbr df lsblk

# ;; nvim
function nvim
    if string match -q -r -- '^[-+]' $argv;or not test $NVIM
        env nvim $argv
        return
    end
    [ $argv ]&&nvr $argv||nvr .
    kill (cut -f 6 -d " " /proc/$fish_pid/stat)
end
function yazi
    if not test $NVIM
        env yazi --cwd-file=/tmp/yazi.cwd $argv
    else
        env yazi --chooser-file=/tmp/yazi.out --cwd-file=/tmp/yazi.cwd $argv
    end
    set out (cat /tmp/yazi.out 2>/dev/null)
    set cwd (cat /tmp/yazi.cwd 2>/dev/null)
    rm /tmp/yazi.out /tmp/yazi.cwd 2>/dev/null
    if test -n "$out";nvim $out;end
    if test -n "$cwd";z $cwd;end
end

# ;; other
abbr dtmp 'cd (mktemp -d -p /tmp/user)'
alias_ clock 'termdown -z -Z "%H : %M : %S"'
function countdown
    set save (hyprctl activeworkspace -j|jq .id)
    termdown $argv
    hyprctl dispatch "hl.dsp.focus{workspace='$save'}"
end
alias_ tu 'test -z "$argv"&&set argv fish;HOME=(mktemp -d -p /tmp/user --suffix=-home)'
alias_ tb "curl -F file=@- 0x0.st"
alias_ saferm 'shred -uvz'
function lnq;ln $argv (basename $argv);end
function gis
    pushd .
    for i in .config projects/conf/* projects/other/*
        cd ~/$i
        if test "$(git status --porcelain)"
            echo $i
            git status --porcelain
        end
    end
    popd
end
alias_ wm "exec start-hyprland"
abbr weather "curl wttr.in/\?nFQ"
function cal;env cal -wm --color=always $argv|lolcat;end
alias_ neofetch 'clear;fastfetch --disable-linewrap true --pipe false|lolcat'
function ef
    test -n "$argv"&&cd "$argv"
    set out (readlink -f (dff))
    if test -f "$out"
        cd (dirname "$out")
        $EDITOR $out
    else
        cd "$out"
    end
end
function fzg
    set no_search_text (rg 2>&1)
    set out (echo $no_search_text|fzf --ansi --disabled \
        --bind "change:reload:test -z {q}&&echo '$no_search_text'||rg --column --line-number --color=always $argv {q}||true"\
        --bind "ctrl-t:toggle-preview"\
        --delimiter :\
        --preview 'bat --style=header,numbers --color=always {1} --highlight-line {2}' \
        --preview-window '+{2}/3'|cut -d: -f1)
    test -n "$out"&&yazi $out
end
