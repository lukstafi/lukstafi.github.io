(* Escape 3: the consumer returns a closure that captures the reader. *)
let escaped =
  Oxcaml_scoped.with_lines "three.txt" (fun next -> fun () -> next ())
let () = ignore (escaped ())
