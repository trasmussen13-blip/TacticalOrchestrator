params [["_targetPos", [], [[]]], ["_order", "MAIN_EFFORT", [""]]];
if (!isServer) exitWith {
    [_targetPos, _order] remoteExec ["TAC_fnc_execSectorOrder", 2];
    false
};

if (_order isEqualTo "FALLBACK") exitWith {
    private _modules = (missionNamespace getVariable ["TAC_RegisteredModules", []]) select {
        !isNull _x && {
            _x getVariable ["TAC_ModuleDoctrine", ""] isEqualTo "FALLBACK"
        }
    };
    {
        {
            _x setVariable ["TAC_FallbackTriggered", true, true];
        } forEach (_x getVariable ["TAC_AssignedGroups", []]);
    } forEach _modules;
    true
};

if (count _targetPos < 2) exitWith {false};
private _modules = (missionNamespace getVariable ["TAC_RegisteredModules", []]) select {
    !isNull _x && {_x getVariable ["TAC_ModuleDoctrine", ""] isEqualTo "MAIN_EFFORT"}
};
{
    {
        _x setVariable ["TAC_METargetPos", +_targetPos, true];
        _x setVariable ["TAC_MEActivated", true, true];
    } forEach (_x getVariable ["TAC_AssignedGroups", []]);
} forEach _modules;
true
