(* Escape 8: return the reader with exclave_. *)
let escaped =
  Oxcaml_scoped.with_lines "three.txt" (fun next -> exclave_ next)
let () = ignore (escaped ())
