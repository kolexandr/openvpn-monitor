local ubus = require("ubus")
local management = require("openvpn-monitor.ovpn_mon_management")

local Server_manager = {}

function Server_manager.init(conn, server_name, socket_name)
    if not socket_name or type(socket_name) ~= "string" then
        error("Failed to provide socket name")
    end

    if not server_name:match("^[%w_-]+$") or type(server_name) ~= "string" then
        error("Invalid server name")
    end

    local object_name = "openvpn." .. server_name

    conn:add({
        [object_name] = {
            clients = {
                function (req, msg)
                    local clients, err_message = management.get_status(socket_name)

                    if not clients then
                        conn:reply(req, {
                            result = false,
                            message = err_message
                        })
                        return
                    end

                    conn:reply(req, {
                        server = server_name,
                        result = clients
                    })
                end,
                {}
            },
            kick = {
                function (req, msg)
                    if type(msg.client) ~= "string" or msg.client == '' then
                        conn:reply(req, {
                            result = false
                        })
                        return
                    end

                    local response, err_message = management.kick(socket_name, msg.client)

                    if not response then
                        conn:reply(req, {
                            result = false,
                            message = err_message
                        })
                        return
                    end

                    conn:reply(req, {
                        server = server_name,
                        result = response
                    })
                end,
                {name = ubus.STRING}
            }
        }
    })
end


return Server_manager