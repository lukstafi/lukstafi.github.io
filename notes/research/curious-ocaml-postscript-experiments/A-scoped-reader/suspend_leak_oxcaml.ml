(* A consumer suspends inside the scope by performing an effect; the handler,
   outside with_lines, forgets the continuation. Does close run?
   OxCaml version: the reader is local (see suspend_leak_ocaml.ml for 5.5.1). *)
module Scoped = struct
  let with_source ~acquire ~read ~close (consume : _ @ local -> _) =
    let resource = acquire () in
    let active = ref true in
    let next () =
      if not !active then invalid_arg "reader used outside its scope";
      read resource in
    Fun.protect
      ~finally:(fun () -> active := false; close resource)
      (fun () -> consume next)
end
type _ Effect.t += Pause : unit Effect.t
let closes = ref 0
let () =
  Out_channel.with_open_text "three.txt" (fun ch ->
    output_string ch "first\nsecond\nthird\n");
  (match
     Scoped.with_source
       ~acquire:(fun () -> open_in "three.txt")
       ~read:(fun ch -> try Some (input_line ch) with End_of_file -> None)
       ~close:(fun ch -> incr closes; close_in_noerr ch)
       (fun next -> ignore (next ()); Effect.perform Pause; ignore (next ()))
   with
   | () -> ()
   | effect Pause, _k -> ());   (* continuation forgotten *)
  Gc.full_major ();
  Printf.printf "after the scope was left: closes = %d\n" !closes
