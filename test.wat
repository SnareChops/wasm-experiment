(component
  (component $pato:pkg/iface-component
    (core module $pato:pkg/iface-module
      (memory (export "mem") 1)
      (data (i32.const 0) "Hello, world!")
      (global $head (mut i32) (i32.const 21))  ;; Start after string and tuple
      (global $cap (mut i32) (i32.const 65536)) ;; 1 page = 64KB
      (func (export "pato:pkg/iface@0.1.0#init") (result i32)
        ;; Store pointer at offset 16 (aligned)
        (i32.store (i32.const 16) (i32.const 0))
        ;; Store length at offset 20
        (i32.store (i32.const 20) (i32.const 13))
        ;; Return pointer to the (ptr, len) tuple
        (i32.const 16)
      )
      ;; bump allocator
      (func (export "realloc") (param $originalPtr i32) (param $originalSize i32) (param $alignment i32) (param $newSize i32) (result i32)
        ;; let newPtr: i32
        (local $newPtr i32)
        ;; let size: i32
        (local $size i32)
        ;; newPtr = head
        (local.set $newPtr (global.get $head))
        ;; size = alignment * newSize
        (local.set $size (i32.mul (local.get $alignment) (local.get $newSize)))
        ;; head += size
        (global.set $head (i32.add (global.get $head) (local.get $size)))
        ;; if head > cap
        (if (i32.ge_u (global.get $head) (global.get $cap))
          (then
            ;; grow memory by 1 page
            ;; if memory.grow == -1
            (if (i32.eq (i32.const -1) (memory.grow (i32.const 1)))
              ;; then trap
              (then (unreachable))
            )
            ;; cap += 65536 
            (global.set $cap (i32.add (global.get $cap) (i32.const 65536)))
          )
        )
        ;; return newPtr
        (local.get $newPtr)
      )
    )
    (core instance $pato:pkg/iface (instantiate $pato:pkg/iface-module))
    (func (export "init") (result string)
      (canon lift
        (core func $pato:pkg/iface "pato:pkg/iface@0.1.0#init")
        (memory $pato:pkg/iface "mem")
        (realloc (func $pato:pkg/iface "realloc"))
        string-encoding=utf8
      )
    )
  )
  (instance (export "pato:pkg/iface@0.1.0") (instantiate $pato:pkg/iface-component))
  ;; (export "pato:pkg/iface@0.1.0" (instance $pato:pkg/iface))

  ;; (canon lower func $pato:pkg/iface@0.1.0#init (type 13) (result i32)
  ;;   (local i32 i32)
    
  ;; )

  ;; (alias core export $main "memory" (core memory $memory))
  ;; (alias core export $main "cabi_post_pato:pkg/iface@0.1.0#init" (core func $cabi_post_pato:pkg/iface@0.1.0#init))
  ;; (func $init (type 0) (canon lift (core func $pato:pkg/iface@0.1.0#init) (memory $memory) string-encoding=utf8 (post-return $cabi_post_pato:pkg/iface@0.1.0#init)))
  ;; (component $pato:pkg/iface@0.1.0-shim-component
  ;;   (type (func (result string)))
  ;;   (import "import-func-init" (func (type 0)))
  ;;   (type (func (result string)))
  ;;   (export "init" (func 0) (func (type 1)))
  ;; )
  ;; (instance $pato:pkg/iface@0.1.0-shim-instance (instantiate $pato:pkg/iface@0.1.0-shim-component)
  ;;   (with "import-func-init" (func $init))
  ;; )
  ;; (export "pato:pkg/iface@0.1.0" (instance $pato:pkg/iface@0.1.0-shim-instance))
)