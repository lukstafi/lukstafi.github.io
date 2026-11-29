(* A library module with no interface file and no annotation. *)
let rec take n next =
  if n = 0 then [] else
  match next () with None -> [] | Some x -> x :: take (n - 1) next
