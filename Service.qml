import Quickshell
import Quickshell.Io
import QtQuick

// Installs the plugin's post-update rebuild hook automatically, so the user
// does not run `omarchy hook install` manually. The shell mounts this
// service while the plugin is the active bar.
//
// The install is safe and idempotent:
// - It copies the hook only when the installed copy differs from
//   tools/rebuild-overlay-bar.
// - It refuses to replace a file it does not own. Ownership check: the
//   marker line "omarchy-overlay-bar rebuild hook" in the file. If a
//   foreign file occupies the path, the user gets a notification and the
//   file stays unchanged.
// - The hook removes itself when the plugin is gone
//   (see tools/rebuild-overlay-bar).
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
      'dst="$HOME/.config/omarchy/hooks/post-update.d/invincibledude-overlay-bar-rebuild"; ' +
      '[[ -f "$src" ]] || exit 0; ' +
      // The installed hook is always a regular file. A symlink at the
      // destination is never ours: writing through it would land outside
      // the documented path. Treat it like a foreign file.
      'if [[ -L "$dst" ]]; then ' +
      '  notify-send -u critical "Overlay bar" "A symlink occupies $dst. The rebuild hook was not installed." 2>/dev/null; ' +
      '  exit 0; ' +
      'fi; ' +
      'if [[ -e "$dst" ]] && ! grep -qF "omarchy-overlay-bar rebuild hook" "$dst"; then ' +
      '  notify-send -u critical "Overlay bar" "A different file occupies $dst. The rebuild hook was not installed." 2>/dev/null; ' +
      '  exit 0; ' +
      'fi; ' +
      'cmp -s "$src" "$dst" && exit 0; ' +
      'mkdir -p "$(dirname "$dst")" && cp "$src" "$dst" && chmod +x "$dst"',
      "install-rebuild-hook", pluginDir]
  }
}
