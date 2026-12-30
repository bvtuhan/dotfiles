source /usr/share/cachyos-fish-config/cachyos-config.fish

set -gx PYENV_ROOT $HOME/.pyenv
set -gx _JAVA_AWT_WM_NONREPARENTING 1 # ghidra workaround
set -gx PATH "/home/batuhan/.local/bin" $PATH
set -gx nvm_default_version 25

# custom executable paths
fish_add_path ~/.config/bin
fish_add_path ~/zls/zig-out/bin

# pyenv stuff
fish_add_path $PYENV_ROOT/bin
status --is-interactive; and pyenv init - | source

# system aliases
alias sway-gpu='sway --unsupported-gpu'
alias godot='cd ~/.local/share/chezmoi/'
alias otd-enable='systemctl --user enable --now opentabletdriver.service'
alias sleep='sudo systemctl sleep'
alias suspend='sudo systemctl suspend'

# application aliases
alias geforcenow='flatpak run com.nvidia.geforcenow'
alias exec-kanshi='kanshi -c ~/.config/kanshi/config'

# dual emacs setup
fish_add_path ~/.config/emacs/bin
function doom
    env EMACSDIR=$HOME/.config/emacs/ \
        DOOMDIR=$HOME/.config/doom \
        $HOME/.config/emacs/bin/doom $argv
end
function demacs
    env EMACSDIR=$HOME/.config/emacs/ \
        DOOMDIR=$HOME/.config/doom \
        emacs --init-directory $HOME/.config/emacs/ $argv
end
