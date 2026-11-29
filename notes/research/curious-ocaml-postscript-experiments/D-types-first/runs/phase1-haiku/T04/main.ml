let () =
  let input = In_channel.input_all stdin in
  let out, code = Driver.run input in
  print_string out;
  exit code
