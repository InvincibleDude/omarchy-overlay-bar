# Overlay Bar

An Omarchy bar that does not reserve screen space. Windows keep their
position when the bar shows.

The stock Omarchy bar reserves an exclusion zone. All windows move when the
bar appears. This plugin removes the exclusion zone. The bar shows above the
windows. Use it with keybindings that show the bar only while you hold a key.

## How the plugin works

The plugin is the stock Omarchy bar plus one patch.

| Path                       | Content                                                    |
| -------------------------- | ---------------------------------------------------------- |
| `overlay.patch`            | The full change against the stock bar: 2 hunks, 4 lines.   |
| `generated/`               | Build output. The rebuild script writes these files.       |
| `tools/rebuild-overlay-bar`| The rebuild script.                                        |
| `manifest.json`            | The plugin manifest.                                       |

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

3. Install the rebuild hook:

   ```bash
   omarchy hook install post-update ~/.config/omarchy/plugins/invincibledude.overlay-bar/tools/rebuild-overlay-bar
   ```

The hook rebuilds the plugin after each `omarchy update`. Without the hook,
the plugin can become incompatible after an update of the stock bar.

## Show the bar with a key (optional)

Add these bindings to `~/.config/hypr/bindings.lua`. Hold SUPER to show the
bar. Release SUPER to hide the bar. Press SUPER + ALT to keep the bar open.

```lua
local omarchy_state_dir = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/omarchy/toggles"
local bar_off_flag = omarchy_state_dir .. "/bar-off"

local function file_exists(path)
	local file = io.open(path, "r")
	if file then
		file:close()
		return true
	end
	return false
end

local bar_visible = not file_exists(bar_off_flag)
local bar_locked = false

local function show_bar()
	if bar_visible then
		return
	end
	-- The Omarchy flag is bar-off: off means visible.
	hl.exec_cmd("omarchy toggle bar off")
	bar_visible = true
end

local function hide_bar()
	if not bar_visible then
		return
	end
	hl.exec_cmd("omarchy toggle bar on")
	bar_visible = false
end

local function hide_bar_if_unlocked()
	if not bar_locked then
		hide_bar()
	end
end

local function toggle_bar_lock()
	bar_locked = not bar_locked
	if bar_locked then
		show_bar()
	else
		hide_bar()
	end
end

o.bind("Super_L", "Show bar while SUPER is held", show_bar, { transparent = true })
o.bind("Super_R", "Show bar while SUPER is held", show_bar, { transparent = true })
o.bind("SUPER + Super_L", nil, hide_bar_if_unlocked, { release = true, transparent = true })
o.bind("SUPER + Super_R", nil, hide_bar_if_unlocked, { release = true, transparent = true })
o.bind("SUPER + Alt_L", "Lock/unlock bar", toggle_bar_lock, { transparent = true })
o.bind("SUPER + Alt_R", "Lock/unlock bar", toggle_bar_lock, { transparent = true })
```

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

An Omarchy update can change the line that the patch modifies. Then the
rebuild stops and you get a notification. The plugin files do not change.
Do these steps:

1. Examine the rejected hunks in `overlay.patch.rej`.
2. Correct the context in `overlay.patch`.
3. Run the rebuild script again.
4. If the bar did not load, restart the shell: `omarchy restart shell`.

**Note:** The shell does not recover a bar that failed to load one time. A
restart of the shell is necessary after each failed load.

## Remove the plugin

1. Remove the plugin:

   ```bash
   omarchy plugin remove invincibledude.overlay-bar
   ```

2. Remove the rebuild hook:

   ```bash
   rm ~/.config/omarchy/hooks/post-update.d/rebuild-overlay-bar
   ```

The plugin does not change files outside its own directory. The optional
keybindings are the only manual change, and you remove them from your own
`bindings.lua`.

## License

MIT. See [LICENSE](LICENSE).

The files in `generated/` and the context lines in `overlay.patch` derive
from [Omarchy](https://github.com/basecamp/omarchy), which is MIT licensed.
