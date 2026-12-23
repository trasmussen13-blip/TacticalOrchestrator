/*
    Zeus-client-only HTTP bridge state publisher and command receiver.
*/
if (!hasInterface) exitWith {};

[] spawn {
    waitUntil {
        sleep 2;
        !isNull (getAssignedCuratorLogic player)
    };

    private _port = missionNamespace getVariable ["TAC_WebBridgePort", 3000];
    private _psk = missionNamespace getVariable ["TAC_WebBridgePSK", "CHANGE_ME_1234"];

    private _initPayload = toJSON (createHashMapFromArray [
        ["port", _port],
        ["psk", _psk]
    ]);
    "tac_http_bridge" callExtension ["INIT", [_initPayload]];

    while {!isNull (getAssignedCuratorLogic player)} do {
        private _qrfList = [];
        {
            _x params ["_enemyGrp", "_pos", "_time", "_reporter"];
            private _aliveEnemies = count (units _enemyGrp select {alive _x});
            if (_aliveEnemies > 0 || !isNull _reporter) then {
                _qrfList pushBack createHashMapFromArray [
                    ["id", _forEachIndex],
                    ["grid", mapGridPosition _pos],
                    ["pos", _pos],
                    ["age", round (time - _time)],
                    ["reporter", if (isNull _reporter) then {"UNKNOWN"} else {groupId _reporter}]
                ];
            };
        } forEach (missionNamespace getVariable ["TAC_QRFTargets", []]);

        private _firesList = [];
        {
            _x params ["_enemyGrp", "_pos", "_time", "_role", "_count"];
            if (count (units _enemyGrp select {alive _x}) > 0) then {
                _firesList pushBack createHashMapFromArray [
                    ["id", _forEachIndex],
                    ["grid", mapGridPosition _pos],
                    ["pos", _pos],
                    ["age", round (time - _time)],
                    ["spotter", _role],
                    ["units", _count]
                ];
            };
        } forEach (missionNamespace getVariable ["TAC_FireSupportTargets", []]);

        private _modList = [];
        {
            if (!isNull _x) then {
                private _groups = _x getVariable ["TAC_AssignedGroups", []];
                private _aliveGroups = {
                    count (units _x select {alive _x}) > 0
                } count _groups;
                _modList pushBack createHashMapFromArray [
                    ["netId", netId _x],
                    ["doctrine", _x getVariable ["TAC_ModuleDoctrine", ""]],
                    ["grid", mapGridPosition _x],
                    ["aliveGroups", _aliveGroups],
                    ["totalGroups", count _groups]
                ];
            };
        } forEach (missionNamespace getVariable ["TAC_RegisteredModules", []]);

        private _payload = toJSON (createHashMapFromArray [
            ["missionTime", round time],
            ["qrfTargets", _qrfList],
            ["fireTargets", _firesList],
            ["modules", _modList]
        ]);

        private _rawResponse = "tac_http_bridge" callExtension ["SYNC", [_payload]];
        private _cmdJson = "";
        private _returnCode = 0;
        if (_rawResponse isEqualType [] && count _rawResponse >= 2) then {
            _rawResponse params ["_response", "_code"];
            _cmdJson = _response;
            _returnCode = _code;
        };

        if (_returnCode == 200 && _cmdJson != "" && _cmdJson != "[]") then {
            private _commands = fromJSON _cmdJson;
            if (_commands isEqualType []) then {
                {
                    private _type = _x getOrDefault ["type", ""];
                    switch (_type) do {
                        case "EXEC_QRF": {
                            private _requestIndex = _x getOrDefault ["reqIdx", -1];
                            if (!(_requestIndex isEqualType 0)) then {_requestIndex = -1};
                            private _moduleNetId = _x getOrDefault ["moduleNetId", ""];
                            if (!(_moduleNetId isEqualType "")) then {_moduleNetId = ""};
                            private _module = objectFromNetId _moduleNetId;
                            [_requestIndex, _module, [0,0,0]] remoteExec ["TAC_fnc_execQRFOrder", 2];
                        };
                        case "EXEC_FIRES": {
                            private _requestIndex = _x getOrDefault ["reqIdx", -1];
                            if (!(_requestIndex isEqualType 0)) then {_requestIndex = -1};
                            private _moduleNetId = _x getOrDefault ["moduleNetId", ""];
                            if (!(_moduleNetId isEqualType "")) then {_moduleNetId = ""};
                            private _rounds = _x getOrDefault ["rounds", 6];
                            if (!(_rounds isEqualType 0)) then {_rounds = 6};
                            private _module = objectFromNetId _moduleNetId;
                            [_requestIndex, _module, _rounds] remoteExec ["TAC_fnc_execFiresOrder", 2];
                        };
                        case "EXEC_SECTOR": {
                            private _moduleNetId = _x getOrDefault ["moduleNetId", ""];
                            if (!(_moduleNetId isEqualType "")) then {_moduleNetId = ""};
                            private _action = _x getOrDefault ["action", "NONE"];
                            if (!(_action isEqualType "")) then {_action = "NONE"};
                            private _rallyPos = _x getOrDefault ["rallyPos", [0,0,0]];
                            private _module = objectFromNetId _moduleNetId;
                            [_module, _action, _rallyPos] remoteExec ["TAC_fnc_execSectorOrder", 2];
                        };
                    };
                } forEach _commands;
            };
        };
        sleep 1.5;
    };
};
