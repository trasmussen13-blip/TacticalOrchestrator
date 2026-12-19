params [["_logic", objNull, [objNull]], ["_message", "", [""]]];
if (_message isEqualTo "") exitWith {};

if (!isNull _logic) then {
    private _last = _logic getVariable ["TAC_LastAlertTime", -45];
    if ((serverTime - _last) < 45) exitWith {};
    _logic setVariable ["TAC_LastAlertTime", serverTime, true];
};

[_message] remoteExec ["TAC_fnc_clientZeusToast", 0, false];
