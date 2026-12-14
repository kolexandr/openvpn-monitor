#!/usr/bin/lua

local uloop = require("uloop")

local ubus = require("ubus")

uloop.init()

local server_manager = require("openvpn-monitor.ovpn_mon_server_manager")

local conn = assert(ubus.connect(), "Failed to connect to ubus")

server_manager.init(conn, arg[1], arg[2])

uloop.run()

conn:close()