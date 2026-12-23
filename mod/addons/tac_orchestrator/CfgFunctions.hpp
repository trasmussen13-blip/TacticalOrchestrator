class CfgFunctions {
    class TAC {
        class core {
            file = "\tac_orchestrator\functions\core";
            class addDoctrineWaypoint {};
            class initDoctrineModule {};
            class initMicroAI {};
            class registerIntelTarget {};
            class notifyZeusReport {};
            class clientZeusToast {};
        };
        class doctrines {
            file = "\tac_orchestrator\functions\doctrines";
            class doctrineSecurity {};
            class doctrineGarrison {};
            class doctrineGuard {};
            class doctrineRecon {};
            class doctrineScreen {};
            class doctrineDiversion {};
            class doctrineMainEffort {};
            class doctrineFires {};
            class doctrineQRF {};
            class doctrineFallback {};
            class doctrineDefenseInDepth {};
        };
        class zeus {
            file = "\tac_orchestrator\functions\zeus";
            class postInitZeus {};
            class openCommandBoard {};
            class execQRFOrder {};
            class execFiresOrder {};
            class execSectorOrder {};
            class initWebBridge {};
            class clientHttpSync {};
            class clientSetWebBridgeConfig {};
        };
    };
};
