if (!hasInterface) exitWith {};

private _qrf = missionNamespace getVariable ["TAC_QRFTargets", []];
private _fires = missionNamespace getVariable ["TAC_FireSupportTargets", []];
private _qrfNames = _qrf apply {
    format ["QRF %1: %2", _forEachIndex + 1, mapGridPosition (_x select 1)]
};
private _fireNames = _fires apply {
    format ["Fires %1: %2", _forEachIndex + 1, mapGridPosition (_x select 1)]
};
private _qrfModules = (missionNamespace getVariable ["TAC_RegisteredModules", []]) select {
    !isNull _x && {_x getVariable ["TAC_ModuleDoctrine", ""] isEqualTo "QRF"}
};
private _qrfModuleNames = _qrfModules apply {format ["QRF Module %1", _forEachIndex + 1]};

if (_qrfNames isEqualTo []) then {_qrfNames = ["No active QRF requests"];};
if (_qrfModuleNames isEqualTo []) then {_qrfModuleNames = ["No QRF modules"];};
if (_fireNames isEqualTo []) then {_fireNames = ["No fire support targets"];};

if (!isNil "zen_dialog_fnc_create") then {
    [
        "Tactical Command Board",
        [
            ["COMBO", "QRF request", [_qrfNames, _qrfNames, 0]],
            ["COMBO", "QRF module", [_qrfModuleNames, _qrfModuleNames, 0]],
            ["COMBO", "Fire support target", [_fireNames, _fireNames, 0]],
            ["EDIT", "Fire rounds", ["6"]],
            ["COMBO", "Sector action", [["MAIN_EFFORT", "FALLBACK"], ["MAIN_EFFORT", "FALLBACK"], 0]],
            ["EDIT", "Sector target grid / 0,0", [""]]
        ],
        {
            params ["_values"];
            _values params ["_qrfName", "_qrfModuleName", "_fireName", "_rounds", "_sectorAction", "_grid"];
            private _qrfIndex = (missionNamespace getVariable ["TAC_QRFTargets", []]) findIf {
                format ["QRF %1: %2", _forEachIndex + 1, mapGridPosition (_x select 1)] isEqualTo _qrfName
            };
            if (_qrfIndex >= 0) then {
                private _modules = (missionNamespace getVariable ["TAC_RegisteredModules", []]) select {
                    !isNull _x && {_x getVariable ["TAC_ModuleDoctrine", ""] isEqualTo "QRF"}
                };
                private _moduleIndex = _qrfModuleNames find _qrfModuleName;
                if (_moduleIndex >= 0 && {_moduleIndex < count _modules}) then {
                    [_qrfIndex, _moduleIndex] call TAC_fnc_execQRFOrder;
                };
            };
            private _fireIndex = (missionNamespace getVariable ["TAC_FireSupportTargets", []]) findIf {
                format ["Fires %1: %2", _forEachIndex + 1, mapGridPosition (_x select 1)] isEqualTo _fireName
            };
            if (_fireIndex >= 0) then {[ _fireIndex, objNull, parseNumber _rounds] call TAC_fnc_execFiresOrder};

            private _pos = if (_grid isEqualTo "") then {[]} else {[_grid] call BIS_fnc_gridToPos};
            if (_sectorAction isEqualTo "FALLBACK") then {
                [objNull, "FALLBACK", []] call TAC_fnc_execSectorOrder;
            } else {
                if (count _pos >= 2) then {[objNull, "MAIN_EFFORT", _pos] call TAC_fnc_execSectorOrder};
            };
        },
        {},
        []
    ] call zen_dialog_fnc_create;
} else {
    private _text = "<t size='1.2'>TACTICAL COMMAND BOARD</t><br/>";
    _text = _text + format ["QRF requests: %1<br/>Fire targets: %2<br/>QRF modules: %3<br/>", count _qrf, count _fires, count _qrfModules];
    _text = _text + "Use TAC_fnc_execQRFOrder, TAC_fnc_execFiresOrder or TAC_fnc_execSectorOrder.";
    hintSilent parseText _text;
};
