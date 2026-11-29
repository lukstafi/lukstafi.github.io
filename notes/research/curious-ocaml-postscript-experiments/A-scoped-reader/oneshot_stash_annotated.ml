(* Store the once continuation in a global ref, to resume it later.
   No cast; the parameter is annotated @ once. *)
type _ Effect.t += Pause : unit Effect.t
let stash : (unit, unit) Oneshot.k option ref = ref None
let () =
  Oneshot.run (fun h () -> Effect.Safe.perform h Pause)
    { effc = fun (type e) (e : e Effect.t) ->
        match e with
        | Pause -> Some (fun (k : (e, unit) Oneshot.k @ once) -> stash := Some k)
        | _ -> None }
