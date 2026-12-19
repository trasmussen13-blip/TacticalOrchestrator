params [["_module", objNull, [objNull]], ["_order", "MAIN_EFFORT", [""]], ["_targetPos", [], [[]]]];
if (!isServer) exitWith {[_module, _order, _targetPos] remoteExec ["TAC_fnc_execSectorOrder", 2]; false};

if (_order isEqualTo "FALLBACK") exitWith {
    private _modules = (missionNamespace getVariable ["TAC_RegisteredModules", []]) select {
        !isNull _x && {
            (_x getVariable ["TAC_ModuleDoctrine", ""]) in ["FALLBACK", "DEFENSE_IN_DEPTH"]
        }
    };
    if (!isNull _module) then {
        if ((_module getVariable ["TAC_ModuleDoctrine", ""]) in ["FALLBACK", "DEFENSE_IN_DEPTH"]) then {
            _modules = [_module];
        };
    };
    {
        {
            _x setVariable ["TAC_FallbackTriggered", true, true];
            private _ownerModule = _x getVariable ["TAC_OwnerModule", objNull];
            if ((_ownerModule getVariable ["TAC_ModuleDoctrine", ""]) isEqualTo "DEFENSE_IN_DEPTH") then {
                _x setVariable ["TAC_DIDFallbackRequested", true, true];
            };
        } forEach (_x getVariable ["TAC_AssignedGroups", []]);
    } forEach _modules;
    true
};

if (count _targetPos < 2) exitWith {false};
if (count _targetPos < 2 && !isNull _module) then {
    _targetPos = getPosATL _module;
};
if (count _targetPos < 2) exitWith {false};

private _modules = (missionNamespace getVariable ["TAC_RegisteredModules", []]) select {
    !isNull _x && {_x getVariable ["TAC_ModuleDoctrine", ""] isEqualTo "MAIN_EFFORT"}
};
if (!isNull _module && {_module getVariable ["TAC_ModuleDoctrine", ""] isEqualTo "MAIN_EFFORT"}) then {
    _modules = [_module];
};
{
    {
        _x setVariable ["TAC_METargetPos", +_targetPos, true];
        _x setVariable ["TAC_MEActivated", true, true];
    } forEach (_x getVariable ["TAC_AssignedGroups", []]);
} forEach _modules;
true
