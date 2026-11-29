(* Can the handler token outlive the handler? Store it in a global ref. *)
type _ Effect.t += Ask : string Effect.t
let stash = ref None
let () =
  Effect.Deep.Safe.try_with (fun h () -> stash := Some h) ()
    { effc = fun _ -> None }
