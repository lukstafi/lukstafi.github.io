(* As suspend_leak_oxcaml_safe.ml, but with_source takes a local consumer,
   so that it may capture the local handler token h. *)
let with_source ~acquire ~read ~close (consume : (_ @ local -> _) @ local) =
  let resource = acquire () in
  let active = ref true in
  let next () =
    if not !active then invalid_arg "reader used outside its scope";
    read resource in
  Fun.protect
    ~finally:(fun () -> active := false; close resource)
    (fun () -> consume next) [@nontail]
type _ Effect.t += Pause : unit Effect.t
let closes = ref 0
let () =
  Out_channel.with_open_text "three.txt" (fun ch ->
    output_string ch "first\nsecond\nthird\n");
  Effect.Deep.Safe.try_with
    (fun h () ->
       with_source
         ~acquire:(fun () -> open_in "three.txt")
         ~read:(fun ch -> try Some (input_line ch) with End_of_file -> None)
         ~close:(fun ch -> incr closes; close_in_noerr ch)
         (fun next -> ignore (next ()); Effect.Safe.perform h Pause) [@nontail])
    ()
    { effc = fun (type a) (e : a Effect.t) ->
        match e with
        | Pause -> Some (fun (_k : (a, _) Effect.Deep.continuation) -> ())
        | _ -> None };
  Printf.printf "after the scope was left: closes = %d\n" !closes
