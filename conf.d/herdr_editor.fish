# herdr spawns the compose pane with HERDR_EDITOR_LAUNCH=1 (see `herdr_editor`).
#
# Do not run $EDITOR from here directly. This file is sourced during fish's
# start-up phase, before fish has finished its terminal handshake (DA/XTVERSION
# queries) and settled as the foreground process group on the tty. A
# full-screen editor launched in that window races with those pending queries:
# stray response bytes are read by the editor as input and it dies at once, so
# the pane closes the instant it opens (observed: pane exits ~50ms after spawn,
# status 1, before the user can compose anything).
#
# Defer to the first `fish_prompt` event, by which point start-up is complete
# and the editor inherits a clean, stable terminal.
if set -q HERDR_EDITOR_LAUNCH
    set -e HERDR_EDITOR_LAUNCH
    function __herdr_editor_launch --on-event fish_prompt
        functions --erase __herdr_editor_launch
        __herdr_editor_edit
        # __herdr_editor_edit normally closes its own pane on completion; fall
        # back to `exit` so a misconfigured pane never lingers as a bare shell.
        exit
    end
end
