params [["_group", grpNull, [grpNull]], ["_logic", objNull, [objNull]]];
if (isNull _group) exitWith {};
private _start = getPosATL leader _group;
private _heading = 0;
private _zone = _logic getVariable ["TAC_AssignedZone", objNull];
private _leg = 0;

{
    _x addEventHandler ["FiredNear", {
        params ["_unit", "_firer"];
        if (!isNull _firer && {_unit distance2D _firer < 400}) then {
            _unit setVariable ["TAC_ContactSource", group _firer, true];
        };
    }];
    _x addEventHandler ["Hit", {
        params ["_unit", "_source"];
        if (!isNull _source) then {
            _unit setVariable ["TAC_ContactSource", group _source, true];
        };
    }];
} forEach (units _group);

while {{alive _x} count units _group > 0} do {
    private _leader = leader _group;
    private _contact = allGroups select {
        side _x != side _group &&
        {count units _x > 0} &&
        {_leader knowsAbout (leader _x) >= 1.5}
    };
    if (count _contact > 0) then {
        private _enemy = _contact select 0;
        [_group, _enemy, false, true, "RECON"] call TAC_fnc_registerIntelTarget;
        _group setBehaviour "STEALTH";
        _group setCombatMode "GREEN";
        sleep 300;
        if (!isNull _enemy && {count (units _enemy select {alive _x}) > 0}) then {
            private _enemyPos = getPosATL (leader _enemy);
            private _backDir = _leader getDir _enemyPos;
            private _shift = if (_leg % 2 == 0) then {50} else {-50};
            private _pullback = _leader getPos [1000, _backDir + 180 + _shift];
            private _waypoint = [_group, _pullback, 20, "MOVE"] call TAC_fnc_addDoctrineWaypoint;
            if !(_waypoint isEqualTo []) then {
                _group setVariable ["TAC_ForceMove", true, true];
                _group enableAttack false;
                sleep 20;
                _group setVariable ["TAC_ForceMove", false, true];
                _leg = _leg + 1;
            };
        };
    };

    private _engaged = false;
    {
        private _unit = _x;
        if (!isNull (_unit getVariable ["TAC_ContactSource", objNull])) then {_engaged = true};
    } forEach units _group;
    if (!_engaged) then {
        private _enemies = nearestObjects [_leader, ["Man", "Car", "Tank"], 400];
        _engaged = count (_enemies select {alive _x && side _x != side _group}) > 0;
    };

    if (_engaged) then {
        private _shift = if (_leg % 2 == 0) then {45} else {-45};
        private _rear = _leader getPos [1000, (_leader getDir _start) + 180 + _shift];
        private _waypoint = [_group, _rear, 20, "MOVE"] call TAC_fnc_addDoctrineWaypoint;
        if !(_waypoint isEqualTo []) then {
            _group setVariable ["TAC_ForceMove", true, true];
            {
                private _unit = _x;
                private _smoke = "SmokeShell" createVehicle (getPosATL _unit);
            } forEach (units _group select {alive _x && random 1 < 0.25});
            _group enableAttack false;
            sleep 25;
            _group setVariable ["TAC_ForceMove", false, true];
            _leg = _leg + 1;
        };
    };

    private _arc = if (_leg % 2 == 0) then {25} else {-25};
    private _heading = if (!isNull _zone) then {_leader getDir (getPosATL _zone)} else {_leader getDir _start};
    private _destination = _leader getPos [200, _heading + _arc];
    if (!isNull _zone && {!(_destination inArea _zone)} && {_leader distance2D _start > 2000}) then {
        _destination = _start getPos [200, random 360];
    };
    private _waypoint = [_group, _destination, 10, "MOVE"] call TAC_fnc_addDoctrineWaypoint;
    if !(_waypoint isEqualTo []) then {
        _group setSpeedMode "LIMITED";
        _group setBehaviour "STEALTH";
        _group setCombatMode "GREEN";
        _leg = _leg + 1;
    };
    sleep 12;
};
