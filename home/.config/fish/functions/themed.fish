function themed --description 'run a program with 15 of its colours turned into theme shades'
    # Undone afterwards (OSC 104), also after Ctrl+C.
    sh -c 'trap : INT
        i=1
        for c in e0454f ddd6bb e8c98a 8fa6bc d98a8f a9bcc8 ddd6bb 5b7083 f0616a f2ecd6 f5dca6 a9c0d6 eba6aa c4d6e0 f2ecd6; do
            printf "\033]4;%d;#%s\007" $i $c; i=$((i+1))
        done
        "$@"
        printf "\033]104\007"' themed $argv
end
