local uloop = require("uloop")

local ubus = require("ubus")

local management = require("openvpn-monitor.src.management")

-- local server_manager = require("openvpn-monitor.src.server_manager")

-- local con = assert(ubus.connect(), "Failed to connect to ubus")

management.get_status("/var/run/openvpn.inst1.sock")

management.kick("/var/run/openvpn.inst1.sock", "client1")

-- uloop.run()

-- con:close()