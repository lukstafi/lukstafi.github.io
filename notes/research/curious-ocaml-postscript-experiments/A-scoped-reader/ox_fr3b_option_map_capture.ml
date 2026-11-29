(* Friction 3b: Option.map with a closure that calls the reader. *)
let with_lines = Oxcaml_scoped.with_lines
let pair = with_lines "three.txt" (fun next ->
  Option.map (fun a -> (a, next ())) (next ()))
