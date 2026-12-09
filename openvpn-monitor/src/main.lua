#!/usr/bin/lua

local uloop = require("uloop")

local ubus = require("ubus")

local management = require("openvpn-monitor.management")

uloop.init()

local server_manager = require("openvpn-monitor.server_manager")

local conn = assert(ubus.connect(), "Failed to connect to ubus")

server_manager.init(conn, arg[1], arg[2])

-- management.get_status("/var/run/openvpn.inst1.sock")

-- management.kick("/var/run/openvpn.inst1.sock", "client1")

uloop.run()

conn:close()