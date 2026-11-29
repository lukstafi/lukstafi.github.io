(* Escape 6: Obj.magic on the reader. *)
let escaped : unit -> string option =
  Oxcaml_scoped.with_lines "three.txt" (fun next -> Obj.magic next)
let () = ignore (escaped ())
