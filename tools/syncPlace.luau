--!strict
-- `lune run tools/syncPlace` copies the code in src into place/gamebatbo.rbxl, so the place plays the
-- latest code without Rojo. Everything else in the place stays. Close the place in Studio first.

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local PLACE = "place/gamebatbo.rbxl"
local LOCK = `{PLACE}.lock` -- Studio keeps this file while it has the place open
local BUILD = "syncPlace.rbxl" -- removed again below

assert(not fs.isFile(LOCK), `{PLACE} is open in Studio. Close it first, or saving there would undo this`)

local built = process.exec("rojo", { "build", "default.project.json", "--output", BUILD })
if not built.ok then
	if fs.isFile(BUILD) then
		fs.removeFile(BUILD)
	end
	print(built.stdout, built.stderr)
	error("rojo failed, so nothing was changed")
end
local buildContent = fs.readFile(BUILD)
fs.removeFile(BUILD)
local build = roblox.deserializePlace(buildContent)
local before = fs.readFile(PLACE)
local place = roblox.deserializePlace(before)

-- These hold other things too, so only what Rojo puts inside them is replaced.
local function isContainer(instance: any, parent: any): boolean
	return parent.ClassName == "DataModel" or instance.ClassName == "StarterPlayerScripts"
end

local function copyInto(from: any, to: any)
	for _, child in from:GetChildren() do
		local existing = to:FindFirstChild(child.Name)
		if isContainer(child, from) then
			copyInto(child, existing or (if to.ClassName == "DataModel" then to:GetService(child.ClassName) else nil))
		else
			if existing then
				existing:Destroy()
			end
			child:Clone().Parent = to
		end
	end
end

-- The text of every script Rojo manages, by its full name.
local function scriptsOf(root: any): { [string]: string }
	local scripts = {}
	for _, instance in root:GetDescendants() do
		if instance:IsA("LuaSourceContainer") then
			scripts[instance:GetFullName()] = instance.Source
		end
	end
	return scripts
end

-- How many objects of each name and class the map has, without what Rojo manages.
local function countMap(root: any): { [string]: number }
	local counts = {}
	for _, instance in root:GetDescendants() do
		local key = `{instance:GetFullName()} ({instance.ClassName})`
		if not instance:IsA("LuaSourceContainer") then
			counts[key] = (counts[key] or 0) + 1
		end
	end
	return counts
end

local mapBefore = countMap(place)
copyInto(build, place)
local content = roblox.serializePlace(place)

-- Checked before the only copy of the map is written over.
local written = roblox.deserializePlace(content)
local result = scriptsOf(written)
local count = 0
for name, source in scriptsOf(build) do
	assert(result[name] == source, `{name} was not copied, so nothing was changed`)
	count += 1
end
assert(count > 0, "rojo built no scripts, so nothing was changed")
local managed = countMap(build)
local mapAfter = countMap(written)
for key, number in mapBefore do
	assert(managed[key] or mapAfter[key] == number, `{key} would be lost, so nothing was changed`)
end

-- The checks above cannot see a property that Lune drops, so the old file is kept too.
local backup =
	`{assert(process.env.TEMP or process.env.TMPDIR, "no temporary folder for the backup")}/gamebatbo.backup.rbxl`
fs.writeFile(backup, before)
fs.writeFile(BUILD, content)
fs.move(BUILD, PLACE, true)
print(`The old place was copied to {backup}`)
print(`{PLACE} now has the {count} scripts of src`)
