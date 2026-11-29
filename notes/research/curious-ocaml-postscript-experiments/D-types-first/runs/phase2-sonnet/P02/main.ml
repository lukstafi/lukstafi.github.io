open Ast
let () =
  let input = In_channel.input_all stdin in
  let fail e =
    print_string ("error: " ^ e ^ "\n"); exit 1 in
  match Parse.program input with
  | exception Parse.Parse_error -> fail "parse"
  | cs ->
    (match Check.check cs with
     | Some Arity -> fail "arity"
     | Some Undefined -> fail "undefined"
     | Some Unsafe -> fail "unsafe"
     | Some Unstratifiable -> fail "unstratifiable"
     | Some Parse -> fail "parse"
     | None ->
       let m = Eval.compute cs in
       List.iter (function
           | Query a -> List.iter (fun l -> print_string (l ^ "\n")) (Query.answer m a)
           | CountQuery a -> List.iter (fun l -> print_string (l ^ "\n")) (Query.count_answer m a)
           | _ -> ()) cs)
