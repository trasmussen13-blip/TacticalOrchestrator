params [["_logic", objNull, [objNull]], ["_synced", [], [[]]], ["_activated", true, [true]]];
if (!isServer || isNull _logic || !_activated) exitWith {};
if (_logic getVariable ["TAC_Initialized", false]) exitWith {};
_logic setVariable ["TAC_Initialized", true, true];

private _configuredDoctrine = getText (configFile >> "CfgVehicles" >> typeOf _logic >> "TAC_ModuleDoctrine");
private _doctrine = _logic getVariable ["TAC_ModuleDoctrine", _configuredDoctrine];
if (_doctrine isEqualTo "") then {_doctrine = "SECURITY"};

private _zone = objNull;
private _groups = [];
{
    if (_x isKindOf "EmptyDetector") then {_zone = _x};
    if (_x isKindOf "Logic") then {
        // Direct module-to-module sync is ignored.
    } else {
        private _group = group _x;
        if (!isNull _group && {!(_group in _groups)}) then {_groups pushBack _group};
    };
} forEach _synced;

private _zoneDoctrines = ["SECURITY", "GARRISON", "RECON", "SCREEN", "DEFENSE_IN_DEPTH"];
if (isNull _zone && {_doctrine in _zoneDoctrines}) then {
    private _configuredRadius = getNumber (configFile >> "CfgVehicles" >> typeOf _logic >> "TAC_ModuleZoneRadius");
    private _radius = _logic getVariable ["TAC_ModuleZoneRadius", _configuredRadius];
    if (!(_radius isEqualType 0) || {_radius <= 0}) then {_radius = 400};
    _zone = createTrigger ["EmptyDetector", getPosATL _logic, true];
    _zone setTriggerArea [_radius, _radius, 0, false];
    _zone setVariable ["TAC_AutoZone", true, true];
    _logic setVariable ["TAC_AutoZone", _zone, true];
    _logic addEventHandler ["Deleted", {
        params ["_logic"];
        private _autoZone = _logic getVariable ["TAC_AutoZone", objNull];
        if (!isNull _autoZone) then {deleteVehicle _autoZone};
    }];
};

_logic setVariable ["TAC_ModuleDoctrine", _doctrine, true];
_logic setVariable ["TAC_AssignedZone", _zone, true];
_logic setVariable ["TAC_AssignedPoint", getPosATL _logic, true];
_logic setVariable ["TAC_AssignedGroups", _groups, true];
_logic setVariable ["TAC_LastAlertTime", -45, true];

private _sectorID = netId _logic;
if (isNil "TAC_RegisteredModules") then {missionNamespace setVariable ["TAC_RegisteredModules", []]};
private _registered = missionNamespace getVariable ["TAC_RegisteredModules", []];
if (!(_logic in _registered)) then {_registered pushBack _logic};
missionNamespace setVariable ["TAC_RegisteredModules", _registered, true];

{
    _x setVariable ["TAC_OwnerModule", _logic, true];
    _x setVariable ["TAC_Doctrine", _doctrine, true];
    _x setVariable ["TAC_SectorID", _sectorID, true];
    _x setVariable ["TAC_ForceMove", false, true];
    _x setVariable ["TAC_QRFReleased", false, true];
    _x setVariable ["TAC_QRFTargetPos", [], true];
    _x setVariable ["TAC_FiresAuthorized", false, true];
    _x setVariable ["TAC_FiresAssignedPos", [], true];
    _x setVariable ["TAC_FiresRounds", 6, true];
    _x setVariable ["TAC_MEActivated", false, true];
    _x setVariable ["TAC_METargetPos", [], true];
    _x setVariable ["TAC_FallbackTriggered", false, true];
    if (_doctrine isEqualTo "FALLBACK") then {
        _x setVariable ["TAC_FallbackInitialCount", count (units _x select {alive _x}), true];
    };
    [_x] call TAC_fnc_initMicroAI;
} forEach _groups;

private _fn = switch (_doctrine) do {
    case "GARRISON": {"TAC_fnc_doctrineGarrison"};
    case "GUARD": {"TAC_fnc_doctrineGuard"};
    case "RECON": {"TAC_fnc_doctrineRecon"};
    case "SCREEN": {"TAC_fnc_doctrineScreen"};
    case "DIVERSION": {"TAC_fnc_doctrineDiversion"};
    case "MAIN_EFFORT": {"TAC_fnc_doctrineMainEffort"};
    case "FIRES": {"TAC_fnc_doctrineFires"};
    case "QRF": {"TAC_fnc_doctrineQRF"};
    case "FALLBACK": {"TAC_fnc_doctrineFallback"};
    case "DEFENSE_IN_DEPTH": {"TAC_fnc_doctrineDefenseInDepth"};
    default {"TAC_fnc_doctrineSecurity"};
};

if (_doctrine isEqualTo "DEFENSE_IN_DEPTH") then {
    [_logic, _groups, _zone] call TAC_fnc_doctrineDefenseInDepth;
} else {
    {
        [_x, _logic] spawn (missionNamespace getVariable _fn);
    } forEach _groups;
};
