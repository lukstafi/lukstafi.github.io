(* Friction 4a: a top-level take, no annotation. *)
let with_lines = Oxcaml_scoped.with_lines
let rec take n next =
  if n = 0 then [] else
  match next () with None -> [] | Some x -> x :: take (n - 1) next
let two = with_lines "three.txt" (fun next -> take 2 next)
