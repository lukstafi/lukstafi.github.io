(* Fix for friction 4c: call the local take in non-tail position. *)
let with_lines = Oxcaml_scoped.with_lines
let two = with_lines "three.txt" (fun next ->
  let rec take n =
    if n = 0 then [] else
    match next () with None -> [] | Some x -> x :: take (n - 1) in
  take 2 [@nontail])
let () = print_endline (String.concat ", " two)
