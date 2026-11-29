let () =
  let src = In_channel.input_all stdin in
  let fail c = print_string ("error: " ^ Check.category_name c ^ "\n"); exit 1 in
  match Parser.parse src with
  | Error () -> fail Types.Parse
  | Ok cs ->
    (match Check.check cs with
     | Some c -> fail c
     | None ->
       let m = Eval.model cs in
       List.iter (function
           | Types.Query a -> List.iter print_endline (Eval.answer m a)
           | Types.CQuery a -> List.iter print_endline (Eval.answer ~count:true m a)
           | _ -> ()) cs)
