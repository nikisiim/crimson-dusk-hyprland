function banner --description 'your words in giant red letters'
    set_color -o c0101f
    figlet -t $argv
    set_color normal
end
