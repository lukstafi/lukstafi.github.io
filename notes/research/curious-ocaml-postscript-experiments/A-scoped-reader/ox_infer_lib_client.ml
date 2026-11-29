(* A client in another compilation unit hands the library a local reader. *)
let two = Oxcaml_scoped.with_lines "three.txt" (fun next -> Ox_infer_lib_take.take 2 next)
let () = print_endline (String.concat ", " two)
