(* Escape 5d: a local record with a local mutable field, captured by the
   consumer. Needs the consumer itself to be local: we call a copy of
   with_lines whose consume parameter is local. *)
type cell = { mutable f : (unit -> string option) option @@ local }
let with_lines_lc filename (consume : ((unit -> string option) @ local -> 'a) @ local) =
  let ch = open_in filename in
  let active = ref true in
  let next () =
    if not !active then invalid_arg "reader used outside its scope";
    try Some (input_line ch) with End_of_file -> None in
  Fun.protect ~finally:(fun () -> active := false; close_in_noerr ch)
    (fun () -> consume next) [@nontail]
let () =
  let c = stack_ { f = None } in
  with_lines_lc "three.txt" (fun next -> c.f <- Some next);
  match c.f with Some f -> ignore (f ()) | None -> ()
