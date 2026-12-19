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
            private _approach = _leader getPos [200, _leader getDir _targetPos];
            private _wp = _group addWaypoint [_approach, 15];
            _wp setWaypointType "MOVE";
            _group setSpeedMode "FULL";
            _group setBehaviour "AWARE";
            waitUntil {
                sleep 2;
                {!({alive _x} count units _group > 0)} ||
                {leader _group distance2D _approach < 100}
            };
            private _past = _targetPos getPos [150, _targetPos getDir (leader _group)];
            private _assault = _group addWaypoint [_past, 10];
            _assault setWaypointType "SAD";
            _group setBehaviour "COMBAT";
            _group setCombatMode "RED";
            _group enableAttack true;
        };
        _group setVariable ["TAC_QRFReleased", false, true];
    };
    sleep 3;
};
