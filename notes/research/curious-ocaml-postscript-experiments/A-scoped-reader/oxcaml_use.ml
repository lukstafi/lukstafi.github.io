(* Normal use of the OxCaml module: (a) early termination, (b) exception. *)
open Oxcaml_scoped
let file = "three.txt"
let () =
  Out_channel.with_open_text file (fun ch ->
    output_string ch "first\nsecond\nthird\n")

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
    (try "open, input_line gives " ^ input_line ch
     with Sys_error msg -> "closed (input_line raises Sys_error " ^ msg ^ ")")

let show = function Some s -> s | None -> "<None>"

let () =
  print_endline "(a) early termination";
  let two = with_lines_spy file (fun next ->
    let a = next () in let b = next () in [a; b]) in
  Printf.printf "  read: %s\n" (String.concat ", " (List.map show two));
  Printf.printf "  channel after scope: %s\n" (channel_closed ());
  print_endline "(b) consumer raises";
  (try ignore (with_lines_spy file (fun next ->
         ignore (next ()); failwith "consumer gave up"))
   with Failure m -> Printf.printf "  caught Failure %S\n" m);
  Printf.printf "  channel after scope: %s\n" (channel_closed ());
  (* Values read may leave the scope: strings are global. *)
  let first = with_lines file (fun next -> next ()) in
  Printf.printf "(d) a string read inside leaves the scope: %s\n" (show first)
