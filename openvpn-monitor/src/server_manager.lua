local ubus = require("ubus")
local uci = require("uci")
local management = require("openvpn-monitor.management")

local Server_manager = {}

function Server_manager.init(conn, server_name, socket_name)
    -- local server_name = arg[1]
    -- local socket_name = arg[2]
    local path = socket_name:match("^(%S+)%s+unix%s*$")
    print(path)

    if not server_name then
        error("Server name is required")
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