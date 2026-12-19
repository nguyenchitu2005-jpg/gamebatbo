--!strict
-- Started by tools/coverage.luau under the Luau CLI, which passes the spec names as arguments.

local runSpecs = require("./RunSpecs")

if runSpecs({ ... }) > 0 then
	error("tests failed")
end
