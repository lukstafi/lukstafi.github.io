(* Friction 5: Fun.protect inside the consumer, work calls the reader. *)
let with_lines = Oxcaml_scoped.with_lines
let first = with_lines "three.txt" (fun next ->
  Fun.protect ~finally:(fun () -> print_endline "inner finally")
    (fun () -> next ()))
let () = print_endline (Option.value ~default:"<None>" first)
