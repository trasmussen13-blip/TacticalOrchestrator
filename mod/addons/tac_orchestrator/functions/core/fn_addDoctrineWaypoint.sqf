params [
    ["_group", grpNull, [grpNull]],
    ["_position", [], [[]]],
    ["_radius", 0, [0]],
    ["_type", "MOVE", [""]],
    ["_completionCode", "", [""]]
];

if (isNull _group || {count _position < 2} || {count waypoints _group > 0}) exitWith {[]};

private _waypoint = _group addWaypoint [_position, _radius];
_waypoint setWaypointType _type;
_group setVariable ["TAC_DoctrineWaypointType", _type, true];

private _completion = _completionCode;
if !(_completion isEqualTo "") then {_completion = _completion + "; "};
// Remove completed doctrine waypoints so later legs do not stack behind them.
_completion = _completion + "(group this) setVariable ['TAC_DoctrineWaypointType', '', true]; deleteWaypoint [group this, 0];";
_waypoint setWaypointStatements ["true", _completion];

_waypoint
