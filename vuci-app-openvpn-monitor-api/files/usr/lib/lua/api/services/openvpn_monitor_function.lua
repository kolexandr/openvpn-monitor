local FunctionService = require("api/FunctionService")
local ubus = require('ubus')

local OpenVPN_function = FunctionService:new()

-- GET /api/vpnmonitor/clients
function OpenVPN_function:GET_TYPE_clients()
	local server = self.query_parameters.server
	if type(server)~="string" or not server:match("^[%w_-]+$") then
		self:add_critical_error(100, "Invalid server name")
		return self:ResponseOK({})
	end

	local conn = ubus.connect()
	if not conn then
		self:add_critical_error(100, "Failed to connect to ubus")
		return self:ResponseOK({})
	end

	local response = conn:call("openvpn." .. server, "clients", {})

	if not response then
		self:add_critical_error(100, "Server does not exist or is unavailable")
		conn:close()
		return self:ResponseOK({})
	end

	conn:close()

	return self:ResponseOK({
		clients = response
	})
end

-- GET /api/vpnmonitor/servers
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

-- POST /api/vpnmonitor/actions/kick
function OpenVPN_function:Kick()
	local client = self.arguments.data.client
	local server = self.arguments.data.server

	if not client or client == "" then
		self:add_critical_error(100, "Client name is not provided")
		return self:ResponseOK({})
	end

	if type(server) ~= "string" or not server:match("^[%w_-]+$") then
		self:add_critical_error(100, "Invalid server name")
		return self:ResponseOK({})
	end

	local conn = ubus.connect()
	if not conn then
		self:add_critical_error(100, "Failed to connect to ubus")
		return self:ResponseOK({})
	end

	local response = conn:call("openvpn." .. server, "kick", {client = client})

	conn:close()

	if not response then
		self:add_critical_error(100, "Server does not exist or is unavailable")
		return self:ResponseOK({})
	end

	if response.result ~= true then
		self:add_critical_error(100, "Failed to disconnect from the server")
		return self:ResponseOK({})
	end

	return self:ResponseOK({action = "success"})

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

return OpenVPN_function
