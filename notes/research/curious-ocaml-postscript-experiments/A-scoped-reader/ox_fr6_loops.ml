(* Friction 6: for and while loops calling the reader. *)
let with_lines = Oxcaml_scoped.with_lines
let () = with_lines "three.txt" (fun next ->
  for _ = 1 to 2 do
    print_endline (Option.value ~default:"<None>" (next ()))
  done)
let () = with_lines "three.txt" (fun next ->
  let continue = ref true in
  while !continue do
    match next () with
    | None -> continue := false
    | Some l -> print_endline ("while: " ^ l)
  done)
