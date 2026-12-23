params [["_targetIndex", 0, [0]], ["_module", objNull, [objNull, 0]], ["_unusedPos", [0,0,0], [[]]]];
if (!isServer) exitWith {[_targetIndex, _module, _unusedPos] remoteExec ["TAC_fnc_execQRFOrder", 2]; false};
if (!(_targetIndex isEqualType 0) || {_targetIndex < 0 || {_targetIndex != floor _targetIndex}}) exitWith {false};
private _targets = missionNamespace getVariable ["TAC_QRFTargets", []];
if (_targetIndex < 0 || _targetIndex >= count _targets) exitWith {false};
private _modules = (missionNamespace getVariable ["TAC_RegisteredModules", []]) select {
    !isNull _x && {_x getVariable ["TAC_ModuleDoctrine", ""] isEqualTo "QRF"}
};
if (_module isEqualType 0) then {
    private _moduleIndex = _module;
    if (_moduleIndex < 0 || _moduleIndex >= count _modules) exitWith {false};
    _module = _modules select _moduleIndex;
};
if (isNull _module || !(_module getVariable ["TAC_ModuleDoctrine", ""] isEqualTo "QRF")) then {
    if (count _modules == 0) exitWith {false};
    _module = _modules select 0;
};

private _target = _targets select _targetIndex;
{
    _x setVariable ["TAC_QRFReleased", true, true];
    _x setVariable ["TAC_QRFTargetPos", +(_target select 1), true];
} forEach (_module getVariable ["TAC_AssignedGroups", []]);

_targets deleteAt _targetIndex;
missionNamespace setVariable ["TAC_QRFTargets", _targets, true];
true
