local Parser = {}

function Parser.parse_status(socket)
    local response = ''
    while true do
        local chunk = socket:read(4096)
        if not chunk and chunk == '' then
            return nil
        end

        response = response .. chunk

        if response:find("\nEND\r\n") then
            break
        end
    end
    print(response)
end

function Parser.parse_command(socket)
    local response = ""

    while true do
        local chunk, err = socket:read(4096)

        if not chunk or chunk == "" then
            return nil, err
        end

        response = response .. chunk

        for line in response:gmatch("([^\r\n]+)\n") do
            if line:match("^SUCCESS:") then
                return true, line
            elseif line:match("^ERROR:") then
                return nil, line
            end
        end
    end
end

return Parser