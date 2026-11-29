(* Forgetting the continuation through Oneshot, inside Fun.protect. *)
type _ Effect.t += Pause : unit Effect.t
let released = ref 0
let () =
  Oneshot.run
    (fun h () ->
       Fun.protect ~finally:(fun () -> incr released)
         (fun () -> Effect.Safe.perform h Pause) [@nontail])
    { effc = fun (type e) (e : e Effect.t) ->
        match e with
        | Pause -> Some (fun (_k : (e, _) Oneshot.k) -> ())
        | _ -> None };
  Printf.printf "handler forgot k; released = %d\n" !released
