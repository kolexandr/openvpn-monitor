local json = require("luci.jsonc")
local Parser = {}

local function split_fields(line)
    local fields = {}

    for field in (line .. "\t"):gmatch("(.-)\t")do
        table.insert(fields, field)
    end

    return fields
end

function Parser.parse_status(socket)
    -- might exceed 4096 bytes
    local response = ''
    local clients = {}
    while true do
        local chunk = socket:read(4096)
        if not chunk or chunk == '' then
            return nil
        end

        response = response .. chunk

        if response:find("\nEND\r\n") then
            break
        end
    end

    if not response then
        return nil
    end

    for line in response:gmatch("[^\r\n]+") do
        local fields = split_fields(line)
        if fields[1] == "CLIENT_LIST" then
            table.insert(clients, {
                client_name = fields[2],
                ip = fields[3],
                virtual_ip = fields[4],
                rx = tonumber(fields[6]),
                tx = tonumber(fields[7])
            })
        end
    end

    -- maybe separate file for json stringify
    local result = json.stringify(clients)
    print(result)
    -- return clients
end

function Parser.parse_command(socket)
    print("Parsed command")
    local response = ""

    while true do
        local chunk = socket:read(4096)
        if not chunk or chunk == '' then
            return nil, "Connection closed"
        end

        response = response .. chunk

        for line in response:gmatch("[^\r\n]+") do
            if line:match("^SUCCESS:") then
                print("true")
                return true, line
            elseif line:match("^ERROR:") then
                print("false")
                return false, line
            end
        end
    end

    if response:find("\nSUCCESS:") then
        print("success")
    elseif response:find("\nERROR:") then
        print("error")
    end
    -- local chunk = socket:read(4096)
    -- print(chunk)
    -- local response = ""

    -- while true do
    --     local chunk, err = socket:read(4096)

    --     if not chunk or chunk == "" then
    --         return nil, err
    --     end

    --     response = response .. chunk

    --     for line in response:gmatch("([^\r\n]+)\n") do
    --         if line:match("^SUCCESS:") then
    --             print(response)
    --             return true, line
    --         elseif line:match("^ERROR:") then
    --             print(response)
    --             return nil, line
    --         end
    --     end
    -- end
end

return Parser