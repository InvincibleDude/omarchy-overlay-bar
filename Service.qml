import Quickshell
import Quickshell.Io
import QtQuick

// Installs the plugin's post-update rebuild hook automatically, so the user
// does not run `omarchy hook install` manually. The shell mounts this
// service while the plugin is the active bar. The install is idempotent:
// the process copies the hook only when the installed copy differs from
// tools/rebuild-overlay-bar. The hook removes itself when the plugin is
// gone (see tools/rebuild-overlay-bar).
Item {
  id: root

  // Absolute path of this plugin's directory, derived from this file's URL.
  readonly property string pluginDir: {
    var s = Qt.resolvedUrl(".").toString()
    if (s.indexOf("file://") === 0)
      s = s.substring(7)
    return s.replace(/\/+$/, "")
  }

  Process {
    running: true
    command: ["bash", "-c",
      'src="$1/tools/rebuild-overlay-bar"; ' +
      'dst="$HOME/.config/omarchy/hooks/post-update.d/rebuild-overlay-bar"; ' +
      '[[ -f "$src" ]] || exit 0; ' +
      'cmp -s "$src" "$dst" && exit 0; ' +
      'mkdir -p "$(dirname "$dst")" && cp "$src" "$dst" && chmod +x "$dst"',
      "install-rebuild-hook", pluginDir]
  }
}
