if (!hasInterface) exitWith {};

if (isNil "TAC_QRFTargets") then {missionNamespace setVariable ["TAC_QRFTargets", [], true]};
if (isNil "TAC_FireSupportTargets") then {missionNamespace setVariable ["TAC_FireSupportTargets", [], true]};

[] spawn {
    sleep 1.5;

    private _disableIngameUI = missionNamespace getVariable ["TAC_DisableIngameUI", false];
    private _bridgeEnabled = missionNamespace getVariable ["TAC_WebBridgeEnabled", true];

    if (!_disableIngameUI) then {
        if (!isNil "CBA_fnc_addKeybind") then {
            [
                "Tactical Orchestrator",
                "TAC_OpenCommandBoardKey",
                ["Open Zeus Command Board", "Open Tactical HQ Command Board"],
                {
                    if (isNull findDisplay 312) exitWith {false};
                    private _cursorPos = screenToWorld [0.5, 0.5];
                    [_cursorPos] call TAC_fnc_openCommandBoard;
                    true
                },
                {},
                [0x2E, [true, true, false]]
            ] call CBA_fnc_addKeybind;
        };
    };

    if (_bridgeEnabled) then {
        [] call TAC_fnc_clientHttpSync;
    };
};
