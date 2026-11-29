open Types

let () =
  let src = In_channel.input_all stdin in
  let parsed = try Some (Parser.parse src) with Parse_error -> None in
  match parsed with
  | None ->
    print_string "error: parse\n";
    exit 1
  | Some prog -> (
    match Check.check prog with
    | Some cat ->
      print_string ("error: " ^ Check.category_name cat ^ "\n");
      exit 1
    | None ->
      let model = Eval.compute prog (Check.stratify prog) in
      List.iter
        (function
          | Query q ->
            List.iter
              (fun line ->
                print_string line;
                print_char '\n')
              (Output.answer_lines model q)
          | Fact _ | Rule _ -> ())
        prog;
      exit 0)
