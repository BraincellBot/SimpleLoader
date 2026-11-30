-----------------------------
-- SERVICES --
-----------------------------

-----------------------------
-- DEPENDENCIES --
-----------------------------

-----------------------------
-- TYPES --
-----------------------------

-----------------------------
-- VARIABLES --
-----------------------------
local SimpleLoader = {}

-- CONSTANTS --
const DEFAULT_PREFIX = "SimpleLoader"

-----------------------------
-- PRIVATE FUNCTIONS --
-----------------------------

local function getModules(folders)
	local modules = {}

	for _, folder in folders do
		for _, descendant in folder:GetDescendants() do
			if descendant:IsA("ModuleScript") and descendant ~= script then
				table.insert(modules, descendant)
			end
		end
	end

	return modules
end

-----------------------------
-- PUBLIC FUNCTIONS --
-----------------------------

function SimpleLoader.Load(folders, prefix)
	prefix = "[" .. (prefix or DEFAULT_PREFIX) .. "]"

	if typeof(folders) == "Instance" then
		folders = { folders }
	end

	-- require everything first, so modules can safely require each other
	local loaded = {}
	for _, moduleScript in getModules(folders) do
		local success, result = pcall(require, moduleScript)
		if success then
			table.insert(loaded, { Script = moduleScript, Module = result })
		else
			warn(prefix .. " Failed to load " .. moduleScript:GetFullName() .. ": " .. tostring(result))
		end
	end

	-- call :Setup() on every module that has it
	for _, entry in loaded do
		local module = entry.Module
		if type(module) == "table" and type(module.Setup) == "function" then
			local success, err = pcall(module.Setup, module)
			if not success then
				warn(prefix .. " Setup failed in " .. entry.Script:GetFullName() .. ": " .. tostring(err))
			end
		end
	end
end

-----------------------------
-- HANDLERS --
-----------------------------

-----------------------------
-- MAIN --
-----------------------------
return SimpleLoader