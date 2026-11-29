let read_all ic =
  let buf = Buffer.create 65536 in
  let chunk = Bytes.create 65536 in
  let rec go () =
    let n = input ic chunk 0 (Bytes.length chunk) in
    if n > 0 then begin
      Buffer.add_subbytes buf chunk 0 n;
      go ()
    end
  in
  go ();
  Buffer.contents buf

let () =
  set_binary_mode_in stdin true;
  let src = read_all stdin in
  let ( let* ) = Result.bind in
  let result =
    let* prog = Parser.parse src in
    let* () = Arity.check prog in
    let* () = Safety.check prog in
    let* strata = Stratify.stratify prog in
    let db = Eval.model prog strata in
    Ok
      (List.concat_map
         (function Ast.Query q -> Query.answer db q | _ -> [])
         prog)
  in
  match result with
  | Error cat ->
    print_string ("error: " ^ cat ^ "\n");
    exit 1
  | Ok lines ->
    List.iter (fun l -> print_string l; print_char '\n') lines;
    exit 0
