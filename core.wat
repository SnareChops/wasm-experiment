(module
  (memory 1)
  (data (i32.const 0) "Hello, world!")
  (func $init (result i32)
    (local i32 i32)
    i32.const 0
  )
  (alias $init "pato:pkg/iface@0.1.0#init")
)