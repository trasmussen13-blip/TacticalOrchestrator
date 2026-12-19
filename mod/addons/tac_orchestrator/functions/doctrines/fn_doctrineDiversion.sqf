params [["_group", grpNull, [grpNull]], ["_logic", objNull, [objNull]]];
if (isNull _group) exitWith {};
private _leader = leader _group;
private _start = getPosATL _leader;

_group setCombatMode "RED";
_group setBehaviour "AWARE";
while {{alive _x} count units _group > 0} do {
    private _leader = leader _group;
    private _targets = allGroups select {
        side _x != side _group &&
        {count units _x > 0} &&
        {_leader distance2D (leader _x) < 1000}
    };
    if (count _targets > 0) then {
        private _enemy = _targets select 0;
        private _enemyPos = getPosATL (leader _enemy);
        private _standoff = _leader getPos [350, _leader getDir _enemyPos];
        private _wp = _group addWaypoint [_standoff, 10];
        _wp setWaypointType "MOVE";
        _group setCombatMode "RED";
        {
            if (alive _x && random 1 < 0.5) then {_x doSuppressiveFire (leader _enemy)};
        } forEach units _group;
    };
    sleep 8;
};
