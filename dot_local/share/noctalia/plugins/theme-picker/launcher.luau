-- /theme: list color schemes with a swatch; Enter applies it.
local themes = require("./themes_data.luau")

local current = ""

local function refreshCurrent(after)
	noctalia.runAsync({ "noctalia", "msg", "color-scheme-get" }, function(res)
		local out = (type(res) == "table" and (res.stdout or res.output)) or (type(res) == "string" and res) or ""
		current = out:gsub("%s+$", "")
		if after then after() end
	end)
end

local function rows(filter: string)
	local out = {}
	for i, t in themes do
		local score = 0
		if filter ~= "" then
			score = noctalia.fuzzyScore(filter, t.title)
			if score == nil then continue end
		end
		local active = (current == t.kind .. " " .. t.name)
		local row = {
			id = tostring(i),
			title = t.title,
			subtitle = active and (t.subtitle .. " · active") or t.subtitle,
			glyph = "palette",
			score = score,
		}
		if t.icon ~= "" then row.icon = t.icon end
		table.insert(out, row)
	end
	return out
end

function onQuery(text)
	local q = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
	launcher.setResults(text, rows(q))
	refreshCurrent(function() launcher.setResults(text, rows(q)) end)
end

function onActivate(id: string)
	local t = themes[tonumber(id)]
	if not t then return end
	noctalia.runAsync({ "noctalia", "msg", "color-scheme-set", t.kind, t.name })
end
