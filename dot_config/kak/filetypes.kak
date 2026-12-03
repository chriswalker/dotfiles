# -----------------------------------------------------------------------------
# Filetypes configuration.
# -----------------------------------------------------------------------------

# General LSP config for code filetypes. Only enable it for filetypes with
# a server installed.
hook global WinSetOption filetype=(go|lua) %{
    lsp-enable-window
}

lsp-inlay-diagnostics-enable global
set-option global lsp_auto_highlight_references true

# Config for Go filetypes.
hook global BufSetOption filetype=go %{
    set-option buffer formatcmd 'goimports'
    # Some linting operations handled by gopls.

    remove-hooks buffer go-save
    hook -group go-save buffer BufWritePre .* %{
        format-buffer
    }

    # Override some plugin colours.
    set-face global Uninstrumented black
    set-face global Covered green,bright-green
    set-face global NotCovered red,bright-red
}

# Go module files.
hook global BufCreate .*go\.(mod|sum) %{
    set-face global Dependency black
    set-face global Hash green,bright-green
    set-face global Version blue,bright-blue
}

# Shell scripts.
hook global BufSetOption filetype=sh %{
    set-option buffer lintcmd 'shellcheck -fgcc -Cnever'
    set-option buffer formatcmd 'shfmt -ci -i 2'

    remove-hooks buffer sh-save
    hook -group sh-save buffer BufWritePre .* %{
        format-buffer
        lint
    }
}

# JSON.
hook global BufSetOption filetype=json %{
    set-option buffer formatcmd 'jsonfmt'

    # No formatting on save; don't always want
    # to do this.
}

# Lua.
hook global BufSetOption filetype=lua %{
    # Format on save via lua-language-server.
    remove-hooks buffer lua-save
    hook -group lua-save buffer BufWritePre .* lsp-formatting-sync
}

# Fish.
hook global BufSetOption filetype=fish %{
    set-option buffer formatcmd 'fish_indent'

    remove-hooks buffer fish-save
    hook -group fish-save buffer BufWritePre .* %{
        format-buffer
    }
}

# Remove kakoune-lsp's default lsp-goto hooks, and re-apply them
# with custom colouring.
#
# This is quite hacky, but there is no official way to modify colours,
# and the default ones do not work very well on light schemes.
remove-hooks global lsp-goto-highlight
hook -group lsp-goto-highlight global WinSetOption filetype=(lsp-(?:diagnostics|document-symbol|goto)) %{
    add-highlighter "window/%val{hook_param_capture_1}" group
    add-highlighter "window/%val{hook_param_capture_1}/" regex ^\h*\K([^:\n]+):(\d+)\b(?::(\d+)\b)?(?::([^\n]+)) 1:blue,bright-blue 2:black 3:black
    add-highlighter "window/%val{hook_param_capture_1}/" line %{%opt{jump_current_line}} default+b
    hook -once -always window WinSetOption filetype=.* "remove-highlighter window/%val{hook_param_capture_1}"
}
