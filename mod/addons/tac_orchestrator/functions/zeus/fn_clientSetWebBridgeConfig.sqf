params [["_port", 3000, [0]], ["_psk", "", [""]]];
if (!hasInterface) exitWith {};
if (!isServer && {remoteExecutedOwner != 2}) exitWith {};
if (_port < 1 || {_port > 65535} || {_port != floor _port} || {_psk isEqualTo ""}) exitWith {};

missionNamespace setVariable ["TAC_WebBridgePort", _port];
missionNamespace setVariable ["TAC_WebBridgePSK", _psk];
