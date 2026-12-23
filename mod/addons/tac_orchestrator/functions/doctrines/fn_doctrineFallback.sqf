params [["_group", grpNull, [grpNull]], ["_logic", objNull, [objNull]]];
if (isNull _group) exitWith {};

private _start = getPosATL leader _group;
while {{alive _x} count units _group > 0} do {
    if !(_group getVariable ["TAC_FallbackTriggered", false]) then {
        private _aliveCount = {alive _x} count units _group;
        private _initialCount = _group getVariable ["TAC_FallbackInitialCount", _aliveCount];
        private _nearEnemies = allGroups select {
            side _x != side _group &&
            {count (units _x select {alive _x}) > 0} &&
            {(leader _group) distance2D (leader _x) <= 150}
        };
        if (count _nearEnemies > 0 || {_initialCount > 0 && {_aliveCount / _initialCount <= 0.5}}) then {
            _group setVariable ["TAC_FallbackTriggered", true, true];
        };
    };

    if (_group getVariable ["TAC_FallbackTriggered", false] && {count waypoints _group == 0}) then {
        private _contacts = allGroups select {
            side _x != side _group &&
            {count units _x > 0} &&
            {(leader _group) distance2D (leader _x) < 1000}
        };
        {
            [_group, _x, false, true, "FALLBACK"] call TAC_fnc_registerIntelTarget;
        } forEach _contacts;

        private _vehicles = units _group select {
            alive _x && {!isNull objectParent _x} && {(vehicle _x) isKindOf "LandVehicle"}
        };
        private _isVehicleGroup = count _vehicles > 0;
        if (_isVehicleGroup) then {
            sleep 25;
            {
                private _veh = vehicle _x;
                if (_veh isKindOf "Tank" || _veh isKindOf "APC") then {
                    private _smokePos = _veh getPos [50, getDir _veh];
                    _veh doWatch _smokePos;
                    "SmokeShellVehicle" createVehicle (getPosATL _veh);
                };
            } forEach _vehicles;
        } else {
            {
                if (alive _x) then {
                    "SmokeShell" createVehicle (getPosATL _x);
                };
            } forEach units _group;
        };

        private _sectorPos = _logic getVariable ["TAC_AssignedPoint", getPosATL _logic];
        private _leader = leader _group;
        private _direction = if (_leader distance2D _sectorPos < 1) then {
            getDir _logic
        } else {
            ((_leader getDir _sectorPos) + 180) mod 360
        };
        private _retreatStarted = false;
        private _retreatComplete = true;
        for "_leg" from 1 to 4 do {
            private _pos = (leader _group) getPos [250, _direction];
            private _waypoint = [_group, _pos, 20, "MOVE"] call TAC_fnc_addDoctrineWaypoint;
            if (_waypoint isEqualTo []) exitWith {_retreatComplete = false};
            if (!_retreatStarted) then {
                _retreatStarted = true;
                _group setVariable ["TAC_ForceMove", true, true];
                _group setBehaviour "SAFE";
                _group setCombatMode "GREEN";
            };
            sleep 15;
            waitUntil {
                sleep 1;
                (_group getVariable ["TAC_DoctrineWaypointType", ""]) isEqualTo "" ||
                {!({alive _x} count units _group > 0)}
            };
            if ({alive _x} count units _group == 0) exitWith {_retreatComplete = false};
        };

        if (_retreatComplete && {count (units _group select {alive _x}) > 0}) then {
            _group setVariable ["TAC_ForceMove", false, true];
            _group setBehaviour "AWARE";
            _group setCombatMode "YELLOW";
            _group enableAttack false;
            {
                _x enableAI "AUTOCOMBAT";
                _x enableAI "SUPPRESSION";
            } forEach units _group;
            [_group, _logic] call TAC_fnc_doctrineSecurity;
            _group setVariable ["TAC_FallbackTriggered", false, true];
        } else {
            _group setVariable ["TAC_ForceMove", false, true];
            if (_retreatStarted) then {
                _group setBehaviour "AWARE";
                _group setCombatMode "YELLOW";
                _group enableAttack false;
                {
                    _x enableAI "AUTOCOMBAT";
                    _x enableAI "SUPPRESSION";
                } forEach units _group;
            };
        };
    };
    sleep 5;
};
