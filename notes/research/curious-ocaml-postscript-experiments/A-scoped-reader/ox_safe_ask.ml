(* Chapter 10's Ask example against Effect.Safe. *)
type _ Effect.t += Ask : string Effect.t
type _ Effect.t += Other : int Effect.t

let greeting h () = "Hello, " ^ Effect.Safe.perform h Ask

(* A caller between the handler and the perform. *)
let polite h () = greeting h () ^ "!"

let answer () =
  Effect.Deep.Safe.try_with polite ()
    { effc = fun (type a) (e : a Effect.t) ->
        match e with
        | Ask -> Some (fun (k : (a, _) Effect.Deep.continuation) ->
            Effect.Deep.continue k "reader")
        | _ -> None }

(* The handler handles Ask only; the computation performs Other. *)
let mismatch () =
  Effect.Deep.Safe.try_with
    (fun h () -> string_of_int (Effect.Safe.perform h Other))
    ()
    { effc = fun (type a) (e : a Effect.t) ->
        match e with
        | Ask -> Some (fun (k : (a, _) Effect.Deep.continuation) ->
            Effect.Deep.continue k "reader")
        | _ -> None }

let () =
  print_endline (answer ());
  match mismatch () with
  | s -> print_endline ("mismatch returned " ^ s)
  | exception Effect.Unhandled Other ->
    print_endline "mismatch raised Effect.Unhandled Other"
