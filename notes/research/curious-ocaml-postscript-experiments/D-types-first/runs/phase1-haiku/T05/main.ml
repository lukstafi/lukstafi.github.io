let () =
  let text = In_channel.input_all stdin in
  let out, status = Driver.run text in
  print_string out;
  exit status
