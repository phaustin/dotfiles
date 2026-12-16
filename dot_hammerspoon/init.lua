-- Show/hide an app from anywhere with Cmd+Ctrl+<key>
local function bindToggle(key, bundleID)
  hs.hotkey.bind({"cmd", "ctrl"}, key, function()
    local front = hs.application.frontmostApplication()
    if front and front:bundleID() == bundleID then
      front:hide()
    else
      hs.application.launchOrFocusByBundleID(bundleID)
    end
  end)
end

bindToggle("E", "org.gnu.Emacs")
bindToggle("G", "com.google.Chrome")

-- Cmd+Ctrl+M: minimize all windows; press again to restore them
-- (current Space only; full-screen windows are skipped)
local minimized = {}
hs.hotkey.bind({"cmd", "ctrl"}, "M", function()
  local open = hs.fnutils.filter(hs.window.visibleWindows(), function(w)
    return w:isStandard() and not w:isFullScreen()
  end)
  if #open > 0 then
    minimized = open
    for _, w in ipairs(open) do w:minimize() end
  else
    -- restore back to front, so the frontmost window ends up on top
    for i = #minimized, 1, -1 do minimized[i]:unminimize() end
    minimized = {}
  end
end)
