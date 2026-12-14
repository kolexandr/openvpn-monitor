# OpenVPN server monitoring

Contains 2 packages - one is the general service, the second one is handling API endpoints 

## Architecture

### openvpm-monitor

main.lua - is the main starting point of the program (connects ubus and starts service)

management.lua - communicates through openvpn management interface (status, kick)

server_manager.lua - manages ubus exposure and method calls

parser.lua - parses output of the management interface into structured representation

### openvpn_monitor_function.lua

### API Endpoints
```
GET /api/vpnmonitor/servers - retrieve number of running servers and their names
```

```
GET /api/vpnmonitor/info?server='example' - retrieve information about clients and their information of specific server
```

```
POST /api/vpnmonitor/actions/kick
    BODY:
        {
            "data":{"server":"example_server", "client":"example_client"}
        }

```

## Additional

-All services starts only after corresponding openvpn server has started

-Supports multiple instances of running servers

-Reacts on changes in openvpn configuration file

-Creates socket to communicate with the server's management interface