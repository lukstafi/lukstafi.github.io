open Types

let () =
  let src = In_channel.input_all stdin in
  let fail c =
    print_string
      ("error: " ^ (match c with
         | Parse -> "parse" | Arity -> "arity" | Undefined -> "undefined" | Unsafe -> "unsafe"
         | Unstratifiable -> "unstratifiable") ^ "\n");
    exit 1
  in
  match Parse.program src with
  | Error c -> fail c
  | Ok cs ->
    match Check.program cs with
    | Error c -> fail c
    | Ok strata ->
      let db = Eval.model strata cs in
      let buf = Buffer.create 1024 in
      List.iter
        (function
          | Query q ->
            List.iter (fun l -> Buffer.add_string buf l; Buffer.add_char buf '\n')
              (Output.answer db q)
          | CountQuery q ->
            List.iter (fun l -> Buffer.add_string buf l; Buffer.add_char buf '\n')
              (Output.count db q)
          | _ -> ())
        cs;
      print_string (Buffer.contents buf)
