(* Book module, unchanged (projects/streams/scoped.ml). *)
let with_source ~acquire ~read ~close consume =
  let resource = acquire () in
  let active = ref true in
  let next () =
    if not !active then
      invalid_arg "reader used outside its scope";
    read resource in
  Fun.protect
    ~finally:(fun () -> active := false; close resource)
    (fun () -> consume next)

let with_lines filename consume =
  with_source
    ~acquire:(fun () -> open_in filename)
    ~read:(fun ch ->
      try Some (input_line ch) with End_of_file -> None)
    ~close:close_in_noerr consume

(* Test harness. *)
let file = "three.txt"
let () =
  Out_channel.with_open_text file (fun ch ->
    output_string ch "first\nsecond\nthird\n")

(* Spy on the channel: recover it to test whether it was closed. *)
let last_channel = ref None
let with_lines_spy filename consume =
  with_source
    ~acquire:(fun () -> let ch = open_in filename in
               last_channel := Some ch; ch)
    ~read:(fun ch ->
      try Some (input_line ch) with End_of_file -> None)
    ~close:(fun ch -> print_endline "  [close_in_noerr called]";
             close_in_noerr ch) consume

let channel_closed () =
  match !last_channel with
  | None -> "no channel"
  | Some ch ->
    (* Reading from it would return the third line if it were open. *)
    (try "open, input_line gives " ^ input_line ch
     with Sys_error msg -> "closed (input_line raises Sys_error " ^ msg ^ ")")

let show = function Some s -> s | None -> "<None>"

let () =
  (* (a) first two lines of a three-line file. *)
  print_endline "(a) early termination";
  let two = with_lines_spy file (fun next ->
    let a = next () in let b = next () in [a; b]) in
  Printf.printf "  read: %s\n" (String.concat ", " (List.map show two));
  Printf.printf "  channel after scope: %s\n" (channel_closed ());
  (* (b) the consumer raises. *)
  print_endline "(b) consumer raises";
  (try ignore (with_lines_spy file (fun next ->
         ignore (next ()); failwith "consumer gave up"))
   with Failure m -> Printf.printf "  caught Failure %S\n" m);
  Printf.printf "  channel after scope: %s\n" (channel_closed ());
  (* (c1) escape: return next itself. *)
  print_endline "(c1) consumer returns next";
  let escaped = with_lines file (fun next -> next) in
  (try print_endline (show (escaped ()))
   with Invalid_argument m -> Printf.printf "  Invalid_argument %S\n" m);
  (* (c2) escape: a closure calling next. *)
  print_endline "(c2) consumer returns a closure calling next";
  let escaped2 = with_lines file (fun next -> fun () -> next ()) in
  (try print_endline (show (escaped2 ()))
   with Invalid_argument m -> Printf.printf "  Invalid_argument %S\n" m);
  (* (c3) escape without the check: the last call, uncaught. *)
  print_endline "(c3) escaped reader called, exception not caught";
  print_endline (show (escaped ()))
