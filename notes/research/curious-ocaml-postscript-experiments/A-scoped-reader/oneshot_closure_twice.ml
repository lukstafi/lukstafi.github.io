(* Wrap the once continuation in a closure and call the closure twice. *)
type _ Effect.t += Pause : unit Effect.t
let () =
  Oneshot.run (fun h () -> Effect.Safe.perform h Pause)
    { effc = fun (type e) (e : e Effect.t) ->
        match e with
        | Pause -> Some (fun (k : (e, unit) Oneshot.k) ->
            let resume () = Oneshot.continue k () in
            resume (); resume ())
        | _ -> None }
