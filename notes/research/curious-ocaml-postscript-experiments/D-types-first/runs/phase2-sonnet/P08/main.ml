open Types

let () =
  let input = In_channel.input_all stdin in
  let fail c = print_string ("error: " ^ c ^ "\n"); exit 1 in
  match Parse.program input with
  | exception Parse.Parse_error -> fail "parse"
  | p ->
    (match Check.errors p with
     | Some Parse -> fail "parse"
     | Some Arity -> fail "arity"
     | Some Undefined -> fail "undefined"
     | Some Unsafe -> fail "unsafe"
     | Some Unstratifiable -> fail "unstratifiable"
     | None ->
       let m = Eval.model p in
       let buf = Buffer.create 256 in
       List.iter (function
           | Query a ->
             List.iter (fun l -> Buffer.add_string buf l; Buffer.add_char buf '\n')
               (Eval.answer m a)
           | CountQuery a ->
             List.iter (fun l -> Buffer.add_string buf l; Buffer.add_char buf '\n')
               (Eval.count_answer m a)
           | _ -> ()) p;
       print_string (Buffer.contents buf))
