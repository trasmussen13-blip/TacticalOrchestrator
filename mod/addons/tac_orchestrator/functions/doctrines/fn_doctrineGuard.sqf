params [["_group", grpNull, [grpNull]], ["_logic", objNull, [objNull]]];
if (isNull _group) exitWith {};
private _spawn = getPosATL leader _group;
_group setSpeedMode "LIMITED";
_group setBehaviour "AWARE";
_group setCombatMode "YELLOW";
private _patrolUntil = 0;

{
    _x addEventHandler ["FiredNear", {
        params ["_unit", "_firer"];
        if (!isNull _firer && {(_unit distance2D _firer) < 400}) then {
            private _group = group _unit;
            _group setVariable ["TAC_GuardContactUntil", time + 45];
            [_group, group _firer, true, true, "GUARD"] call TAC_fnc_registerIntelTarget;
            _group setBehaviour "COMBAT";
            _group setCombatMode "RED";
        };
    }];
    _x addEventHandler ["Hit", {
        params ["_unit", "_source"];
        if (!isNull _source) then {
            private _group = group _unit;
            _group setVariable ["TAC_GuardContactUntil", time + 45];
            [_group, group _source, true, true, "GUARD"] call TAC_fnc_registerIntelTarget;
            _group setBehaviour "COMBAT";
            _group setCombatMode "RED";
        };
    }];
} forEach units _group;

while {{alive _x} count units _group > 0} do {
    private _leader = leader _group;
    private _contact = allGroups select {
        side _x != side _group &&
        {count units _x > 0} &&
        {_leader distance2D (leader _x) < 800}
    };
    if (count _contact > 0) then {
        private _enemy = _contact select 0;
        _group setVariable ["TAC_GuardContactUntil", time + 45];
        [_group, _enemy, true, true, "GUARD"] call TAC_fnc_registerIntelTarget;
        _group setBehaviour "COMBAT";
        _group setCombatMode "RED";
    };

    private _contactUntil = _group getVariable ["TAC_GuardContactUntil", 0];
    if (time >= _contactUntil) then {
        if (time >= _patrolUntil) then {
            private _patrolPos = _spawn getPos [random 100, random 360];
            private _waypoint = [_group, _patrolPos, 15, "MOVE"] call TAC_fnc_addDoctrineWaypoint;
            if !(_waypoint isEqualTo []) then {
                _group setBehaviour "AWARE";
                _group setCombatMode "YELLOW";
                _group setSpeedMode "LIMITED";
                _patrolUntil = time + 20;
            };
        };
    };
    sleep 3;
};
