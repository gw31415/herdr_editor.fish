function herdr_editor --description 'Open a small nvim split to compose text; on :wq send it to the previously focused pane'
    # Launched from a herdr `type = "shell"` keybinding, which runs `/bin/sh -lc`.
    # herdr sets HERDR_ACTIVE_PANE_ID to the pane that was focused when the key was
    # pressed, i.e. the pane we want to send the composed text to.
    set -l target "$HERDR_ACTIVE_PANE_ID"
    if test -z "$target"
        echo "herdr_editor: HERDR_ACTIVE_PANE_ID is not set" >&2
        return 1
    end

    set -l hgr herdr
    if test -n "$HERDR_BIN_PATH" -a -x "$HERDR_BIN_PATH"
        set hgr "$HERDR_BIN_PATH"
    end

    set -l target_info ($hgr pane process-info --pane "$target" 2>/dev/null)
    if test -n "$target_info"; and string match -rq 'herdr_editor' -- $target_info
        echo "herdr_editor: nested launch refused" >&2
        $hgr notification show "herdr_editor" --body "nested editor launch refused" --sound request >/dev/null 2>&1
        return 1
    end

    set -l want_lines 12
    set -l ratio 0.9
    set -l layout ($hgr pane layout --pane "$target" 2>/dev/null)
    if test -n "$layout"
        set -l h (string match --groups-only -r '"height"[[:space:]]*:[[:space:]]*([0-9]+)' -- $layout)[1]
        if test -n "$h"; and test "$h" -gt 0
            set ratio (math -s4 "1 - $want_lines / $h")
        end
    end

    $hgr pane split --pane "$target" --direction down --ratio "$ratio" --focus \
        --env HERDR_EDITOR_LAUNCH=1 --env HERDR_EDITOR_TARGET="$target" >/dev/null 2>&1
end
