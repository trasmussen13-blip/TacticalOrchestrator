params [["_group", grpNull, [grpNull]], ["_logic", objNull, [objNull]]];
if (isNull _group) exitWith {};

private _start = getPosATL leader _group;
while {{alive _x} count units _group > 0} do {
    if (_group getVariable ["TAC_FallbackTriggered", false]) then {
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

        _group setVariable ["TAC_ForceMove", true, true];
        _group setBehaviour "SAFE";
        _group setCombatMode "GREEN";
        private _sectorPos = getPosATL _logic;
        private _direction = (leader _group) getDir _sectorPos;
        for "_leg" from 1 to 4 do {
            private _pos = (leader _group) getPos [250, _direction];
            private _wp = _group addWaypoint [_pos, 20];
            _wp setWaypointType "MOVE";
            sleep 15;
        };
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
    };
    sleep 5;
};
