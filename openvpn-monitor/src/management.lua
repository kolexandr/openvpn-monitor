local nixio = require("nixio")
local parser = require("openvpn-monitor.parser")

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

    -- success, result, parse_err
    local success, result = pcall(parse_response, sock)

    sock:close()

    if not success then
        -- result
        return nil
    end

    return result
end

function Management.get_status(path)
    return execute_command(path, "status 3", parser.parse_status)
end

-- Check if kick is successful and then print
function Management.kick(path, client)
    if type(client) ~= "string" or client == "" or client:find("[%c]") then
        return nil, "Invalid client"
    end

    return execute_command(path, "kill " .. client, parser.parse_command)
end

return Management