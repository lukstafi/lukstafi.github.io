(* A one-shot wrapper over Effect.Deep.Safe: the handler receives the
   continuation at mode once. *)
type ('a, 'b) k
val continue : ('a, 'b) k @ once -> 'a -> 'b
val discontinue : ('a, 'b) k @ once -> exn -> 'b
type 'r handler =
  { effc : 'e. 'e Effect.t -> (('e, 'r) k @ once -> 'r) option }
val run : (Effect.Handler.t @ local -> unit -> 'r) @ unyielding -> 'r handler -> 'r
