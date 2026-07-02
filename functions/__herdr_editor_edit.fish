function __herdr_editor_edit --description 'Compose text in $EDITOR, send it to the target pane on :wq, then close this editor pane'
    set -l target "$HERDR_EDITOR_TARGET"
    if test (count $argv) -gt 0
        set target $argv[1]
    end
    set -l self "$HERDR_PANE_ID"

    set -l hgr herdr
    if test -n "$HERDR_BIN_PATH" -a -x "$HERDR_BIN_PATH"
        set hgr "$HERDR_BIN_PATH"
    end

    if test -n "$self"
        $hgr pane report-metadata "$self" --source herdr_editor --custom-status herdr_editor >/dev/null 2>&1
    end

    if test -z "$target"
        echo "__herdr_editor_edit: missing target pane id" >&2
        if test -n "$self"
            $hgr pane close "$self" >/dev/null 2>&1
        end
        return 1
    end

    if test -z "$EDITOR"
        echo "__herdr_editor_edit: EDITOR is not set" >&2
        if test -n "$self"
            $hgr pane close "$self" >/dev/null 2>&1
        end
        return 1
    end

    set -l tmp (mktemp -t herdr_editor.XXXXXX)
    command $EDITOR -n -- $tmp
    set -l editor_status $status

    if test $editor_status -eq 0
        set -l content (cat -- $tmp | string collect)
        if test -n "$content"
            set -l bp (printf '\033[200~%s\033[201~' "$content")
            $hgr pane send-text "$target" "$bp" >/dev/null 2>&1
        end
    end

    rm -f -- $tmp
    if test -n "$self"
        $hgr pane close "$self" >/dev/null 2>&1
    end
end
