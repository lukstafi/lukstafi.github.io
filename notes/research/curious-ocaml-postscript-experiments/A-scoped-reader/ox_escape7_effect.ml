(* Escape 7: perform an effect carrying the reader to a handler outside
   the scope. *)
type _ Effect.t += Leak : (unit -> string option) -> unit Effect.t
let stash = ref None
let () =
  match Oxcaml_scoped.with_lines "three.txt"
          (fun next -> Effect.perform (Leak next)) with
  | () -> ()
  | effect Leak f, k -> stash := Some f; Effect.Deep.continue k ()
let () = match !stash with Some f -> ignore (f ()) | None -> ()
