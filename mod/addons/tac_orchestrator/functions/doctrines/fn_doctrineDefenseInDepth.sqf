/*
    Function: TAC_fnc_doctrineDefenseInDepth
    Deploys all groups assigned to a module across multiple hold lines.
*/
params [["_logic", objNull, [objNull]], ["_groups", [], [[]]], ["_zoneTrigger", objNull, [objNull]]];

if (!isServer || isNull _logic || count _groups == 0) exitWith {};
if (_logic getVariable ["TAC_DIDInitialized", false]) exitWith {};
_logic setVariable ["TAC_DIDInitialized", true, true];

private _numHolds = _logic getVariable ["TAC_DID_HoldLines",
    _logic getVariable ["HoldLines", 3]
];
if (!(_numHolds isEqualType 0)) then {_numHolds = parseNumber str _numHolds};
_numHolds = round ((_numHolds max 2) min 5);

private _useModuleDir = _logic getVariable ["TAC_DID_UseModuleDir",
    _logic getVariable ["UseModuleDir", true]
];
if (!(_useModuleDir isEqualType true)) then {_useModuleDir = true};

private _retreatDir = if (_useModuleDir) then {
    getDir _logic
} else {
    private _manualDir = _logic getVariable ["TAC_DID_RetreatBearing",
        _logic getVariable ["RetreatBearing", 180]
    ];
    if (!(_manualDir isEqualType 0)) then {_manualDir = parseNumber str _manualDir};
    (_manualDir mod 360)
};
_retreatDir = _retreatDir mod 360;
private _threatDir = (_retreatDir + 180) mod 360;
private _lateralDir = (_retreatDir + 90) mod 360;

private _zoneCenter = if (!isNull _zoneTrigger) then {
    getPosATL _zoneTrigger
} else {
    _logic getVariable ["TAC_AssignedPoint", getPosATL _logic]
};
private _depthRadius = 400;
private _widthRadius = 400;
if (!isNull _zoneTrigger) then {
    private _area = triggerArea _zoneTrigger;
    private _a = _area param [0, 400, [0]];
    private _b = _area param [1, 400, [0]];
    _depthRadius = ((_a max _b) * 0.85) max 100;
    _widthRadius = ((_a min _b) * 0.85) max 50;
};

private _frontOrigin = _zoneCenter getPos [_depthRadius, _threatDir];
private _lineStepDistance = if (_numHolds > 1) then {
    (_depthRadius * 2) / (_numHolds - 1)
} else {
    0
};

private _holdLineCenters = [];
for "_lineIndex" from 0 to (_numHolds - 1) do {
    _holdLineCenters pushBack (_frontOrigin getPos [_lineStepDistance * _lineIndex, _retreatDir]);
};

private _remaining = +_groups;
private _echelonAssignments = [];
for "_lineIndex" from 0 to (_numHolds - 1) do {
    private _remainingCount = count _remaining;
    if (_remainingCount == 0) exitWith {};

    if (_remainingCount == 1) exitWith {
        private _lastGroup = _remaining select 0;
        _echelonAssignments pushBack [
            _lastGroup,
            _lineIndex,
            getPosATL (leader _lastGroup),
            true
        ];
        _remaining = [];
    };

    private _takeCount = if (_lineIndex == (_numHolds - 1)) then {
        _remainingCount
    } else {
        (floor (_remainingCount / 2)) max 1
    };
    private _lineGroups = _remaining select [0, _takeCount];
    _remaining deleteRange [0, _takeCount];

    private _lineCenter = _holdLineCenters select _lineIndex;
    private _span = _widthRadius * 2;
    {
        private _offset = if (_takeCount == 1) then {
            0
        } else {
            (-_widthRadius) + (_forEachIndex * (_span / (_takeCount - 1)))
        };
        private _deployPos = _lineCenter getPos [_offset, _lateralDir];
        _echelonAssignments pushBack [_x, _lineIndex, _deployPos, false];
    } forEach _lineGroups;
};

{
    _x params ["_group", "_lineIndex", "_deployPos", "_stayInPlace"];
    if (isNull _group) then {continue};

    [_group] call TAC_fnc_initMicroAI;
    _group setVariable ["TAC_OwnerModule", _logic, true];
    _group setVariable ["TAC_Doctrine", "DEFENSE_IN_DEPTH", true];
    _group setVariable ["TAC_SectorID", netId _logic, true];
    _group setVariable ["TAC_DIDLine", _lineIndex, true];
    _group setVariable ["TAC_DIDInitialCount", count (units _group select {alive _x}), true];
    _group setVariable ["TAC_DIDFallbackRequested", false, true];
    _group setVariable ["TAC_ForceMove", false, true];
    _group enableAttack false;
    _group setBehaviour "AWARE";
    _group setCombatMode "YELLOW";

    if (!_stayInPlace) then {
        private _waypoint = [_group, _deployPos, 15, "MOVE"] call TAC_fnc_addDoctrineWaypoint;
        if !(_waypoint isEqualTo []) then {_waypoint setWaypointSpeed "NORMAL"};
    } else {
        [_group, getPosATL (leader _group), 5, "HOLD"] call TAC_fnc_addDoctrineWaypoint;
    };
    {
        if (alive _x) then {_x setDir _threatDir};
    } forEach (units _group);
} forEach _echelonAssignments;

[_logic, _echelonAssignments, _holdLineCenters, _retreatDir, _threatDir] spawn {
    params ["_logic", "_echelonAssignments", "_holdLineCenters", "_retreatDir", "_threatDir"];
    private _maxLineIndex = (count _holdLineCenters) - 1;

    while {!isNull _logic} do {
        private _anyAlive = false;
        {
            _x params ["_group"];
            if (isNull _group) then {continue};
            private _aliveCount = count (units _group select {alive _x});
            if (_aliveCount == 0) then {continue};
            _anyAlive = true;

            private _currentLine = _group getVariable ["TAC_DIDLine", 0];
            if (_currentLine >= _maxLineIndex) then {continue};

            private _initialCount = (_group getVariable ["TAC_DIDInitialCount", _aliveCount]) max 1;
            private _leader = leader _group;
            private _leaderPos = getPosATL _leader;
            private _closeEnemies = allGroups select {
                side _x != side _group &&
                {count (units _x select {alive _x}) > 0} &&
                {leader _x distance2D _leaderPos < 130}
            };
            private _overrun = count _closeEnemies > 0;
            private _heavyLosses = (_aliveCount / _initialCount) <= 0.5;
            private _manualFallback = _group getVariable ["TAC_DIDFallbackRequested", false];

            if ((_overrun || _heavyLosses || _manualFallback) &&
                {!(_group getVariable ["TAC_ForceMove", false])}) then {
                private _nextLine = _currentLine + 1;
                private _currentCenter = _holdLineCenters select _currentLine;
                private _nextCenter = _holdLineCenters select _nextLine;
                private _relativeOffset = _leaderPos vectorDiff _currentCenter;
                private _fallbackPos = _nextCenter vectorAdd _relativeOffset;
                private _activeWaypointType = _group getVariable ["TAC_DoctrineWaypointType", ""];
                if (_activeWaypointType isEqualTo "HOLD" && {count waypoints _group > 0}) then {
                    deleteWaypoint [_group, 0];
                    _group setVariable ["TAC_DoctrineWaypointType", "", true];
                };

                private _completionCode = format [
                    "private _group = group this; _group setVariable ['TAC_ForceMove', false, true]; { _x enableAI 'AUTOCOMBAT'; _x enableAI 'SUPPRESSION'; _x setDir %1; } forEach (units _group); _group setCombatMode 'YELLOW'; _group setSpeedMode 'NORMAL';",
                    _threatDir
                ];
                private _waypoint = [_group, _fallbackPos, 20, "MOVE", _completionCode] call TAC_fnc_addDoctrineWaypoint;
                if !(_waypoint isEqualTo []) then {
                    _group setVariable ["TAC_DIDFallbackRequested", false, true];
                    _group setVariable ["TAC_DIDLine", _nextLine, true];
                    _group setVariable ["TAC_DIDInitialCount", _aliveCount, true];
                    _group setVariable ["TAC_ForceMove", true, true];

                    if (count _closeEnemies > 0) then {
                        [_group, _closeEnemies select 0, false, true, "DEFENSE IN DEPTH"] call TAC_fnc_registerIntelTarget;
                    };

                    {
                        if (alive _x) then {
                            if (!isNull objectParent _x) then {
                                "SmokeShellVehicle" createVehicle (getPosATL vehicle _x);
                            } else {
                                "SmokeShell" createVehicle (getPosATL _x);
                            };
                        };
                    } forEach (units _group);

                    {
                        _x disableAI "AUTOCOMBAT";
                        _x disableAI "SUPPRESSION";
                    } forEach (units _group);
                    _group setCombatMode "GREEN";
                    _group setSpeedMode "FULL";
                };
            };
        } forEach _echelonAssignments;

        if (!_anyAlive) exitWith {};
        sleep 5;
    };
};
