(* Escape 4: raise an exception carrying the reader out of the scope. *)
exception Leak of (unit -> string option)
let () =
  try Oxcaml_scoped.with_lines "three.txt" (fun next -> raise (Leak next))
  with Leak f -> ignore (f ())
