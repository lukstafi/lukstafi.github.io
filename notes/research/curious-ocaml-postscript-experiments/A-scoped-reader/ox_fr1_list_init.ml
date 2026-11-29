(* Friction 1: List.init with a closure calling the local reader. *)
let with_lines = Oxcaml_scoped.with_lines
let two = with_lines "three.txt" (fun next -> List.init 2 (fun _ -> next ()))
