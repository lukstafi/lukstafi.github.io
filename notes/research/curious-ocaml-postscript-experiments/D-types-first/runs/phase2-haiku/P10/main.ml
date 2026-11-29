let () =
  let s = In_channel.input_all stdin in
  let fail e =
    print_string ("error: " ^ e ^ "\n"); exit 1 in
  match Parse.program s with
  | None -> fail "parse"
  | Some p ->
    match Check.check p with
    | Error Types.Arity -> fail "arity"
    | Error Types.Undefined -> fail "undefined"
    | Error Types.Unsafe -> fail "unsafe"
    | Error Types.Unstratifiable -> fail "unstratifiable"
    | Error Types.Parse -> fail "parse"
    | Ok st ->
      List.iter (fun l -> print_string l; print_char '\n') (Eval.run p st)
