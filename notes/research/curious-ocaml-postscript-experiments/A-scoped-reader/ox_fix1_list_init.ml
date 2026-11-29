(* Fix for friction 1: a local-accepting init, closure passed non-tail. *)
let with_lines = Oxcaml_scoped.with_lines
let rec init_local i n (f @ local) =
  if i >= n then [] else let x = f i in x :: init_local (i + 1) n f
let two = with_lines "three.txt" (fun next ->
  init_local 0 2 (fun _ -> next ()) [@nontail])
let () = print_endline (String.concat ", " (List.map Option.get two))
