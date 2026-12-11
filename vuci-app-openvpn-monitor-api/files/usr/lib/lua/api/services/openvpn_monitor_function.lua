local FunctionService = require("api/FunctionService")
local ubus = require('ubus')

local OpenVPN_function = FunctionService:new()



-- GET /api/openvpn-monitor/info
function OpenVPN_function:GET_TYPE_info()
	local server_name = self.query_parameters.server_name
	if type(server_name)~="string" or not server_name:match("^[%w_-]+$") then
		self:add_critical_error(100, "Invalid server name")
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
		clients = response
	})
end

-- GET /api/openvpn-monitor/servers
function OpenVPN_function:GET_TYPE_servers()
	local conn = ubus.connect()
	if not conn then
		self:add_critical_error(100, "Failed to connect to ubus")
		return self:ResponseOK({})
	end

	local objects = conn:objects()
	local servers = {}

	for _, object in pairs(objects) do
		if type(object) == "string" then
			local name = object:match("^openvpn%.([%w_-]+)$")

			if name then
				table.insert(servers, name)
			end
		end
	end

	conn:close()

	table.sort(servers)

	return self:ResponseOK({
		count = #servers,
		servers = servers
	})
end

	-- local response = conn:call("service", "list", {name = "openvpn-monitor"})

	-- if not response then
	-- 	conn:close()
	-- 	self:add_error(100, "Failed to retrieve currently running servers")
	-- 	return self:ResponseOK({})
	-- end

	-- conn:close()

	-- return self:ResponseOK({
	-- 	action = response
	-- })
-- end


function OpenVPN_function:Kick()
	local client = self.arguments.data.client
	local server = self.arguments.data.server

	if not client or client == "" then
		self:add_error(100, "Client name is not provided")
		return self:ResponseOK({})
	end

	if type(server) ~= "string" or not server:match("^[%w_-]+$") then
		self:add_error(100, "Invalid server name")
		return self:ResponseOK({})
	end

	local conn = ubus.connect()
	if not conn then
		self:add_critical_error(100, "Failed to connect to ubus")
		return self:ResponseOK({})
	end

	local response = conn:call("openvpn." .. server, "kick", {name = client})

	if not response then
		conn:close()
		self:add_error(100, "Failed to mmake ubus call")
		return self:ResponseOK({})
	end

	conn:close()

	return self:ResponseOK({action = response})

end


local kick_action = OpenVPN_function:action("kick", OpenVPN_function.Kick)

local name_option = kick_action:option("client")
local server_option = kick_action:option("server")

name_option.require = true
server_option.require = true

name_option.maxlength = 100
name_option.minlength = 1

server_option.maxlength = 30
server_option.minlength = 1

-- local name_option = 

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
