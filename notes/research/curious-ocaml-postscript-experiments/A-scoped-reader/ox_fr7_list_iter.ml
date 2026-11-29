(* Friction 7: List.iter with a closure calling the reader. *)
let with_lines = Oxcaml_scoped.with_lines
let () = with_lines "three.txt" (fun next ->
  List.iter (fun _ -> ignore (next ())) [1; 2])
