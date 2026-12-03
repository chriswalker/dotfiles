# -----------------------------------------------------------------------------
# General configuration for Kakoune - UI tweaks, highlighters and so on.
# -----------------------------------------------------------------------------

# UI changes: get rid of clippy, don't change terminal title
set global ui_options terminal_assistant=off terminal_set_title=false

# Set tab widths to 4 spaces
set-option global tabstop 4

# Keep three rows/cols in view when scrolling
set-option global scrolloff 3,3

# Stop startup info box
set-option global startup_info_version 99999999

colorscheme flexoki-modified

# Highlight TODO-type comments
add-highlighter global/ regex \b(TODO|BUG|FIXME|XXX|NOTE)\b 0:Todo

# Wrap lines
add-highlighter global/ wrap

# Marker for excessive line length
add-highlighter global/ column 90 Ruler

# LSP diagnostics output colouring.
set-face global DiagnosticWarning yellow,bright-yellow,yellow+u
set-face global DiagnosticError   red,bright-red,red+u

# Relative line numbers, highlight current line number
add-highlighter global/numbers number-lines -relative -hlcursor -separator '  '

# Highlight matches
add-highlighter global/matching show-matching

# Fuzzy-finder replacement for fzf
define-command fz -params 1 -shell-script-candidates %{
    fd --type file --hidden
} %{
    edit %arg{1}
}

# Git diff flags in the gutter, only for files inside a Git work tree.
hook global WinCreate (?!\*).* %{
    evaluate-commands %sh{
        cd "$(dirname "${kak_buffile}")" 2>/dev/null || exit
        git ls-files --error-unmatch "${kak_buffile}" >/dev/null 2>&1 || exit
        echo 'git show-diff'
        echo 'hook window ModeChange insert:normal %{ git update-diff }'
        echo 'remove-hooks buffer git-diff'
        echo 'hook -group git-diff buffer BufWritePost .* %{ git update-diff }'
    }
}

