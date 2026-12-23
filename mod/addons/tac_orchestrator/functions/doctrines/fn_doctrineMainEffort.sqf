params [["_group", grpNull, [grpNull]], ["_logic", objNull, [objNull]]];
if (isNull _group) exitWith {};
_group setBehaviour "AWARE";
_group setCombatMode "GREEN";
_group setSpeedMode "FULL";
_group enableAttack false;

while {{alive _x} count units _group > 0} do {
    if (_group getVariable ["TAC_MEActivated", false]) then {
        private _targetPos = _group getVariable ["TAC_METargetPos", []];
        if (count _targetPos >= 2) then {
            private _waypoint = [_group, _targetPos, 20, "SAD"] call TAC_fnc_addDoctrineWaypoint;
            if !(_waypoint isEqualTo []) then {
                _group setCombatMode "RED";
                _group setBehaviour "COMBAT";
                _group setSpeedMode "FULL";
                _group enableAttack true;

                waitUntil {
                    sleep 2;
                    (leader _group) distance2D _targetPos < 120 ||
                    {!({alive _x} count units _group > 0)}
                };
                if ({alive _x} count units _group > 0) then {
                    private _started = time;
                    private _contact = true;
                    waitUntil {
                        sleep 2;
                        private _enemies = allGroups select {
                            side _x != side _group &&
                            {count units _x > 0} &&
                            {(leader _x) distance2D _targetPos < 120}
                        };
                        _contact = count _enemies > 0;
                        time >= _started + 20 || {!_contact}
                    };
                    if (!_contact) then {
                        waitUntil {
                            sleep 1;
                            (_group getVariable ["TAC_DoctrineWaypointType", ""]) isEqualTo "" ||
                            {!({alive _x} count units _group > 0)}
                        };
                        if ({alive _x} count units _group > 0) then {
                            private _sectorID = _group getVariable ["TAC_SectorID", ""];
                            private _sectorGroups = allGroups select {
                                (_x getVariable ["TAC_SectorID", ""] isEqualTo _sectorID) &&
                                {count (units _x select {alive _x}) > 0}
                            };
                            {
                                private _angle = (_forEachIndex * 360) / (count _sectorGroups max 1);
                                private _pos = [_targetPos, 350, _angle] call BIS_fnc_relPos;
                                private _safe = [_pos, 0, 80, 8, 0, 0.4, 0] call BIS_fnc_findSafePos;
                                if (count _safe >= 2) then {
                                    private _gp = _x;
                                    private _spread = [_gp, _safe, 15, "MOVE"] call TAC_fnc_addDoctrineWaypoint;
                                    if !(_spread isEqualTo []) then {
                                        _gp setVariable ["TAC_MEActivated", false, true];
                                        _gp setVariable ["TAC_Doctrine", "SECURITY", true];
                                        _gp setBehaviour "AWARE";
                                        _gp setCombatMode "YELLOW";
                                        _gp enableAttack false;
                                    };
                                };
                            } forEach _sectorGroups;
                            _group setVariable ["TAC_MEActivated", false, true];
                        };
                    };
                };
            };
        };
    };
    sleep 5;
};
