---Overlay Bar: Hyprland key bindings.
---
---The library binds keys that show and hide the Omarchy bar. Hold SUPER to
---show the bar. Release SUPER to hide the bar. Press SUPER + ALT to keep
---the bar open. Press SUPER + ALT again to release the bar.
---
---Usage in ~/.config/hypr/bindings.lua:
---
---```lua
---local overlay_bar = dofile(os.getenv("HOME")
---  .. "/.config/omarchy/plugins/invincibledude.overlay-bar/lua/overlay-bar.lua")
---overlay_bar.setup()
---```

---The Omarchy Hyprland config runtime injects the `hl` and `o` globals.
---@class omarchy.hl
---@field exec_cmd fun(command: string)

---@class omarchy.o
---@field bind fun(keys: string, description: string?, action: fun()|table, opts: table?)

---@type omarchy.hl
local hl = hl
---@type omarchy.o
local o = o

---@class OverlayBar
local M = {}

local state_dir = (os.getenv("XDG_STATE_HOME")
  or (os.getenv("HOME") .. "/.local/state")) .. "/omarchy/toggles"
local bar_off_flag = state_dir .. "/bar-off"

---True when a file exists at the path.
---@param path string
---@return boolean
local function file_exists(path)
  local file = io.open(path, "r")
  if file then
    file:close()
    return true
  end
  return false
end

---@type boolean
local visible = not file_exists(bar_off_flag)
---@type boolean
local locked = false

---Show the bar.
function M.show()
  if visible then
    return
  end
  -- The Omarchy flag is bar-off: off means visible.
  hl.exec_cmd("omarchy toggle bar off")
  visible = true
end

---Hide the bar.
function M.hide()
  if not visible then
    return
  end
  hl.exec_cmd("omarchy toggle bar on")
  visible = false
end

---Hide the bar, unless the bar is locked open.
function M.hide_if_unlocked()
  if not locked then
    M.hide()
  end
end

---Lock the bar open, or release the lock.
function M.toggle_lock()
  locked = not locked
  if locked then
    M.show()
  else
    M.hide()
  end
end

---Options for `OverlayBar.setup`.
---@class OverlayBarSetupOpts
---@field show_keys? string[] Keys that show the bar while you hold them. Default: `{ "Super_L", "Super_R" }`.
---@field lock_keys? string[] Keys that keep the bar open, pressed together with SUPER. Default: `{ "Alt_L", "Alt_R" }`.

---Bind the keys.
---@param opts? OverlayBarSetupOpts
function M.setup(opts)
  opts = opts or {}
  local show_keys = opts.show_keys or { "Super_L", "Super_R" }
  local lock_keys = opts.lock_keys or { "Alt_L", "Alt_R" }

  for _, key in ipairs(show_keys) do
    o.bind(key, "Show bar while SUPER is held", M.show, { transparent = true })
    o.bind("SUPER + " .. key, nil, M.hide_if_unlocked, { release = true, transparent = true })
  end
  for _, key in ipairs(lock_keys) do
    o.bind("SUPER + " .. key, "Lock/unlock bar", M.toggle_lock, { transparent = true })
  end
end

return M
