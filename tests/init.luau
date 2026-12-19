--!strict
-- `lune run tests` runs every spec; `lune run tests ProfileRules Strings` runs only those.

local Types = require("./src/shared/Types")
local fs = require("@lune/fs")
local process = require("@lune/process")
local runSpecs = require("@self/RunSpecs")

local names: { string } = table.clone(process.args) :: any
if #names == 0 then
	for _, file in fs.readDir("tests") do
		local name = string.match(file, "^(.+)%.spec%.luau$")
		if name then
			table.insert(names, name)
		end
	end
	table.sort(names)
end

-- The specs check the text of each reason in Types.REASONS. Luau cannot compare that list with the
-- Reason type, and specs cannot read files, so a reason missing from the list is caught here.
local function countUnlistedReasons(): number
	local source = fs.readFile("src/shared/Types.luau")
	local union = assert(string.match(source, "export type Reason =(.-)\n\n"), "the Reason type was not found")
	local unlisted = 0
	for reason in string.gmatch(union, '"(%w+)"') do
		if not table.find(Types.REASONS, reason :: any) then
			unlisted += 1
			print(`FAIL Types: REASONS lists every Reason\n     "{reason}" is missing`)
		end
	end
	return unlisted
end

process.exit(if countUnlistedReasons() + runSpecs(names) == 0 then 0 else 1)
