local FunctionService = require("api/FunctionService")
local ubus = require('ubus')

local OpenVPN_function = FunctionService:new()



-- GET /api/openvpn-monitor/info
function OpenVPN_function:GET_TYPE_info()
	-- Validate paramater value against stric pattern, may cause injection
	local server_name = self.query_parameters.server_name
	if type(server_name)~="string" or server_name == "" then
		self:add_critical_error(100, "Failed to provide server name")
		return self:ResponseOK({})
	end

	local conn = ubus.connect()
	if not conn then
		self:add_critical_error(100, "Failed to connect to ubus")
		return self:ResponseOK({})
	end

	local response = conn:call("openvpn." .. server_name, "info", {})

	if not response then
		self:add_error(100, "Failed to retrieve info from the server")
		conn:close()
		return self:ResponseOK({})
	end

	conn:close()

	return self:ResponseOK({
		result = response
	})
end

-- GET /api/openvpn-monitor/servers
function OpenVPN_function:GET_TYPE_servers()
	local conn = ubus.connect()
	if not conn then
		self:add_critical_error(100, "Failed to connect to ubus")
		return self:ResponseOK({})
	end

	local response = conn:call("service", "list", {name = "openvpn-monitor"})

	if not response then
		conn:close()
		self:add_error(100, "Failed to retrieve currently running servers")
		conn:close()
		return self:ResponseOK({})
	end

	conn:close()

	return self:ResponseOK({
		result = response
	})
end

-- POST /api/OpenVPN_function_f/actions/test
-- local test_action = OpenVPN_function:action("test", OpenVPN_function.TestAction)

-- 	local name = test_action:option("name")
-- 		name.require = true
-- 		name.maxlength = 256

-- 	local custom = test_action:option("custom")
-- 		function custom:validate(value)
-- 			-- Here you can write a custom validation for this field
-- 			if value == "value error" then
-- 				return false, "OpenVPN_function error message"
-- 			end
-- 			return true
-- 		end

-- function OpenVPN_function:UPLOAD_init()
-- 	local location = "/tmp/%s"

-- 	local function handle_request(upload_request)
-- 		if #upload_request.files > 1 then
-- 			return false, { code = 5, error = "Only uploading a single file is allowed", source = "filename" }
-- 		end

-- 		local file = upload_request.files[1]
-- 		file.location = string.format(location, file.filename)
-- 		return true
-- 	end

-- 	return { handle_request = handle_request }
-- end

-- function OpenVPN_function:UPLOAD_after_upload_hook(upload_request)
-- 	local path = upload_request.files[1].location
-- 	-- Do something after upload, must return file path
-- 	return { path = path }
-- end

return OpenVPN_function
