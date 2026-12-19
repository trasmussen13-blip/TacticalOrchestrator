params [["_reporterGroup", grpNull, [grpNull]], ["_enemyGroup", grpNull, [grpNull]], ["_logQRF", false, [false]], ["_logFires", false, [false]], ["_role", "CONTACT", [""]]];
if (isNull _enemyGroup) exitWith {};

private _enemies = units _enemyGroup select {alive _x};
if (count _enemies == 0) exitWith {};
private _enemyPos = getPosATL (leader _enemyGroup);
if (_enemyPos isEqualTo [0,0,0]) exitWith {};

if (isNil "TAC_QRFTargets") then {missionNamespace setVariable ["TAC_QRFTargets", [], true]};
if (isNil "TAC_FireSupportTargets") then {missionNamespace setVariable ["TAC_FireSupportTargets", [], true]};

if (_logQRF) then {
    private _found = false;
    {
        if ((_x select 1) distance2D _enemyPos < 300) exitWith {_found = true};
    } forEach (missionNamespace getVariable ["TAC_QRFTargets", []]);
    if (!_found) then {
        private _entry = [_enemyGroup, _enemyPos, serverTime, _reporterGroup];
        missionNamespace setVariable ["TAC_QRFTargets", (missionNamespace getVariable "TAC_QRFTargets") + [_entry], true];
        private _owner = _reporterGroup getVariable ["TAC_OwnerModule", objNull];
        [_owner, format ["QRF request: %1 at %2", _role, mapGridPosition _enemyPos]] call TAC_fnc_notifyZeusReport;
    };
};

if (_logFires) then {
    private _found = false;
    {
        if ((_x select 1) distance2D _enemyPos < 300) exitWith {_found = true};
    } forEach (missionNamespace getVariable ["TAC_FireSupportTargets", []]);
    if (!_found) then {
        private _entry = [_enemyGroup, _enemyPos, serverTime, _role, count _enemies];
        missionNamespace setVariable ["TAC_FireSupportTargets", (missionNamespace getVariable "TAC_FireSupportTargets") + [_entry], true];
        private _owner = _reporterGroup getVariable ["TAC_OwnerModule", objNull];
        [_owner, format ["Fire support target: %1, %2 enemies", _role, count _enemies]] call TAC_fnc_notifyZeusReport;
    };
};
