open Types
let () =
  let s = In_channel.input_all stdin in
  let fail e =
    print_endline ("error: " ^ (match e with
      | Parse -> "parse" | Arity -> "arity" | Undefined -> "undefined"
      | Unsafe -> "unsafe" | Unstratifiable -> "unstratifiable"));
    exit 1 in
  match Parse.program s with
  | exception Parse.Parse_error -> fail Parse
  | cs ->
    (match Check.check cs with
     | Some e -> fail e
     | None ->
       let m = Eval.compute cs (Check.strata cs) in
       List.iter (function
         | Query q -> List.iter print_endline (Eval.answer m q)
         | CountQuery q -> List.iter print_endline (Eval.count_answer m q)
         | _ -> ()) cs)
