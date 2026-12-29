function dino --description 'a stegosaurus says something, in bold cream (thin red lines were hard to see)'
    fortune -s | cowsay -f stegosaurus | awk 'red { print "\033[1;38;2;221;214;187m" $0 "\033[0m"; next } /^ -+ *$/ { red = 1 } { print }'
end
