(* The continuation is wrapped in a closure; a once closure may be called
   at most once. No Obj.magic. *)
type ('a, 'b) k = ('a, exn) result -> 'b
let continue k x = k (Ok x)
let discontinue k e = k (Error e)
type 'r handler =
  { effc : 'e. 'e Effect.t -> (('e, 'r) k @ once -> 'r) option }
let run f h =
  Effect.Deep.Safe.try_with f ()
    { effc = fun e ->
        match h.effc e with
        | None -> None
        | Some g ->
          Some (fun dk ->
            g (fun r ->
              match r with
              | Ok x -> Effect.Deep.continue dk x
              | Error ex -> Effect.Deep.discontinue dk ex)) }
