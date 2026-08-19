# Overlay Bar

An Omarchy bar that does not reserve screen space. Windows keep their
position when the bar shows.

The stock Omarchy bar reserves an exclusion zone. All windows move when the
bar appears. This plugin removes the exclusion zone. The bar shows above the
windows. Use it with keybindings that show the bar only while you hold a key.

## How the plugin works

The plugin is the stock Omarchy bar plus one patch.

| Path                        | Content                                                  |
| --------------------------- | -------------------------------------------------------- |
| `overlay.patch`             | The full change against the stock bar: 2 hunks, 4 lines. |
| `generated/`                | Build output. The rebuild script writes these files.     |
| `tools/rebuild-overlay-bar` | The rebuild script. Installs itself as a hook.           |
| `Service.qml`               | Installs the rebuild hook when the shell loads the bar.  |
| `lua/overlay-bar.lua`       | Key bindings library for the Hyprland configuration.     |
| `manifest.json`             | The plugin manifest.                                     |

The patch makes two changes:

- It gives default values to the three host-injected properties. The shell
  sets these properties after it creates a custom bar. A `required` property
  without a value stops the creation of the component.
- It sets the exclusion mode of the bar window to `Ignore`. The bar does not
  reserve screen space.

**Caution:** Do not edit the files in `generated/`. The rebuild script
replaces them. Edit `overlay.patch` instead.

## Install the plugin

1. Add the plugin:

   ```bash
   omarchy plugin add https://github.com/InvincibleDude/omarchy-overlay-bar.git
   ```

2. Set the plugin as your bar:

   ```bash
   omarchy plugin enable invincibledude.overlay-bar
   ```

The plugin installs its rebuild hook itself. The hook rebuilds the plugin
from the stock bar and the patch after each `omarchy update`. Without the
rebuild, the plugin can become incompatible after an update of the stock bar.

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

**Note:** The rebuild hook writes files that git tracks. If the update stops
because of local changes, discard the local build first:

```bash
git -C ~/.config/omarchy/plugins/invincibledude.overlay-bar checkout -- generated
```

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
rm ~/.config/omarchy/hooks/post-update.d/rebuild-overlay-bar
```

The plugin does not change other files. The optional keybindings are your
own change in `bindings.lua`, and you remove them yourself.

## License

MIT. See [LICENSE](LICENSE).

The files in `generated/` and the context lines in `overlay.patch` derive
from [Omarchy](https://github.com/basecamp/omarchy), which is MIT licensed.
