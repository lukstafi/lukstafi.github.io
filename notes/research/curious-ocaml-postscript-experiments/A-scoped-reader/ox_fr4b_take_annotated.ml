(* Friction 4b: a top-level take, reader parameter annotated local. *)
let with_lines = Oxcaml_scoped.with_lines
let rec take n (next @ local) =
  if n = 0 then [] else
  match next () with None -> [] | Some x -> x :: take (n - 1) next
let two = with_lines "three.txt" (fun next -> take 2 next)
let () = print_endline (String.concat ", " two)
