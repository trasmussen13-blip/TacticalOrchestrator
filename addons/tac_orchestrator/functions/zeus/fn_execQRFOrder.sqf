params [["_targetIndex", 0, [0]], ["_moduleIndex", 0, [0]]];
if (!isServer) exitWith {
    [_targetIndex, _moduleIndex] remoteExec ["TAC_fnc_execQRFOrder", 2];
    false
};
private _targets = missionNamespace getVariable ["TAC_QRFTargets", []];
if (_targetIndex < 0 || _targetIndex >= count _targets) exitWith {false};
private _modules = (missionNamespace getVariable ["TAC_RegisteredModules", []]) select {
    !isNull _x && {_x getVariable ["TAC_ModuleDoctrine", ""] isEqualTo "QRF"}
};
if (_moduleIndex < 0 || _moduleIndex >= count _modules) exitWith {false};

private _target = _targets select _targetIndex;
private _module = _modules select _moduleIndex;
{
    _x setVariable ["TAC_QRFReleased", true, true];
    _x setVariable ["TAC_QRFTargetPos", +(_target select 1), true];
} forEach (_module getVariable ["TAC_AssignedGroups", []]);

_targets deleteAt _targetIndex;
missionNamespace setVariable ["TAC_QRFTargets", _targets, true];
true
