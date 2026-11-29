(* Escape 12: hand the reader to another domain. *)
let () = Oxcaml_scoped.with_lines "three.txt" (fun next ->
  ignore (Domain.spawn (fun () -> next ())))
