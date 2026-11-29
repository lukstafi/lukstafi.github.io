(* The Ask example through Oneshot: resumed once. *)
type _ Effect.t += Ask : string Effect.t
let greeting h () = "Hello, " ^ Effect.Safe.perform h Ask
let () =
  print_endline
    (Oneshot.run greeting
       { effc = fun (type e) (e : e Effect.t) ->
           match e with
           | Ask -> Some (fun (k : (e, _) Oneshot.k) -> Oneshot.continue k "reader")
           | _ -> None })
