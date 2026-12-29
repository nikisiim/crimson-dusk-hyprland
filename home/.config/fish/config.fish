# Same PATH as bash
fish_add_path ~/.local/bin

# System info in Ghostty
function fish_greeting
    test "$TERM" = xterm-ghostty; and fastfetch
end

# Prompt bar: color steps, crown, then a red pill with a sword and the folder
function fish_prompt
    echo    # blank line so stacked bars don't touch
    for c in 2b3a47 51636a 7c8a8c
        set_color -b $c; printf '  '
    end
    set_color -b ddd6bb 12141f; printf '  \U000f01a5  '
    set_color -b d5766b; printf '  '
    set_color -o -b c0101f ddd6bb; printf '  \U000f04e5 %s  ' (prompt_pwd)    # sword, then the folder
    set_color normal; set_color c0101f; printf '\ue0b4'
    set_color normal; printf ' '
end

# Colors from the palette; suggestions are grey
set -g fish_color_command ddd6bb --bold
set -g fish_color_param ddd6bb
set -g fish_color_autosuggestion 7c8a8c
set -g fish_color_error c0101f
