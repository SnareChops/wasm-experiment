(component
  (core module $LengthCoreWasm
    (memory (export "mem") 1)
    (func (export "length") (param $ptr i32) (param $len i32) (result i32)
      local.get $len
    )
    (func (export "realloc") (param $originalPtr i32) (param $originalSize i32) (param $alignment i32) (param $newSize i32) (result i32)
    
    )
  )
  (core instance $length_instance (instantiate $LengthCoreWasm))
  (func (export "length") (param "input" string) (result u32)
    (canon lift
      (core func $length_instance "length")
      (memory $length_instance "mem")
      (realloc (func $length_instance "realloc"))
    )
  )
)