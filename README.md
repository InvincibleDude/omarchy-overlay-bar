# Overlay Bar

An Omarchy bar that does not reserve screen space. Windows keep their
position when the bar shows.

The stock Omarchy bar reserves an exclusion zone. All windows move when the
bar appears. This plugin removes the exclusion zone. The bar shows above the
windows. Use it with keybindings that show the bar only while you hold a key.

## How the plugin works

The plugin is the stock Omarchy bar plus one patch. The repository does not
ship built bar code. The plugin builds the bar on your machine, from the
stock bar that your Omarchy version installed. A build on machine A is never
used on machine B.

| Path                        | Content                                                     |
| --------------------------- | ----------------------------------------------------------- |
| `overlay.patch`             | The full change against the stock bar: 2 hunks, 4 lines.    |
| `generated/Bar.qml`         | A bootstrap placeholder. The first activation replaces it with the real bar, built locally. |
| `tools/rebuild-overlay-bar` | The rebuild script.                                         |
| `Service.qml`               | Installs the rebuild hook while the plugin is the active bar. |
| `lua/overlay-bar.lua`       | Key bindings library for the Hyprland configuration.        |
| `manifest.json`             | The plugin manifest.                                        |

The patch makes two changes:

- It gives default values to the three host-injected properties. The shell
  sets these properties after it creates a custom bar. A `required` property
  without a value stops the creation of the component.
- It sets the exclusion mode of the bar window to `Ignore`. The bar does not
  reserve screen space.

**Caution:** Do not edit the files in `generated/`. The rebuild script
replaces them. Edit `overlay.patch` instead.

## Verify the build

The bar that runs is always the composition of two inspectable inputs: the
stock bar that Omarchy installed on this machine, and `overlay.patch` from
this repository. To confirm this byte for byte, run:

```bash
~/.config/omarchy/plugins/invincibledude.overlay-bar/tools/verify-build
```

The script builds the composition again in a temporary directory and
compares it with the files in `generated/`. It prints `OK` and the input
checksums when they are equal.

## Files the plugin writes

The plugin writes only these files:

- `generated/Bar.qml` and `generated/BarModel.js` in its own directory.
- One hook: `~/.config/omarchy/hooks/post-update.d/invincibledude-overlay-bar-rebuild`.

The hook contains the marker line `omarchy-overlay-bar rebuild hook`. The
plugin replaces the hook only when the file contains this marker. If a
different file occupies the path, the plugin does not touch it and sends a
notification. The hook removes itself when you remove the plugin.

## Install the plugin

1. Add the plugin:

   ```bash
   omarchy plugin add https://github.com/InvincibleDude/omarchy-overlay-bar.git
   ```

2. Set the plugin as your bar:

   ```bash
   omarchy plugin enable invincibledude.overlay-bar
   ```

The first activation builds the bar for your Omarchy version. The plugin
also installs its rebuild hook. The hook builds the bar again after each
`omarchy update`, so the plugin follows the stock bar.

## Show the bar with a key (optional)

The plugin includes a Lua library for the Hyprland configuration. Add these
lines to `~/.config/hypr/bindings.lua`:

```lua
local overlay_bar = dofile(os.getenv("HOME")
  .. "/.config/omarchy/plugins/invincibledude.overlay-bar/lua/overlay-bar.lua")
overlay_bar.setup()
```

Hold SUPER to show the bar. Release SUPER to hide the bar. Press SUPER + ALT
to keep the bar open. Press SUPER + ALT again to release the bar.

To use different keys, give options to `setup`:

```lua
overlay_bar.setup({
  show_keys = { "Super_L", "Super_R" },
  lock_keys = { "Alt_L", "Alt_R" },
})
```

The library also exports `show`, `hide`, `hide_if_unlocked`, and
`toggle_lock` for your own bindings.

## Update the plugin

Get the current version of the plugin:

```bash
omarchy plugin update invincibledude.overlay-bar
```

**Note:** The local build replaces the placeholder in `generated/Bar.qml`.
The rebuild script marks the file `skip-worktree`, so git does not report
the build as a local change. If an update stops because the placeholder
changed upstream, discard the local build first:

```bash
cd ~/.config/omarchy/plugins/invincibledude.overlay-bar
git update-index --no-skip-worktree generated/Bar.qml
git checkout -- generated
```

The next activation builds the bar again.

## When the patch does not apply

An Omarchy update can change the lines that the patch modifies. Then the
rebuild stops and you get a notification. The plugin files do not change.
Do these steps:

1. Examine the rejected hunks in `overlay.patch.rej`.
2. Correct the context in `overlay.patch`.
3. Run `tools/rebuild-overlay-bar` again.
4. If the bar did not load, restart the shell: `omarchy restart shell`.

**Note:** The shell does not recover a bar that failed to load one time. A
restart of the shell is necessary after each failed load.

## Remove the plugin

Remove the plugin:

```bash
omarchy plugin remove invincibledude.overlay-bar
```

The rebuild hook removes itself during the next `omarchy update`. To remove
the hook immediately:

```bash
rm ~/.config/omarchy/hooks/post-update.d/invincibledude-overlay-bar-rebuild
```

The plugin does not change other files. The optional keybindings are your
own change in `bindings.lua`, and you remove them yourself.

## License

MIT. See [LICENSE](LICENSE).

The local build output in `generated/` and the context lines in
`overlay.patch` derive from [Omarchy](https://github.com/basecamp/omarchy),
which is MIT licensed.
