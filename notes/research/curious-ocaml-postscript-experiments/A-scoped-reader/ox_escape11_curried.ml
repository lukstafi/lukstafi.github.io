(* Escape 11: a curried two-argument consumer, so that with_lines returns
   its partial application. *)
let escaped = Oxcaml_scoped.with_lines "three.txt" (fun next () -> next ())
let () = ignore (escaped ())
