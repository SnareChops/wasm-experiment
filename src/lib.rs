wit_bindgen::generate!({
    world: "main",
    path: "wit",
    generate_all
});

struct MyIface;

impl exports::pato::pkg::iface::Guest for MyIface {
    fn init() -> String {
        "Hello, world!".to_string()
    }
}

export!(MyIface);
