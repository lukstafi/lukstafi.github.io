(* Fix for friction 5: Fun.protect in non-tail position. *)
let with_lines = Oxcaml_scoped.with_lines
let first = with_lines "three.txt" (fun next ->
  Fun.protect ~finally:(fun () -> print_endline "inner finally")
    (fun () -> next ()) [@nontail])
let () = print_endline (Option.value ~default:"<None>" first)
