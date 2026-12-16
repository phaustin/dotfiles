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
