params [["_group", grpNull, [grpNull]]];
if (isNull _group) exitWith {};

{
    _x setUnitTrait ["engineer", true];
    _x setSkill ["courage", 0.65];
    _x setSkill ["aimingAccuracy", 0.35];
    _x setSkill ["spotDistance", 0.75];
    if (isNil {_x getVariable "TAC_SuppressedEH"}) then {
        private _eh = _x addEventHandler ["Suppressed", {
            params ["_unit"];
            private _group = group _unit;
            if (_group getVariable ["TAC_ForceMove", false]) exitWith {};

            private _coverTypes = ["WALL", "ROCK", "ROCKS", "TREE", "HIDE", "BUILDING"];
            private _cover = nearestTerrainObjects [getPosATL _unit, _coverTypes, 20, false, true];
            if (count _cover > 0) then {
                private _target = _cover select 0;
                private _pos = getPosATL _target;
                private _dir = _unit getDir _target;
                private _behind = _pos getPos [1.5, _dir + 180];
                _unit setUnitPos "MIDDLE";
                _unit doMove _behind;
            } else {
                _unit setUnitPos "DOWN";
            };
        }];
        _x setVariable ["TAC_SuppressedEH", _eh];
    };
} forEach units _group;

private _pfh = _group getVariable "TAC_MicroAI_PFH";
if (!isNil "_pfh") exitWith {};
_pfh = [
    {
        params ["_args", "_handle"];
        _args params ["_group"];
        if (isNull _group || {count units _group == 0}) exitWith {[_handle] call CBA_fnc_removePerFrameHandler};
        if (_group getVariable ["TAC_ForceMove", false]) exitWith {};

        private _alive = units _group select {alive _x};
        if (count _alive == 0) exitWith {};
        private _shuffled = +_alive;
        _shuffled = _shuffled call BIS_fnc_arrayShuffle;
        private _count = ceil (count _shuffled * 0.35);
        for "_i" from 0 to (_count - 1) do {
            private _unit = _shuffled select _i;
            private _nearEnemies = nearestObjects [_unit, ["Man", "Car", "Tank", "Air"], 700];
            _nearEnemies = _nearEnemies select {alive _x && {side _x != side _group}};
            if (count _nearEnemies > 0) then {
                private _enemy = _nearEnemies select 0;
                _unit doSuppressiveFire _enemy;
            };
        };
    },
    12,
    [_group]
] call CBA_fnc_addPerFrameHandler;
_group setVariable ["TAC_MicroAI_PFH", _pfh];
