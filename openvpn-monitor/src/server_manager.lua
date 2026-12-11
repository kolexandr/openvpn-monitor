local ubus = require("ubus")
local uci = require("uci")
local management = require("openvpn-monitor.management")

local Server_manager = {}

function Server_manager.init(conn, server_name, socket_name)
    if not socket_name or type(socket_name) ~= "string" then
        error("Failed to provide socket name")
    end

    if not server_name:match("^[%w_-]+$") or type(server_name) ~= "string" then
        error("Invalid server name")
    end
    
    local path = socket_name:match("^(%S+)%s+unix%s*$")
    
    if not path then
        error("Invalid management socket")
    end

    local object_name = "openvpn." .. server_name

    -- conn:subscribe(object, callback)

    conn:add({
        [object_name] = {
            info = {
                function (req, msg)
                    local clients = management.get_status(path)

                    if not clients then
                        conn:reply(req, {
                            result = "false"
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
                    if type(msg.name) ~= "string" or msg.name == '' then
                        conn:reply(req, {
                            result = "false"
                        })
                        return
                    end

                    local response = management.kick(path, msg.name)

                    if not response then
                        conn:reply(req, {
                            result = "false"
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