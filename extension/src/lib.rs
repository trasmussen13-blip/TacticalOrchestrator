use arma_rs::{arma, Extension};
use once_cell::sync::Lazy;
use serde::Deserialize;
use std::sync::{Arc, Mutex};
use std::thread;
use std::time::Duration;

#[derive(Default, Clone)]
struct BridgeState {
    port: u16,
    psk: String,
    latest_arma_json: String,
    queued_commands_json: String,
    dirty: bool,
}

#[derive(Deserialize)]
struct InitConfig {
    port: u16,
    psk: String,
}

static STATE: Lazy<Arc<Mutex<BridgeState>>> = Lazy::new(|| {
    let state = Arc::new(Mutex::new(BridgeState {
        port: 3000,
        psk: String::new(),
        latest_arma_json: "{}".to_string(),
        queued_commands_json: "[]".to_string(),
        dirty: false,
    }));
    let worker_state = Arc::clone(&state);
    thread::spawn(move || loop {
        thread::sleep(Duration::from_millis(250));
        let (port, psk, payload, should_send) = {
            let mut state = worker_state.lock().unwrap();
            let should_send = state.dirty;
            state.dirty = false;
            (state.port, state.psk.clone(), state.latest_arma_json.clone(), should_send)
        };
        if !should_send || port == 0 {
            continue;
        }
        let url = format!("http://127.0.0.1:{}/sync", port);
        let response = ureq::post(&url)
            .set("Content-Type", "application/json")
            .set("X-TAC-PSK", &psk)
            .send_string(&payload);
        if let Ok(response) = response {
            if let Ok(command_body) = response.into_string() {
                if !command_body.is_empty() && command_body != "[]" {
                    if let Ok(mut state) = worker_state.lock() {
                        state.queued_commands_json = command_body;
                    }
                }
            }
        }
    });
    state
});

fn init(config_json: String) -> String {
    match serde_json::from_str::<InitConfig>(&config_json) {
        Ok(config) => {
            if let Ok(mut state) = STATE.lock() {
                state.port = config.port;
                state.psk = config.psk;
                format!("OK: Port {} configured", state.port)
            } else {
                "ERR: Bridge state unavailable".to_string()
            }
        }
        Err(error) => format!("ERR: {}", error),
    }
}

fn sync(arma_json: String) -> String {
    if let Ok(mut state) = STATE.lock() {
        state.latest_arma_json = arma_json;
        state.dirty = true;
        let commands = state.queued_commands_json.clone();
        state.queued_commands_json = "[]".to_string();
        commands
    } else {
        "[]".to_string()
    }
}

#[arma]
fn init_extension() -> Extension {
    Extension::build()
        .version("0.1.0".to_string())
        .command("INIT", init)
        .command("SYNC", sync)
        .finish()
}
