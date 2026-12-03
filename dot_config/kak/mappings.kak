# -----------------------------------------------------------------------------
# Keyboard mappings - general
# See plugins.kak for plugin-specific mappings
# -----------------------------------------------------------------------------

# General mappings.
# -----------------------------------------------------------------------------

# Comment out lines.
map -docstring "Comment/uncomment selection (#)" global normal '#' ':comment-line<ret>'

# jj to escape.
hook global InsertChar j %{
    try %{
        execute-keys -draft hH <a-k>jj<ret> d
        execute-keys -with-hooks <esc>
    }
}

# Use tab/shift-tab to cycle through completion results.
hook global InsertCompletionShow .* %{
    map window insert <tab> <c-n>; map window insert <s-tab> <c-p>
}
hook global InsertCompletionHide .* %{
    unmap window insert <tab> <c-n>; unmap window insert <s-tab> <c-p>
} 

# See:
# https://github.com/mawww/kakoune/wiki/Selections#how-to-make-x-select-lines-downward-and-x-select-lines-upward
define-command -params 1 extend-line-down %{
    exec "<a-:>%arg{1}x"
}
define-command -params 1 extend-line-up %{
    exec "<a-:><a-;>%arg{1}K<a-;>"
    try %{
        exec -draft ';<a-K>\n<ret>'
        exec X
    }
    exec '<a-;><a-X>'
}
# nx selected n lines down.
map global normal x ':extend-line-down %val{count}<ret>'
# nX select n lines above.
map global normal X ':extend-line-up %val{count}<ret>'

# Invoke fuzzy-finder.
map -docstring "Fuzzy-find files" global user f ':fz '

# LSP mappings.
# -----------------------------------------------------------------------------

# Goto mode additions.
map -docstring 'definition (LSP)' global goto d '<esc>:lsp-definition<ret>'
map -docstring 'references (LSP)' global goto r '<esc>:lsp-references<ret>'
map -docstring 'type definition (LSP)' global goto y '<esc>:lsp-type-definition<ret>'
map -docstring 'implementations (LSP)' global goto I '<esc>:lsp-implementation<ret>'
map -docstring 'document symbol (LSP)' global goto s '<esc>:lsp-goto-document-symbol<ret>'
map -docstring 'previous function (LSP)' global goto [ '<esc>:lsp-previous-function<ret>'
map -docstring 'next function (LSP)' global goto ] '<esc>:lsp-next-function<ret>'

# Others.
map -docstring 'show hover info for symbol (LSP)' global user i ':lsp-hover<ret>'
map -docstring 'LSP - Enter LSP user mode' global user l ':enter-user-mode lsp<ret>'
