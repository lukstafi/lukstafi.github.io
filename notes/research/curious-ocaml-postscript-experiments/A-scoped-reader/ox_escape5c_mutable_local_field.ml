(* Escape 5c: a mutable field declared with a local modality, in a
   global record. *)
type cell = { mutable f : (unit -> string option) option @@ local }
let c = { f = None }
let () =
  Oxcaml_scoped.with_lines "three.txt" (fun next -> c.f <- Some next);
  match c.f with Some f -> ignore (f ()) | None -> ()
