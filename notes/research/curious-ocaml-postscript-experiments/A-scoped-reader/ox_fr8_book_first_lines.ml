(* Friction 8: the book's own first_lines (Chapter 8): a lazy stream over
   the reader, consumed inside the scope by stake. *)
let with_lines = Oxcaml_scoped.with_lines
type 'a stream = SNil | SCons of 'a * (unit -> 'a stream)
let rec stake n = function
  | SCons (a, s) when n > 0 -> a :: stake (n - 1) (s ())
  | _ -> []
let rec stream_of_reader next =
  match next () with
  | None -> SNil
  | Some x -> SCons (x, fun () -> stream_of_reader next)
let first_lines n filename =
  with_lines filename (fun next -> stake n (stream_of_reader next))
