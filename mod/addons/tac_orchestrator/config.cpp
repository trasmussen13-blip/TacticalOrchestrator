class CfgPatches {
    class tac_orchestrator {
        name = "Tactical Orchestrator";
        units[] = {
            "TAC_Module_Security",
            "TAC_Module_Garrison",
            "TAC_Module_Guard",
            "TAC_Module_Recon",
            "TAC_Module_Screen",
            "TAC_Module_Diversion",
            "TAC_Module_MainEffort",
            "TAC_Module_Fires",
            "TAC_Module_QRF",
            "TAC_Module_Fallback",
            "TAC_Module_DefenseInDepth",
            "TAC_Module_WebConfig"
        };
        requiredVersion = 2.10;
        requiredAddons[] = {"cba_main", "zen_main", "A3_Modules_F"};
        author = "Custom";
    };
};

class CfgFactionClasses {
    class NO_CATEGORY;
    class TAC_Orchestrator_Category: NO_CATEGORY {
        displayName = "Tactical Orchestrator";
    };
};

class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Default;
            class Edit;
            class Combo;
            class Checkbox;
            class ModuleDescription;
        };
        class ModuleDescription;
    };

    class TAC_Module_Base: Module_F {
        scope = 2;
        scopeCurator = 2;
        category = "TAC_Orchestrator_Category";
        function = "TAC_fnc_initDoctrineModule";
        functionPriority = 1;
        isGlobal = 0;
        isTriggerActivated = 0;
        isDisposable = 0;
        curatorCanAttach = 1;
        TAC_ModuleZoneRadius = 400;
        class Attributes: AttributesBase {
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "Tactical Orchestrator doctrine module";
            duplicate = 1;
        };
    };

    class TAC_Module_ZoneBase: TAC_Module_Base {
        scope = 1;
        scopeCurator = 2;
        class Attributes: AttributesBase {
            class ZoneRadius: Edit {
                property = "TAC_ModuleZoneRadius";
                displayName = "Zone Radius (m)";
                tooltip = "Radius of the automatically-created circular doctrine zone";
                typeName = "NUMBER";
                defaultValue = "400";
            };
            class ModuleDescription: ModuleDescription {};
        };
    };

    class TAC_Module_Security: TAC_Module_ZoneBase {
        scope = 2;
        displayName = "Doctrine - Security";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\defend_ca.paa";
        portrait = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\defend_ca.paa";
        TAC_ModuleDoctrine = "SECURITY";
        class ModuleDescription: ModuleDescription {
            description = "Sync the groups to secure and place this module at the zone center. Groups return to the generated or synchronized zone and hold it.";
        };
    };
    class TAC_Module_Garrison: TAC_Module_ZoneBase {
        scope = 2;
        displayName = "Doctrine - Garrison";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\search_ca.paa";
        portrait = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\search_ca.paa";
        TAC_ModuleDoctrine = "GARRISON";
        class ModuleDescription: ModuleDescription {
            description = "Sync infantry groups and place this module at the center of the area. Living units are assigned to available building positions inside the zone.";
        };
    };
    class TAC_Module_Guard: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - Guard";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\getin_ca.paa";
        portrait = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\getin_ca.paa";
        TAC_ModuleDoctrine = "GUARD";
        class ModuleDescription: ModuleDescription {
            description = "Sync a group positioned at the guard post. It patrols near its starting position, engages nearby contacts, and reports them for QRF or fire support.";
        };
    };
    class TAC_Module_Recon: TAC_Module_ZoneBase {
        scope = 2;
        displayName = "Doctrine - Recon";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\scout_ca.paa";
        portrait = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\scout_ca.paa";
        TAC_ModuleDoctrine = "RECON";
        class ModuleDescription: ModuleDescription {
            description = "Sync reconnaissance groups and place this module at the survey-area center. Groups sweep within the zone, report observed contacts, and withdraw after engagement.";
        };
    };
    class TAC_Module_Screen: TAC_Module_ZoneBase {
        scope = 2;
        displayName = "Doctrine - Screen";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\move_ca.paa";
        portrait = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\move_ca.paa";
        TAC_ModuleDoctrine = "SCREEN";
        class ModuleDescription: ModuleDescription {
            description = "Sync screening groups and place this module at the screen center. Groups patrol laterally, report contacts, and use smoke to withdraw when threatened.";
        };
    };
    class TAC_Module_Diversion: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - Diversion";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\attack_ca.paa";
        portrait = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\attack_ca.paa";
        TAC_ModuleDoctrine = "DIVERSION";
        class ModuleDescription: ModuleDescription {
            description = "Sync a force near the intended diversion area. It engages detected enemies from standoff range with suppressive fire rather than assaulting at close range.";
        };
    };
    class TAC_Module_MainEffort: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - Main Effort";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\attack_ca.paa";
        portrait = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\attack_ca.paa";
        TAC_ModuleDoctrine = "MAIN_EFFORT";
        class ModuleDescription: ModuleDescription {
            description = "Sync the assault force. Use the Zeus Command Board to assign a target grid; the group attacks it, then surviving sector groups spread into security positions.";
        };
    };
    class TAC_Module_Fires: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - Fires";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\destroy_ca.paa";
        portrait = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\destroy_ca.paa";
        TAC_ModuleDoctrine = "FIRES";
        class ModuleDescription: ModuleDescription {
            description = "Sync artillery vehicles and their crews. The group holds fire until Zeus authorizes a fire-support target and selects the number of rounds.";
        };
    };
    class TAC_Module_QRF: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - QRF";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\run_ca.paa";
        portrait = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\run_ca.paa";
        TAC_ModuleDoctrine = "QRF";
        class ModuleDescription: ModuleDescription {
            description = "Sync reserve groups and stage them before the operation. Select a reported contact and QRF group on the Zeus Command Board to send them through the contact point and 150 m beyond.";
        };
    };
    class TAC_Module_Fallback: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - Fallback";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\back_ca.paa";
        portrait = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\back_ca.paa";
        TAC_ModuleDoctrine = "FALLBACK";
        class ModuleDescription: ModuleDescription {
            description = "Sync groups to withdraw. They fall back when enemies are within 150 m or half the initial force is lost; Zeus can also order fallback manually.";
        };
    };
    class TAC_Module_DefenseInDepth: TAC_Module_ZoneBase {
        scope = 2;
        scopeCurator = 2;
        displayName = "Doctrine: Defense in Depth";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\defend_ca.paa";
        portrait = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\defend_ca.paa";
        TAC_ModuleDoctrine = "DEFENSE_IN_DEPTH";

        class Attributes: AttributesBase {
            class ZoneRadius: Edit {
                property = "TAC_ModuleZoneRadius";
                displayName = "Zone Radius (m)";
                tooltip = "Radius of the automatically-created circular doctrine zone";
                typeName = "NUMBER";
                defaultValue = "400";
            };
            class HoldLines: Edit {
                property = "TAC_DID_HoldLines";
                displayName = "Number of Hold Lines";
                tooltip = "Number of sequential defensive lines (2-5 recommended)";
                typeName = "NUMBER";
                defaultValue = "3";
            };
            class UseModuleDir: Checkbox {
                property = "TAC_DID_UseModuleDir";
                displayName = "Use Module Rotation as Retreat Direction";
                tooltip = "Rotating the module sets the retreat bearing";
                defaultValue = "true";
            };
            class RetreatBearing: Edit {
                property = "TAC_DID_RetreatBearing";
                displayName = "Manual Retreat Bearing (0-359)";
                tooltip = "Used when module rotation is disabled";
                typeName = "NUMBER";
                defaultValue = "180";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Sync multiple groups and place this module at the defense-zone center. Groups occupy 2-5 hold lines and withdraw to the next line when overrun, reduced to half strength, or ordered by Zeus.";
        };
    };

    class TAC_Module_WebConfig: TAC_Module_Base {
        scope = 2;
        scopeCurator = 1;
        displayName = "HQ Web Bridge Setup (Port, PSK & UI)";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\intel_ca.paa";
        portrait = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\intel_ca.paa";
        function = "TAC_fnc_initWebBridge";
        functionPriority = 1;
        isGlobal = 0;
        isTriggerActivated = 0;
        isDisposable = 1;

        class Attributes: AttributesBase {
            class BridgeEnabled: Checkbox {
                property = "TAC_WebConfig_BridgeEnabled";
                displayName = "Enable External Web Command Board";
                tooltip = "Enables the client-side HTTP bridge for 2nd monitor / tablet control";
                defaultValue = "true";
            };
            class DisableIngameUI: Checkbox {
                property = "TAC_WebConfig_DisableIngameUI";
                displayName = "Disable In-Game Zeus Command Board";
                tooltip = "Hides the in-game ZEN Command Board module and hotkey";
                defaultValue = "false";
            };
            class HttpPort: Edit {
                property = "TAC_WebConfig_HttpPort";
                displayName = "HTTP Port";
                tooltip = "Localhost port for the Zeus client web server";
                typeName = "NUMBER";
                defaultValue = "3000";
            };
            class PreSharedKey: Edit {
                property = "TAC_WebConfig_PreSharedKey";
                displayName = "Pre-Shared Key (PSK)";
                tooltip = "Secret required by the Zeus browser/tablet";
                typeName = "STRING";
                defaultValue = "CHANGE_ME_1234";
            };
            class ModuleDescription: ModuleDescription {};
        };

        class ModuleDescription: ModuleDescription {
            description = "Configures the external Web Command Board port/PSK and optionally disables the in-game ZEN Command Board.";
        };
    };
};

#include "CfgFunctions.hpp"

class Extended_PostInit_EventHandlers {
    class tac_orchestrator {
        init = "call TAC_fnc_postInitZeus";
    };
};
