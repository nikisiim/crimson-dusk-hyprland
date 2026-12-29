function solitaire --description 'the card game (ttysolitaire) in theme colours'
    # its colours are the terminal's red, blue and white: hearts, card backs and cards. Undone when it ends.
    printf '\e]4;1;#c0101f;4;#51636a;7;#ddd6bb\a'
    printf '\e[8m'    # invisible text: it prints a debug line first; the game itself resets this
    ttysolitaire --no-background-color $argv
    printf '\e]104;1;4;7\a\e[0m'
end
