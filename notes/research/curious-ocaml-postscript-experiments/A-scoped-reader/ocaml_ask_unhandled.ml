(* Chapter 10's Ask, performed with no handler installed (OCaml 5.5.1). *)
type _ Effect.t += Ask : string Effect.t
let greeting () = "Hello, " ^ Effect.perform Ask
let () = print_endline (greeting ())
