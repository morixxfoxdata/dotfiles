-- Rex config migrated from zellij (~/.config/zellij/config.kdl, clear-defaults=true).
-- Herdr and Ghostty: no bindings carry over (see migration report).

rex.action{
  name  = "then_normal",
  title = "Run an action and return to normal mode",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue(args.action, args.args or {})
    rex.client.queue("client.mode.exit_all")
  end,
}

-- Modes the user stays in (zellij leaves them only on SwitchToMode "Normal").
for _, m in ipairs({ "pane", "tab", "resize", "move", "scroll", "session", "tmux" }) do
  rex.mode(m, { exclusive = true })
end

-- shared_except "locked" (and its narrower variants): normal mode (no Rex mode) and every
-- non-locked mode. `prefix` is "" for normal mode or "mode/".
local function shared(mode)
  local p = mode and (mode .. "/") or ""
  -- config.kdl:137-152 (focus, MoveFocusOrTab), 149/154 (MoveTab), 153 (NewPane), 147 (locked)
  rex.bind(p .. "alt+left",  "pane.focus", { direction = "left" })
  rex.bind(p .. "alt+down",  "pane.focus", { direction = "down" })
  rex.bind(p .. "alt+up",    "pane.focus", { direction = "up" })
  rex.bind(p .. "alt+right", "pane.focus", { direction = "right" })
  rex.bind(p .. "alt+h",     "pane.focus", { direction = "left" })
  rex.bind(p .. "alt+j",     "pane.focus", { direction = "down" })
  rex.bind(p .. "alt+k",     "pane.focus", { direction = "up" })
  rex.bind(p .. "alt+l",     "pane.focus", { direction = "right" })
  rex.bind(p .. "alt+i",     "client.tab.move", { direction = "backward" })
  rex.bind(p .. "alt+o",     "client.tab.move", { direction = "forward" })
  rex.bind(p .. "alt+n",     "pane.split.auto")
  rex.bind(p .. "ctrl+g",    "client.mode.enter", { name = "locked" })
  -- config.kdl:160-178 mode switches, each except in the modes zellij excludes
  if mode ~= "move" then rex.bind(p .. "ctrl+h", "client.mode.enter", { name = "move" }) end
  if mode ~= "session" then rex.bind(p .. "ctrl+o", "client.mode.enter", { name = "session" }) end
  if mode ~= "scroll" and mode ~= "tmux" then rex.bind(p .. "ctrl+b", "client.mode.enter", { name = "tmux" }) end
  if mode ~= "scroll" then rex.bind(p .. "ctrl+s", "client.mode.enter", { name = "scroll" }) end
  if mode ~= "tab" then rex.bind(p .. "ctrl+t", "client.mode.enter", { name = "tab" }) end
  if mode ~= "pane" then rex.bind(p .. "ctrl+p", "client.mode.enter", { name = "pane" }) end
  if mode ~= "resize" then rex.bind(p .. "ctrl+n", "client.mode.enter", { name = "resize" }) end
  -- config.kdl:181, 184 enter/esc return to normal in every mode but normal and locked
  if mode then
    rex.bind(p .. "enter", "client.mode.exit_all")
    rex.bind(p .. "esc",   "client.mode.exit_all")
  end
end

shared(nil)
for _, m in ipairs({ "pane", "tab", "resize", "move", "scroll", "session", "tmux" }) do
  shared(m)
end

-- locked (config.kdl:2-4): ctrl+g returns to normal; the keys normal mode binds pass
-- through to the program, as in zellij's locked mode.
rex.bind("locked/ctrl+g", "client.mode.exit_all")
for _, k in ipairs({ "alt+left", "alt+down", "alt+up", "alt+right", "alt+h", "alt+j", "alt+k",
                     "alt+l", "alt+i", "alt+o", "alt+n", "ctrl+h", "ctrl+o", "ctrl+b",
                     "ctrl+s", "ctrl+t", "ctrl+p", "ctrl+n" }) do
  rex.bind("locked/" .. k, "pane.send_key", { key = k })
end

-- pane (config.kdl:5-25, 187)
rex.bind("pane/left",  "pane.focus", { direction = "left" })
rex.bind("pane/down",  "pane.focus", { direction = "down" })
rex.bind("pane/up",    "pane.focus", { direction = "up" })
rex.bind("pane/right", "pane.focus", { direction = "right" })
rex.bind("pane/h",     "pane.focus", { direction = "left" })
rex.bind("pane/j",     "pane.focus", { direction = "down" })
rex.bind("pane/k",     "pane.focus", { direction = "up" })
rex.bind("pane/l",     "pane.focus", { direction = "right" })
rex.bind("pane/c", "then_normal", { action = "pane.rename" })
rex.bind("pane/d", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("pane/f", "then_normal", { action = "pane.zoom" })
rex.bind("pane/n", "then_normal", { action = "pane.split", args = { direction = "auto" } })
rex.bind("pane/p", "pane.focus_next")
rex.bind("pane/ctrl+p", "client.mode.exit_all")
rex.bind("pane/r", "then_normal", { action = "pane.split", args = { direction = "right" } })
rex.bind("pane/x", "then_normal", { action = "pane.close" })

-- tab (config.kdl:27-53)
rex.bind("tab/left",  "client.tab.previous")
rex.bind("tab/down",  "client.tab.next")
rex.bind("tab/up",    "client.tab.previous")
rex.bind("tab/right", "client.tab.next")
for i = 1, 9 do
  rex.bind("tab/" .. i, "then_normal", { action = "client.tab.goto", args = { index = i } })
end
rex.bind("tab/b", "then_normal", { action = "pane.move_to_new_tab" })
rex.bind("tab/h", "client.tab.previous")
rex.bind("tab/j", "client.tab.next")
rex.bind("tab/k", "client.tab.previous")
rex.bind("tab/l", "client.tab.next")
rex.bind("tab/n", "then_normal", { action = "client.tab.new" })
rex.bind("tab/r", "then_normal", { action = "client.tab.rename" })
rex.bind("tab/ctrl+t", "client.mode.exit_all")
rex.bind("tab/x", "then_normal", { action = "client.tab.close" })

-- resize (config.kdl:55-71)
rex.bind("resize/left",  "pane.resize", { direction = "left" })
rex.bind("resize/down",  "pane.resize", { direction = "down" })
rex.bind("resize/up",    "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })
rex.bind("resize/h",     "pane.resize", { direction = "left" })
rex.bind("resize/j",     "pane.resize", { direction = "down" })
rex.bind("resize/k",     "pane.resize", { direction = "up" })
rex.bind("resize/l",     "pane.resize", { direction = "right" })
rex.bind("resize/ctrl+n", "client.mode.exit_all")

-- move (config.kdl:73-82)
rex.bind("move/left",  "pane.move", { direction = "left" })
rex.bind("move/down",  "pane.move", { direction = "down" })
rex.bind("move/up",    "pane.move", { direction = "up" })
rex.bind("move/right", "pane.move", { direction = "right" })
rex.bind("move/h",     "pane.move", { direction = "left" })
rex.bind("move/ctrl+h", "client.mode.exit_all")
rex.bind("move/j",     "pane.move", { direction = "down" })
rex.bind("move/k",     "pane.move", { direction = "up" })
rex.bind("move/l",     "pane.move", { direction = "right" })

-- scroll (config.kdl:190-205, shared_among "scroll" "search")
rex.bind("scroll/pagedown", "client.scroll.page_down")
rex.bind("scroll/pageup",   "client.scroll.page_up")
rex.bind("scroll/left",     "client.scroll.page_up")
rex.bind("scroll/down",     "client.scroll.lines", { count = 1 })
rex.bind("scroll/up",       "client.scroll.lines", { count = -1 })
rex.bind("scroll/right",    "client.scroll.page_down")
rex.bind("scroll/ctrl+b",   "client.scroll.page_up")
rex.bind("scroll/ctrl+c",   "then_normal", { action = "client.scroll.bottom" })
rex.bind("scroll/d",        "client.scroll.pages", { count = 0.5 })
rex.bind("scroll/ctrl+f",   "client.scroll.page_down")
rex.bind("scroll/h",        "client.scroll.page_up")
rex.bind("scroll/j",        "client.scroll.lines", { count = 1 })
rex.bind("scroll/k",        "client.scroll.lines", { count = -1 })
rex.bind("scroll/l",        "client.scroll.page_down")
rex.bind("scroll/ctrl+s",   "client.mode.exit_all")
rex.bind("scroll/u",        "client.scroll.pages", { count = -0.5 })

-- session (config.kdl:113)
rex.bind("session/ctrl+o", "client.mode.exit_all")

-- tmux (config.kdl:225-243, 187)
rex.bind("tmux/left",  "then_normal", { action = "pane.focus", args = { direction = "left" } })
rex.bind("tmux/down",  "then_normal", { action = "pane.focus", args = { direction = "down" } })
rex.bind("tmux/up",    "then_normal", { action = "pane.focus", args = { direction = "up" } })
rex.bind("tmux/right", "then_normal", { action = "pane.focus", args = { direction = "right" } })
rex.bind("tmux/shift+'", "then_normal", { action = "pane.split", args = { direction = "down" } })
rex.bind("tmux/shift+5", "then_normal", { action = "pane.split", args = { direction = "right" } })
rex.bind("tmux/,", "then_normal", { action = "client.tab.rename" })
rex.bind("tmux/[", "client.mode.enter", { name = "scroll" })
rex.bind("tmux/ctrl+b", "then_normal", { action = "pane.send_key", args = { key = "ctrl+b" } })
rex.bind("tmux/c", "then_normal", { action = "client.tab.new" })
rex.bind("tmux/h", "then_normal", { action = "pane.focus", args = { direction = "left" } })
rex.bind("tmux/j", "then_normal", { action = "pane.focus", args = { direction = "down" } })
rex.bind("tmux/k", "then_normal", { action = "pane.focus", args = { direction = "up" } })
rex.bind("tmux/l", "then_normal", { action = "pane.focus", args = { direction = "right" } })
rex.bind("tmux/n", "then_normal", { action = "client.tab.next" })
rex.bind("tmux/o", "pane.focus_next")
rex.bind("tmux/p", "then_normal", { action = "client.tab.previous" })
rex.bind("tmux/z", "then_normal", { action = "pane.zoom" })
rex.bind("tmux/x", "then_normal", { action = "pane.close" })
