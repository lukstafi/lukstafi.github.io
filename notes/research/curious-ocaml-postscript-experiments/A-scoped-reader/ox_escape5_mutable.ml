(* Escape 5: store the reader in a mutable field of a record allocated
   locally outside the scope. *)
type cell = { mutable f : (unit -> string option) option }
let () =
  let local_ c = { f = None } in
  Oxcaml_scoped.with_lines "three.txt" (fun next -> c.f <- Some next);
  match c.f with Some f -> ignore (f ()) | None -> ()
