(* Escape 2: the consumer stores the reader in a global ref. *)
let stash : (unit -> string option) option ref = ref None
let () = Oxcaml_scoped.with_lines "three.txt" (fun next -> stash := Some next)
let () = match !stash with Some f -> ignore (f ()) | None -> ()
