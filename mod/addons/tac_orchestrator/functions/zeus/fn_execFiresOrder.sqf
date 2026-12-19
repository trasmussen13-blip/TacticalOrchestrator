params [["_targetIndex", 0, [0]], ["_module", objNull, [objNull, ""]], ["_rounds", 6, [0]]];
if (!isServer) exitWith {[_targetIndex, _module, _rounds] remoteExec ["TAC_fnc_execFiresOrder", 2]; false};
private _targets = missionNamespace getVariable ["TAC_FireSupportTargets", []];
if (_targetIndex < 0 || _targetIndex >= count _targets) exitWith {false};
private _target = _targets select _targetIndex;

private _modules = (missionNamespace getVariable ["TAC_RegisteredModules", []]) select {
    !isNull _x && {_x getVariable ["TAC_ModuleDoctrine", ""] isEqualTo "FIRES"}
};
if (_module isEqualType "") then {_module = objNull};
if (!isNull _module && {_module getVariable ["TAC_ModuleDoctrine", ""] isEqualTo "FIRES"}) then {_modules = [_module]};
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
