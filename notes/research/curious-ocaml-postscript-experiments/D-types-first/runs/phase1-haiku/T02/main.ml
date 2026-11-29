(* Reads a Datalog program on standard input and answers its queries. *)

let fail category =
  print_string ("error: " ^ category ^ "\n");
  exit 1

let () =
  let input = In_channel.input_all stdin in
  let prog =
    try Parser.parse input with Ast.Parse_error -> fail "parse"
  in
  match Check.check prog with
  | Error category -> fail category
  | Ok strata ->
      let db = Eval.run prog strata in
      List.iter
        (function
          | Ast.Query q ->
              List.iter
                (fun line -> print_string (line ^ "\n"))
                (Query.answer db q)
          | Ast.Fact _ | Ast.Rule _ -> ())
        prog
