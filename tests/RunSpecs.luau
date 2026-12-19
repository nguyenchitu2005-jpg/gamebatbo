--!strict
-- Runs the named specs and returns how many tests failed. Works under Lune and the plain Luau CLI.
-- A spec is a module returning `{ [test name]: () -> () }`.

return function(specNames: { string }): number
	local passed, failed = 0, 0

	local function runTest(name: string, test: () -> ())
		local ok, message = pcall(test)
		if ok then
			passed += 1
		else
			failed += 1
			print(`FAIL {name}\n     {tostring(message)}`)
		end
	end

	for _, specName in specNames do
		runTest(`{specName}: loads`, function()
			local spec: { [string]: () -> () } = (require :: any)(`./{specName}.spec`)
			local names = {}
			for name in spec do
				table.insert(names, name)
			end
			assert(#names > 0, "spec has no tests")
			table.sort(names)
			for _, name in names do
				runTest(`{specName}: {name}`, spec[name])
			end
		end)
	end

	print(`{passed} passed, {failed} failed`)
	-- Nothing ran is a failure too, or a wrong path would look green.
	return if passed == 0 then math.max(failed, 1) else failed
end
