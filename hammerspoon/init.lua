local configDir = os.getenv("HOME") .. "/.hammerspoon"

myWatcher = hs.pathwatcher.new(configDir, function(paths)
    for _, path in ipairs(paths) do
        if path:match("%.lua$") then
            hs.reload()
            return
        end
    end
end):start()

local ok, err = xpcall(function()
  require("chrome")
  require("menubar")
  require("url")
  require("ms-teams")
  require("jetty")
  require("tmux")
  require("usb-remote")
  require("homerow")
end, debug.traceback)

if ok then
    hs.alert.show("Config loaded")
else
    print(err)
    hs.alert.show("Config error — see Hammerspoon Console")
end
