params [["_group", grpNull, [grpNull]], ["_logic", objNull, [objNull]]];
if (isNull _group) exitWith {};
_group setBehaviour "SAFE";
_group setCombatMode "GREEN";
_group enableAttack false;

while {{alive _x} count units _group > 0} do {
    if (_group getVariable ["TAC_QRFReleased", false]) then {
        private _targetPos = _group getVariable ["TAC_QRFTargetPos", []];
        if (count _targetPos >= 2) then {
            private _leader = leader _group;
            private _approachBearing = _targetPos getDir _leader;
            private _approach = _targetPos getPos [200, _approachBearing];
            private _past = _targetPos getPos [150, (_approachBearing + 180) mod 360];
            private _route = [];
            if (_leader distance2D _targetPos > 200) then {
                _route pushBack [_approach, 15];
            };
            _route pushBack [_targetPos, 15];
            _route pushBack [_past, 10];

            private _routeComplete = true;
            private _routeStarted = false;
            {
                if (!({alive _x} count units _group > 0)) exitWith {_routeComplete = false};
                _x params ["_position", "_radius"];
                private _waypoint = [_group, _position, _radius, "MOVE"] call TAC_fnc_addDoctrineWaypoint;
                if (_waypoint isEqualTo []) exitWith {_routeComplete = false};
                if (!_routeStarted) then {
                    _routeStarted = true;
                    _group setVariable ["TAC_ForceMove", true, true];
                    _group setSpeedMode "FULL";
                    _group setBehaviour "AWARE";
                    _group setCombatMode "RED";
                    _group enableAttack true;
                };
                waitUntil {
                    sleep 1;
                    (_group getVariable ["TAC_DoctrineWaypointType", ""]) isEqualTo "" ||
                    {!({alive _x} count units _group > 0)}
                };
                if (!({alive _x} count units _group > 0)) exitWith {_routeComplete = false};
            } forEach _route;

            _group setVariable ["TAC_ForceMove", false, true];
            if (_routeComplete && {_routeStarted}) then {
                _group setVariable ["TAC_QRFReleased", false, true];
                _group setVariable ["TAC_QRFTargetPos", [], true];
            };
        } else {
            _group setVariable ["TAC_QRFReleased", false, true];
        };
    };
    sleep 3;
};
