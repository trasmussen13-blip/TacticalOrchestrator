params [["_group", grpNull, [grpNull]], ["_logic", objNull, [objNull]]];
if (isNull _group) exitWith {};
private _zone = _logic getVariable ["TAC_AssignedZone", objNull];
private _spawn = getPosATL leader _group;
if (!isNull _zone) then {_spawn = getPosATL _zone};
_group setBehaviour "AWARE";
_group setCombatMode "YELLOW";
_group enableAttack false;

while {{alive _x} count units _group > 0} do {
    private _leader = leader _group;
    if (!isNull _zone && {!(_leader inArea _zone)} && {!(_group getVariable ["TAC_ForceMove", false])}) then {
        private _wpPos = getPosATL _zone;
        private _waypoint = _group addWaypoint [_wpPos, 10];
        _waypoint setWaypointType "MOVE";
    };
    sleep 6;
};
