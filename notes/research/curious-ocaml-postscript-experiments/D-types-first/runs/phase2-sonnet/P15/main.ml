open Types
let () =
  let s = In_channel.input_all stdin in
  let fail c = print_string ("error: " ^ c ^ "\n"); exit 1 in
  match Parse.program s with
  | exception Parse.Parse_error -> fail "parse"
  | cs ->
    (match Check.errors cs with
     | Some Parse -> fail "parse"
     | Some Arity -> fail "arity"
     | Some Undefined -> fail "undefined"
     | Some Unsafe -> fail "unsafe"
     | Some Unstratifiable -> fail "unstratifiable"
     | None ->
       let m = Eval.compute cs in
       let buf = Buffer.create 1024 in
       List.iter (function
         | Query q -> List.iter (fun l -> Buffer.add_string buf l; Buffer.add_char buf '\n') (Eval.answer m q)
         | CountQuery q -> List.iter (fun l -> Buffer.add_string buf l; Buffer.add_char buf '\n') (Eval.answer_count m q)
         | _ -> ()) cs;
       print_string (Buffer.contents buf))
