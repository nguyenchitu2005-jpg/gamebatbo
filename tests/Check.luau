--!strict
-- Assertions shared by every spec. No `@lune/...` here: specs also run under the Luau CLI for coverage.

local Check = {}

local function describe(value: any): string
	if type(value) ~= "table" then
		return if type(value) == "string" then `"{value}"` else tostring(value)
	end
	local keys = {}
	for key in value do
		table.insert(keys, key)
	end
	table.sort(keys, function(a, b)
		return tostring(a) < tostring(b)
	end)
	local parts = {}
	for _, key in keys do
		table.insert(parts, `{tostring(key)}={describe(value[key])}`)
	end
	return `\{{table.concat(parts, ", ")}\}`
end

local function isDeepEqual(a: any, b: any): boolean
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for key, value in a do
		if not isDeepEqual(value, b[key]) then
			return false
		end
	end
	for key in b do
		if a[key] == nil then
			return false
		end
	end
	return true
end

function Check.copy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local result = {}
	for key, child in value do
		result[key] = Check.copy(child)
	end
	return result
end

function Check.equal(actual: any, expected: any, label: string?)
	if not isDeepEqual(actual, expected) then
		error(`{label or "value"}: expected {describe(expected)}, got {describe(actual)}`, 2)
	end
end

function Check.throws(action: () -> (), label: string)
	if pcall(action) then
		error(`{label}: expected an error`, 2)
	end
end

-- The shared rule for every operation on a profile: a rejection changes nothing (BR2.2).
function Check.rejects(profile: any, reason: string, operation: (profile: any) -> any, label: string)
	local before = Check.copy(profile)
	Check.equal(operation(profile), { ok = false, reason = reason }, label)
	Check.equal(profile, before, `{label}: profile after rejection`)
end

return Check
