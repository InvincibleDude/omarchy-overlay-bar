import Quickshell
import Quickshell.Io
import QtQuick

// Bootstrap placeholder — not the real bar. On the first activation this
// component runs tools/rebuild-overlay-bar. The script replaces this file
// with the stock bar of this machine plus overlay.patch. The build is
// local, so the bar always matches the installed Omarchy version. The
// repository never ships built bar code.
//
// The QML engine does not recompile a changed file at the same URL, so a
// plugin rescan is not enough. When the build replaces this file, the
// process exits with code 0 and Quickshell.reload gives the shell a fresh
// compile of everything. When the patch does not apply, the file keeps the
// placeholder, the exit code is 1, and no reload loop starts; the rebuild
// script sends a notification instead.
Item {
  Process {
    running: true
    command: ["bash", "-c",
      'dir="$HOME/.config/omarchy/plugins/invincibledude.overlay-bar"; ' +
      'OVERLAY_BAR_BOOTSTRAP=1 "$dir/tools/rebuild-overlay-bar" >/dev/null 2>&1; ' +
      '! grep -q "Bootstrap placeholder" "$dir/generated/Bar.qml"']
    onExited: function (exitCode, exitStatus) {
      if (exitCode === 0)
        Quickshell.reload(false)
    }
  }
}
