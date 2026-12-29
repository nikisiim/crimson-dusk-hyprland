function weather --description "the weather outside as a drawing, in theme colours"
    # without COLORTERM it draws with the numbered colours, which "themed" can change
    COLORTERM= themed weathr $argv
end
