params [["_group", grpNull, [grpNull]], ["_logic", objNull, [objNull]]];
if (isNull _group) exitWith {};
private _zone = _logic getVariable ["TAC_AssignedZone", objNull];
if (isNull _zone) exitWith {_group enableAttack true};

private _buildings = nearestObjects [getPosATL _zone, ["House", "Building"], triggerArea _zone select 0];
private _positions = [];
{
    private _buildingPositions = [_x] call BIS_fnc_buildingPositions;
    for "_i" from 0 to ((count _buildingPositions - 1)) do {
        private _pos = _buildingPositions select _i;
        if (_pos inArea _zone) then {_positions pushBackUnique _pos};
    };
} forEach _buildings;

private _members = units _group select {alive _x};
{
    if (count _positions > 0) then {
        private _pos = _positions select (_forEachIndex mod count _positions);
        _x setUnitPos "UP";
        _x doMove _pos;
    };
} forEach _members;
_group setBehaviour "AWARE";
_group setCombatMode "YELLOW";
_group enableAttack true;
