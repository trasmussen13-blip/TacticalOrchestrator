if (!hasInterface) exitWith {};

if (isNil "TAC_QRFTargets") then {missionNamespace setVariable ["TAC_QRFTargets", [], true]};
if (isNil "TAC_FireSupportTargets") then {missionNamespace setVariable ["TAC_FireSupportTargets", [], true]};

[
    "Tactical Orchestrator",
    "openCommandBoard",
    ["Open Tactical Command Board", "Open Zeus queues for QRF, fires and sector orders"],
    { [] call TAC_fnc_openCommandBoard },
    {}
] call CBA_fnc_addKeybind;
