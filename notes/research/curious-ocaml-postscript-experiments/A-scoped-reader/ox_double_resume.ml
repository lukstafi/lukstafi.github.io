(* Book, section 10.5, verbatim, plus a print. *)
type _ Effect.t += Pause : unit Effect.t

let () =
  match Effect.perform Pause with
  | () -> ()
  | effect Pause, k ->
      Effect.Deep.continue k ();
      (match Effect.Deep.continue k () with
       | () -> assert false
       | exception Effect.Continuation_already_resumed -> ())

let () = print_endline "second resumption raised Continuation_already_resumed"
