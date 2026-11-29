(* The token in a closure stored in a global ref, called after the handler
   has returned. *)
type _ Effect.t += Ask : string Effect.t
let stash = ref None
let () =
  Effect.Deep.Safe.try_with
    (fun h () -> stash := Some (fun () -> Effect.Safe.perform h Ask)) ()
    { effc = fun _ -> None }
let () = match !stash with Some f -> print_endline (f ()) | None -> ()
