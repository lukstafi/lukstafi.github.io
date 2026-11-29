(* Friction 4c: take defined inside the consumer, capturing the reader. *)
let with_lines = Oxcaml_scoped.with_lines
let two = with_lines "three.txt" (fun next ->
  let rec take n =
    if n = 0 then [] else
    match next () with None -> [] | Some x -> x :: take (n - 1) in
  take 2)
let () = print_endline (String.concat ", " two)
