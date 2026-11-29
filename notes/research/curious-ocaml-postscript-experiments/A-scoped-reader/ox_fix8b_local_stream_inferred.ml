(* The local stream of ox_fix8_local_stream.ml without the two parameter
   annotations: the compiler infers that lstake and lstream_of_reader take
   their arguments locally. The other five marks cannot be dropped. *)
let with_lines = Oxcaml_scoped.with_lines
type 'a lstream = LNil | LCons of 'a @@ global * (unit -> 'a lstream @ local)
let rec lstake n s =
  match s with
  | LCons (a, t) when n > 0 -> a :: lstake (n - 1) (t ())
  | _ -> []
let rec lstream_of_reader next = exclave_
  match next () with
  | None -> LNil
  | Some x -> LCons (x, fun () -> exclave_ lstream_of_reader next)
let first_lines n filename =
  with_lines filename (fun next -> lstake n (lstream_of_reader next) [@nontail])
let () =
  Out_channel.with_open_text "three.txt" (fun ch ->
    output_string ch "first\nsecond\nthird\n");
  print_endline (String.concat ", " (first_lines 2 "three.txt"))
