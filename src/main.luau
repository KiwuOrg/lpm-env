--!strict
local fs = require("@lune/fs")

export type EnvVars = { [string]: string }

local DotEnv = {}

local function trim(s: string): string
	return (s:match("^%s*(.-)%s*$") or "")
end

function DotEnv.parse(content: string): EnvVars
	local config: EnvVars = {}

	for line in content:gmatch("[^\r\n]+") do
		local cleanLine = line:match("^([^#]*)") or ""

		if cleanLine:find("=") then
			local key, value = cleanLine:match("^%s*([%w_.-]+)%s*=%s*(.*)$")

			if key and value then
				value = trim(value)

				if (value:sub(1, 1) == '"' and value:sub(-1) == '"') or
				   (value:sub(1, 1) == "'" and value:sub(-1) == "'") then
					value = value:sub(2, -2)
				end

				config[key] = value
			end
		end
	end

	return config
end

function DotEnv.load(filePath: string?): EnvVars
	local path = filePath or ".env"

	if not fs.isFile(path) then
		return {}
	end

	return DotEnv.parse(fs.readFile(path))
end

return DotEnv
