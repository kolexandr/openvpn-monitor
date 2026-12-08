local nixio = require("nixio")

local sock = assert(nixio.socket("unix", "stream"))

assert(sock:connect("/var/run/openvpn.inst1.sock"))

print("Successfully connected to openvpn socket!")

assert(sock:write("status 3\n"))

local response = ''

while true do
    local chunk = sock:read(4096)

    if not chunk or chunk == '' then
        break
    end

    response = response .. chunk

    if response:find('\nEND\r?\n') then
        break
    end
end

print(response)

assert(sock:write("kill client1"), "Failed to disconnect client1")

while true do
    local chunk = sock:read(4096)

    if not chunk or chunk == '' then
        break
    end

    response = response .. chunk

    if response:find('\nEND\r?\n') then
        break
    end
end

print(response)

assert(sock:write());

sock:close()