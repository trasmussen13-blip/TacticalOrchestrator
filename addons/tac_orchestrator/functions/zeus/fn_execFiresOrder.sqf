params [["_targetIndex", 0, [0]], ["_rounds", 6, [0]]];
if (!isServer) exitWith {
    [_targetIndex, _rounds] remoteExec ["TAC_fnc_execFiresOrder", 2];
    false
};
private _targets = missionNamespace getVariable ["TAC_FireSupportTargets", []];
if (_targetIndex < 0 || _targetIndex >= count _targets) exitWith {false};
private _target = _targets select _targetIndex;

private _modules = (missionNamespace getVariable ["TAC_RegisteredModules", []]) select {
    !isNull _x && {_x getVariable ["TAC_ModuleDoctrine", ""] isEqualTo "FIRES"}
};
{
    {
        _x setVariable ["TAC_FiresAssignedPos", +(_target select 1), true];
        _x setVariable ["TAC_FiresRounds", (_rounds max 1), true];
        _x setVariable ["TAC_FiresAuthorized", true, true];
    } forEach (_x getVariable ["TAC_AssignedGroups", []]);
} forEach _modules;

_targets deleteAt _targetIndex;
missionNamespace setVariable ["TAC_FireSupportTargets", _targets, true];
true
