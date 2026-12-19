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
        class Attributes: AttributesBase {
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "Tactical Orchestrator doctrine module";
            duplicate = 1;
        };
    };

    class TAC_Module_Security: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - Security";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\defend_ca.paa";
        TAC_ModuleDoctrine = "SECURITY";
    };
    class TAC_Module_Garrison: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - Garrison";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\search_ca.paa";
        TAC_ModuleDoctrine = "GARRISON";
    };
    class TAC_Module_Guard: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - Guard";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\getin_ca.paa";
        TAC_ModuleDoctrine = "GUARD";
    };
    class TAC_Module_Recon: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - Recon";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\scout_ca.paa";
        TAC_ModuleDoctrine = "RECON";
    };
    class TAC_Module_Screen: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - Screen";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\move_ca.paa";
        TAC_ModuleDoctrine = "SCREEN";
    };
    class TAC_Module_Diversion: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - Diversion";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\attack_ca.paa";
        TAC_ModuleDoctrine = "DIVERSION";
    };
    class TAC_Module_MainEffort: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - Main Effort";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\attack_ca.paa";
        TAC_ModuleDoctrine = "MAIN_EFFORT";
    };
    class TAC_Module_Fires: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - Fires";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\destroy_ca.paa";
        TAC_ModuleDoctrine = "FIRES";
    };
    class TAC_Module_QRF: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - QRF";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\run_ca.paa";
        TAC_ModuleDoctrine = "QRF";
    };
    class TAC_Module_Fallback: TAC_Module_Base {
        scope = 2;
        displayName = "Doctrine - Fallback";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\back_ca.paa";
        TAC_ModuleDoctrine = "FALLBACK";
    };
    class TAC_Module_DefenseInDepth: TAC_Module_Base {
        scope = 2;
        scopeCurator = 2;
        displayName = "Doctrine: Defense in Depth";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\defend_ca.paa";
        TAC_ModuleDoctrine = "DEFENSE_IN_DEPTH";

        class Attributes: AttributesBase {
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
            description = "Deploys synced groups in elastic, multi-echelon Defense in Depth.";
        };
    };

    class TAC_Module_WebConfig: TAC_Module_Base {
        scope = 2;
        scopeCurator = 1;
        displayName = "HQ Web Bridge Setup (Port, PSK & UI)";
        icon = "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\intel_ca.paa";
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
