(* A function that performs without being given a token. *)
type _ Effect.t += Ask : string Effect.t
let greeting () = "Hello, " ^ Effect.Safe.perform Ask
