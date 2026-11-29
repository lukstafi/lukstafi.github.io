(* Fix for friction 3b: match instead of Option.map. *)
let with_lines = Oxcaml_scoped.with_lines
let pair = with_lines "three.txt" (fun next ->
  match next () with None -> None | Some a -> Some (a, next ()))
