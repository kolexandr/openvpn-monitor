local nixio = require("nixio")
local parser = require("openvpn-monitor.ovpn_mon_parser")

local Management = {}

local function execute_command(path, command, parse_response)
    local sock, err = nixio.socket("unix", "stream")

    if not sock then
        return nil, err
    end

    local status, err = sock:connect(path)

    if not status then
        sock:close()
        return nil, err
    end

    local written, err = sock:write(command .. "\n")

    if not written then
        sock:close()
        return nil, err
    end

    local success, result, parse_err = pcall(parse_response, sock)

    sock:close()

    if not success or not result then
        return nil, parse_err
    end

    return result, parse_err
end

function Management.get_status(path)
    return execute_command(path, "status 3", parser.parse_status)
end

function Management.kick(path, client)
    if type(client) ~= "string" or #client == 0 or #client > 100 or not client:match("^[%w_.-]+$") then
        return nil, "Invalid client name"
    end

    return execute_command(path, "kill " .. client, parser.parse_command)
end

return Management