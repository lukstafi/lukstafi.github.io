(* Friction 4d: take behind a signature written in ordinary OCaml style,
   as an .mli without mode annotations would declare it. *)
let with_lines = Oxcaml_scoped.with_lines
module M : sig val take : int -> (unit -> 'a option) -> 'a list end = struct
  let rec take n next =
    if n = 0 then [] else
    match next () with None -> [] | Some x -> x :: take (n - 1) next
end
let two = with_lines "three.txt" (fun next -> M.take 2 next)
