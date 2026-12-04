# -----------------------------------------------------------------------------
# modeline.kak - formatting the status line
# -----------------------------------------------------------------------------

declare-option -docstring "VCS information (Jujutsu or Git) for the current window" \
    str modeline_vcs_info

# Prefix the modeline with VCS info. The option is empty outside a repository.
set-option global modelinefmt "%%opt{modeline_vcs_info}%opt{modelinefmt}"

# hook global WinCreate .* %{
#     hook window NormalIdle .* %{
define-command -hidden modeline-vcs-update %{
    evaluate-commands %sh{
        # Only file buffers have a directory to check.
        case "${kak_buffile}" in
            /*) cd "$(dirname "${kak_buffile}")" 2>/dev/null || exit ;;
            *) exit ;;
        esac

        if jj root --quiet >/dev/null 2>&1; then
            # Change ID plus any bookmarks. --ignore-working-copy stops
            # every idle from snapshotting the working copy.
            vcs_info=$(jj log --ignore-working-copy --no-graph -r @ \
                -T 'change_id.short() ++ if(bookmarks, "|" ++ bookmarks.join(" "))')
        else
            vcs_info=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
        fi

        if [ -n "${vcs_info}" ]; then
            printf 'set-option window modeline_vcs_info %%{[%s] }\n' "${vcs_info}"
        else
            echo 'set-option window modeline_vcs_info ""'
        fi
    }
}
# }

# Rather than refresh on Idle, refresh modeline VCS info when...
# Buffer is shown
hook global WinDisplay .* modeline-vcs-update
# The terminal regains focus
hook global FocusIn .* modeline-vcs-update
# After saving a buffer
hook global BufWritePost .* %{ try modeline-vcs-update }
