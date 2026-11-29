let main () =
  let src = In_channel.input_all stdin in
  let fail c =
    print_string ("error: " ^ Ast.category_name c ^ "\n");
    exit 1
  in
  match Parser.parse src with
  | Error _ -> fail Ast.Parse
  | Ok prog -> (
      match Check.check prog with
      | Error c -> fail c
      | Ok strata ->
          let db = Eval.model prog strata in
          List.iter
            (function
              | Ast.Query q ->
                  List.iter (fun l -> print_string (l ^ "\n")) (Query.answer db q)
              | Ast.Fact _ | Ast.Rule _ -> ())
            prog;
          exit 0)

let () = main ()
