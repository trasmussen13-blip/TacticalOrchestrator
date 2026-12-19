params [["_message", "", [""]]];
if (!hasInterface) exitWith {};
if (isNull (getAssignedCuratorLogic player)) exitWith {};

hintSilent parseText format ["<t color='#FFD700' size='1.25'>TACTICAL ORCHESTRATOR</t><br/><t>%1</t>", _message];
