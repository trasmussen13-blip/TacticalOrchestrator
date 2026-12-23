params [["_group", grpNull, [grpNull]], ["_logic", objNull, [objNull]]];
if (isNull _group) exitWith {};
private _leader = leader _group;
private _start = getPosATL _leader;
private _heading = getDir _leader;
private _zone = _logic getVariable ["TAC_AssignedZone", objNull];
private _sideLeg = 1;

{
    _x addEventHandler ["FiredNear", {
        params ["_unit", "_firer"];
        if (!isNull _firer && {_unit distance2D _firer < 400}) then {
            private _group = group _unit;
            [_group, group _firer, true, true, "SCREEN"] call TAC_fnc_registerIntelTarget;
            _group setBehaviour "COMBAT";
            _group setCombatMode "RED";
        };
    }];
    _x addEventHandler ["Hit", {
        params ["_unit", "_source"];
        if (!isNull _source) then {
            private _group = group _unit;
            [_group, group _source, true, true, "SCREEN"] call TAC_fnc_registerIntelTarget;
            _group setVariable ["TAC_ForceMove", true, true];
        };
    }];
} forEach units _group;

while {{alive _x} count units _group > 0} do {
    private _leader = leader _group;
    private _contact = allGroups select {
        side _x != side _group &&
        {count units _x > 0} &&
        {_leader distance2D (leader _x) < 250}
    };
    if (count _contact > 0 || _group getVariable ["TAC_ForceMove", false]) then {
        if (count _contact > 0) then {
            [_group, _contact select 0, true, true, "SCREEN"] call TAC_fnc_registerIntelTarget;
        };
        private _smokePos = getPosATL _leader;
        private _rear = _leader getPos [350, _heading + 180];
        private _waypoint = [_group, _rear, 20, "MOVE"] call TAC_fnc_addDoctrineWaypoint;
        if !(_waypoint isEqualTo []) then {
            "SmokeShell" createVehicle _smokePos;
            _group setVariable ["TAC_ForceMove", true, true];
            sleep 25;
            _group setVariable ["TAC_ForceMove", false, true];
        };
    };

    private _side = _heading + (if (_sideLeg > 0) then {90} else {-90});
    private _destination = _leader getPos [300, _side];
    if (!isNull _zone && {!(_destination inArea _zone)} && {_leader distance2D _start > 900}) then {
        _destination = _start getPos [300, _heading];
    };
    private _waypoint = [_group, _destination, 15, "MOVE"] call TAC_fnc_addDoctrineWaypoint;
    if !(_waypoint isEqualTo []) then {
        _group setBehaviour "AWARE";
        _group setCombatMode "YELLOW";
        _group setSpeedMode "LIMITED";
        _sideLeg = _sideLeg * -1;
    };
    sleep 15;
};
