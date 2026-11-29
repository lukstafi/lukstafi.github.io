(* Friction 3a: Option.map on a value read (the closure does not capture
   the reader). *)
let with_lines = Oxcaml_scoped.with_lines
let len = with_lines "three.txt" (fun next -> Option.map String.length (next ()))
