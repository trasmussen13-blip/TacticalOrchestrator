params [["_group", grpNull, [grpNull]], ["_logic", objNull, [objNull]]];
if (isNull _group) exitWith {};
_group setBehaviour "AWARE";
_group setCombatMode "BLUE";
_group enableAttack false;

{
    _x disableAI "AUTOTARGET";
    _x disableAI "TARGET";
} forEach units _group;

{
    _x addEventHandler ["FiredNear", {
        params ["_unit", "_firer"];
        if (!isNull _firer && {_unit distance2D _firer < 350}) then {
            [group _unit, group _firer, true, false, "FIRES SELF-DEFENSE"] call TAC_fnc_registerIntelTarget;
        };
    }];
    _x addEventHandler ["Hit", {
        params ["_unit", "_source"];
        if (!isNull _source) then {
            [group _unit, group _source, true, false, "FIRES SELF-DEFENSE"] call TAC_fnc_registerIntelTarget;
        };
    }];
} forEach units _group;

while {{alive _x} count units _group > 0} do {
    private _nearEnemies = allGroups select {
        side _x != side _group &&
        {count units _x > 0} &&
        {(leader _group) distance2D (leader _x) < 400}
    };
    if (count _nearEnemies > 0) then {
        [_group, _nearEnemies select 0, true, false, "FIRES SELF-DEFENSE"] call TAC_fnc_registerIntelTarget;
    };

    if (_group getVariable ["TAC_FiresAuthorized", false]) then {
        private _pos = _group getVariable ["TAC_FiresAssignedPos", []];
        private _rounds = _group getVariable ["TAC_FiresRounds", 6];
        if (count _pos >= 2) then {
            private _artillery = units _group select {
                alive _x &&
                {!isNull objectParent _x} &&
                {(vehicle _x) isKindOf "Artillery"}
            };
            {
                private _gun = vehicle _x;
                private _gunner = gunner _gun;
                if (!isNull _gunner) then {
                    _gunner commandArtilleryFire [_pos, "", _rounds];
                };
            } forEach _artillery;
        };
        _group setVariable ["TAC_FiresAuthorized", false, true];
        _group setVariable ["TAC_FiresAssignedPos", [], true];
        _group setCombatMode "BLUE";
        {
            _x disableAI "AUTOTARGET";
            _x disableAI "TARGET";
        } forEach units _group;
    };
    sleep 4;
};
