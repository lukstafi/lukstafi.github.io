(* First attempt at fix 8, kept for its error: stream elements are local
   too, unless the field carries @@ global. *)
let with_lines = Oxcaml_scoped.with_lines
type 'a lstream = LNil | LCons of 'a * (unit -> 'a lstream @ local)
let rec lstake n (s @ local) =
  match s with
  | LCons (a, t) when n > 0 -> a :: lstake (n - 1) (t ())
  | _ -> []
