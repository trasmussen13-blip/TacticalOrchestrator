/*
    Server-side Eden setup module initialization.
*/
params [["_logic", objNull, [objNull]], ["_units", [], [[]]], ["_activated", true, [true]]];
if (!isServer || isNull _logic || !_activated) exitWith {};

private _bridgeEnabled = _logic getVariable ["TAC_WebConfig_BridgeEnabled",
    _logic getVariable ["BridgeEnabled", true]
];
private _disableIngameUI = _logic getVariable ["TAC_WebConfig_DisableIngameUI",
    _logic getVariable ["DisableIngameUI", false]
];
private _port = _logic getVariable ["TAC_WebConfig_HttpPort",
    _logic getVariable ["HttpPort", 3000]
];
private _psk = _logic getVariable ["TAC_WebConfig_PreSharedKey",
    _logic getVariable ["PreSharedKey", ""]
];

if (!(_bridgeEnabled isEqualType true)) then {_bridgeEnabled = true};
if (!(_disableIngameUI isEqualType true)) then {_disableIngameUI = false};
if (!(_port isEqualType 0)) then {_port = parseNumber str _port};
_port = (_port max 1) min 65535;
if (!(_psk isEqualType "") || {_psk isEqualTo ""}) then {_psk = "CHANGE_ME_1234"};

missionNamespace setVariable ["TAC_DisableIngameUI", _disableIngameUI, true];
missionNamespace setVariable ["TAC_WebBridgeEnabled", _bridgeEnabled, true];

if (!_bridgeEnabled) exitWith {};

{
    private _curatorUnit = getAssignedCuratorUnit _x;
    if (!isNull _curatorUnit && isPlayer _curatorUnit) then {
        missionNamespace setVariable ["TAC_WebBridgePort", _port, owner _curatorUnit];
        missionNamespace setVariable ["TAC_WebBridgePSK", _psk, owner _curatorUnit];
    };
} forEach allCurators;
