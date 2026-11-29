(* Escape 1: the consumer returns the reader. *)
let escaped = Oxcaml_scoped.with_lines "three.txt" (fun next -> next)
let () = ignore (escaped ())
