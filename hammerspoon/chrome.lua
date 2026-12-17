-- Define hotkeys only when Chrome is focused
local chromeAppName = "Google Chrome"

local function isAlfredOrSpotlightActive()
    -- Check if either app has visible windows
    --[[ for _, appName in ipairs({"Alfred", "Spotlight"}) do
        local app = hs.application.find(appName)
        if app and app:isRunning() then
            local windows = app:allWindows()
            if #windows > 0 then
                return true, appName
            end
        end
    end ]]
    return false
end

local function getIsTextFieldFocused()
  local app = hs.application.frontmostApplication()
  local axApplication = hs.axuielement.applicationElement(app)
  if not axApplication then return false end
  local focused = axApplication:attributeValue("AXFocusedUIElement")

  if not focused then return false end
  local role = focused:attributeValue("AXRole")

  --print('DEBUG: focused element role: ' .. role)
  return role == "AXTextField" or role == "AXTextArea" or role == "AXComboBox" or role == "AXGroup" or role == "AXMenuItem" or role == "AXStaticText"
end

local function typeBookmarks()
  hs.eventtap.keyStroke({"cmd"}, "l")

  local originalClipboard = hs.pasteboard.getContents()
  hs.pasteboard.setContents("@bookmarks")

  hs.timer.doAfter(0.05, function()
    hs.eventtap.keyStroke({"cmd"}, "v")

    hs.timer.doAfter(0.05, function()
        hs.eventtap.keyStroke({}, "space")
        hs.pasteboard.setContents(originalClipboard)
    end)
  end)
end

-- Create an eventtap for keyDown events
chromeKeyHandler = hs.eventtap.new({hs.eventtap.event.types.keyDown}, function(event)
  local app = hs.application.frontmostApplication()
  --print ('DEBUG: focused app name: ' .. app:name())
  if isAlfredOrSpotlightActive() or not app or app:name() ~= chromeAppName then
    return false -- Don't block the event
  end


  local isTextFieldFocused = getIsTextFieldFocused()
  local keyCode = event:getKeyCode()

  if isTextFieldFocused and keyCode == hs.keycodes.map.escape then
    hs.eventtap.keyStroke({}, "tab")
    -- may need some recursive function to check if the new element that's focussed is a text field
  end

  if isTextFieldFocused then
    return false
  end

  local flags = event:getFlags()

  -- Key codes: h = 4, l = 37
  if flags:containExactly({"shift"}) then
    if keyCode == hs.keycodes.map.h then
      hs.eventtap.keyStroke({"cmd"}, "[")
      return true -- Block original 'h'
    elseif keyCode == hs.keycodes.map.l then
      hs.eventtap.keyStroke({"cmd"}, "]")
      return true -- Block original 'l'
    elseif keyCode == hs.keycodes.map.j then
      hs.eventtap.keyStroke({"ctrl"}, "tab")
      return true
    elseif keyCode == hs.keycodes.map.k then
      hs.eventtap.keyStroke({"shift", "ctrl"}, "tab")
      return true
    elseif keyCode == hs.keycodes.map.o then
      hs.eventtap.keyStroke({"cmd"}, "t")
      hs.eventtap.keyStroke({"cmd"}, "l")
      return true
    elseif keyCode == hs.keycodes.map.g then
      hs.eventtap.keyStroke({"cmd"}, "down")
    elseif keyCode == hs.keycodes.map.b then
      hs.eventtap.keyStroke({"cmd"}, "t")
      typeBookmarks()
    end
  end

  if flags:containExactly({"ctrl"}) then
    if keyCode == hs.keycodes.map.v then
      hs.eventtap.keyStroke({"cmd", "alt"}, "n")
    end
  end

  if flags:containExactly({}) then
      if keyCode == hs.keycodes.map.j then
        hs.eventtap.scrollWheel({0, -10}, {}, "line") -- scroll down
        return true
      elseif keyCode == hs.keycodes.map.k then
        hs.eventtap.scrollWheel({0, 10}, {}, "line") -- scroll up
        return true
      elseif keyCode == hs.keycodes.map.o then
        hs.eventtap.keyStroke({"cmd"}, "l")
        return true
      elseif keyCode == hs.keycodes.map.d then
        hs.eventtap.keyStroke({"cmd"}, "w")
        return true
      elseif keyCode == hs.keycodes.map.f then
        hs.eventtap.keyStroke({"alt", "fn"}, "F9")
        return true
      elseif keyCode == hs.keycodes.map['/'] then
        hs.eventtap.keyStroke({"cmd"}, "f")
        return true
      elseif keyCode == hs.keycodes.map.g then
        -- ideally this would be `gg` to match vim but double taps in HS are tricky to detect
        hs.eventtap.keyStroke({"cmd"}, "up")
      elseif keyCode == hs.keycodes.map.b then
        typeBookmarks()
      elseif keyCode == hs.keycodes.map.s then
        hs.eventtap.keyStroke({"shift", "cmd"}, "a")
      end
  end

  return false -- Let other keys through
end)

chromeKeyHandler:start()
