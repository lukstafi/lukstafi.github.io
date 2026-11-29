(* Resuming twice through Oneshot. *)
type _ Effect.t += Pause : unit Effect.t
let () =
  Oneshot.run (fun h () -> Effect.Safe.perform h Pause)
    { effc = fun (type e) (e : e Effect.t) ->
        match e with
        | Pause -> Some (fun (k : (e, _) Oneshot.k) ->
            Oneshot.continue k ();
            Oneshot.continue k ())
        | _ -> None }
