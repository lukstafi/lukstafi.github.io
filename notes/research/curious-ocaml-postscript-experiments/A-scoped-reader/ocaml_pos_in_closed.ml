(* Side check: does pos_in fail on a closed in_channel? (It was the first
   probe used in ocaml_scoped.ml; input_line replaced it.) *)
let () =
  Out_channel.with_open_text "three.txt" (fun ch -> output_string ch "first\n");
  let ch = open_in "three.txt" in
  close_in ch;
  (match pos_in ch with
   | n -> Printf.printf "pos_in after close_in returned %d\n" n
   | exception Sys_error m -> Printf.printf "pos_in raised Sys_error %s\n" m);
  (match input_line ch with
   | l -> Printf.printf "input_line returned %s\n" l
   | exception Sys_error m -> Printf.printf "input_line raised Sys_error %s\n" m)
