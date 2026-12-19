--!strict
-- A deep copy that cannot be changed: writing to it, at any depth, is an error.

local function frozenCopy<T>(value: T): T
	local original: any = value
	if type(original) ~= "table" then
		return original
	end
	local copy: any = {}
	for key, child in original do
		copy[key] = frozenCopy(child)
	end
	return table.freeze(copy)
end

return frozenCopy
