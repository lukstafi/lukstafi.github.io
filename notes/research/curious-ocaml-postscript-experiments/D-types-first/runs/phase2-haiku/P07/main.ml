let read_all ic =
  let buf = Buffer.create 4096 in
  (try
     while true do Buffer.add_channel buf ic 1 done
   with End_of_file -> ());
  Buffer.contents buf

let () =
  set_binary_mode_in stdin true;
  let src = read_all stdin in
  match Reader.parse src with
  | exception Reader.Parse_error -> print_string "error: parse\n"; exit 1
  | cls ->
    (match Check.check cls with
     | Some e -> print_string ("error: " ^ Check.name e ^ "\n"); exit 1
     | None ->
       let db = Eval.model cls (Check.stratify cls) in
       List.iter
         (function
           | Ast.Query q -> List.iter print_endline (Eval.answer db q)
           | Ast.CountQuery q -> List.iter print_endline (Eval.count_answer db q)
           | _ -> ())
         cls)
