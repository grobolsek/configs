-- Invisible twin of the dot. Place it on the opposite side of the workspaces
-- widget (center = [ "fullscreen_dot_pad", "workspaces", "fullscreen_dot" ]):
-- it appears/disappears together with the dot and takes the same width, so the
-- centered group stays symmetric and the workspaces don't shift when the dot
-- toggles. Same logic as widget.luau, only the glyph is fully transparent.

local latest = ""

noctalia.runStream("exec python3 -I '" .. noctalia.pluginDir() .. "/watch.py'", function(line)
  if string.find(line, "^%S+=%d") then
    latest = line
  end
end)

function update()
  noctalia.setUpdateInterval(100)
  barWidget.setGlyph("point-filled")
  barWidget.setGlyphColor("#00000000")
  barWidget.setText("")

  local output = barWidget.outputName()
  local on = false
  for name, value in string.gmatch(latest, "(%S+)=(%d)") do
    if name == output then
      on = value == "1"
    end
  end
  barWidget.setVisible(on)
end
