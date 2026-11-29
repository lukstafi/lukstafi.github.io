(* Escape 9: return a lazy value whose forcing calls the reader. *)
let escaped =
  Oxcaml_scoped.with_lines "three.txt" (fun next -> lazy (next ()))
let () = ignore (Lazy.force escaped)
