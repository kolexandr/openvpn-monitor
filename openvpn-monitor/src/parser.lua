local Parser = {}

local function split_fields(line)
    local fields = {}

    for field in (line .. "\t"):gmatch("(.-)\t")do
        table.insert(fields, field)
    end

    return fields
end

-- Write better error handling
function Parser.parse_status(socket)
    local response = ''
    local clients = {}
    while true do
        local chunk = socket:read(4096)
        if not chunk or chunk == '' then
            return nil, "Chunk is empty"
        end

        response = response .. chunk

        if response:find("\nEND\r\n") then
            break
        end
    end

    if not response then
        return nil, "Failed to recognize any text"
    end

    for line in response:gmatch("[^\r\n]+") do
        local fields = split_fields(line)
        if not fields then
            return nil, "Failed to split fields"
        end 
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

    return clients
end

-- Write better error handling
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
                return true, "Successfully executed command"
            elseif line:match("^ERROR:") then
                return false, "Failed to execute command"
            end
        end
    end
end

return Parser