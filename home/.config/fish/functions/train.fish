function train --description 'the sl steam train, in theme red'
    printf '\e]10;#c0101f\a'    # sl has no colour option: recolour the terminal's text while it runs
    command sl $argv
    printf '\e]110\a'
end
