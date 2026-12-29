function chess --description 'chess-tui with GNU Chess as opponent'
    chess-tui --engine-path "/usr/bin/gnuchess --uci" $argv
end
