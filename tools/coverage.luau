--!strict
-- `lune run tools/coverage` runs every spec under `luau --coverage` and fails when fewer than 80%
-- of the lines in src/shared run. A file no spec uses counts as fully uncovered.

local fs = require("@lune/fs")
local process = require("@lune/process")

local MINIMUM_PERCENT = 80
local SHARED = "src/shared"
local REPORT = "coverage.out" -- luau always writes here, in the current directory

-- Runs luau and returns, for each file of src/shared it loaded, how often each line ran.
local function measure(arguments: { string }): { [string]: { [number]: number } }
	if fs.isFile(REPORT) then
		fs.removeFile(REPORT)
	end
	local run = process.exec("luau", { "--coverage", table.unpack(arguments) })
	if not run.ok then
		print(run.stdout, run.stderr)
		error("luau failed, so coverage was not measured")
	end
	local report = fs.readFile(REPORT)
	fs.removeFile(REPORT)

	local files = {}
	local lines: { [number]: number }? = nil
	for line in string.gmatch(report, "[^\r\n]+") do
		local source = string.match(line, "^SF:(.+)$")
		if source then
			local name = string.match(string.gsub(source, "\\", "/"), `{SHARED}/(.+)$`)
			lines = if name then files[name] or {} else nil
			if name then
				files[name] = lines
			end
		end
		local number, count = string.match(line, "^DA:(%d+),(%d+)")
		if lines and number and count then
			local key = tonumber(number) :: number
			lines[key] = (lines[key] or 0) + (tonumber(count) :: number)
		end
	end
	return files
end

local specArguments = { "tests/CoverageEntry.luau", "-a" }
for _, file in fs.readDir("tests") do
	local name = string.match(file, "^(.+)%.spec%.luau$")
	if name then
		table.insert(specArguments, name)
	end
end
local covered = measure(specArguments)

local names = fs.readDir(SHARED)
table.sort(names)
local totalLines, totalCovered = 0, 0
for _, name in names do
	-- Running the file alone lists its lines, also when no spec loads it.
	local allLines = measure({ `{SHARED}/{name}` })[name]
	assert(allLines, `no coverage data for {name}`)
	local lineCount, coveredCount, missed = 0, 0, {}
	for number in allLines do
		lineCount += 1
		if covered[name] and (covered[name][number] or 0) > 0 then
			coveredCount += 1
		else
			table.insert(missed, number)
		end
	end
	table.sort(missed)
	totalLines += lineCount
	totalCovered += coveredCount
	local note = if #missed > 0 then ` (not run: {table.concat(missed, ", ")})` else ""
	print(`{name}: {coveredCount}/{lineCount}{note}`)
end

assert(totalLines > 0, "src/shared has no lines to measure")
local percent = totalCovered / totalLines * 100
print(string.format("src/shared: %.1f%% of lines, minimum %d%%", percent, MINIMUM_PERCENT))
process.exit(if percent >= MINIMUM_PERCENT then 0 else 1)
