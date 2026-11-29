(* The double resumption without the exception handler. *)
type _ Effect.t += Pause : unit Effect.t

let () =
  match Effect.perform Pause with
  | () -> ()
  | effect Pause, k ->
      Effect.Deep.continue k ();
      Effect.Deep.continue k ()
