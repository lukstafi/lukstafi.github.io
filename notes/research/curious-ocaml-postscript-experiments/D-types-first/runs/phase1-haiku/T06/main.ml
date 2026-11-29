(* Entry point: see main.mli. *)

open Types

let category_name c =
  match c with
  | Parse -> "parse"
  | Arity -> "arity"
  | Unsafe -> "unsafe"
  | Unstratifiable -> "unstratifiable"

let run () =
  set_binary_mode_in stdin true;
  let input = In_channel.input_all stdin in
  let checked =
    match Dl_parser.parse (Dl_lexer.tokenize input) with
    | exception Parse_error -> Error Parse
    | program -> (
      match Static.check program with
      | Some cat -> Error cat
      | None -> Ok program)
  in
  let lines, status =
    match checked with
    | Error cat -> ([ "error: " ^ category_name cat ], 1)
    | Ok program ->
      let m = Eval.compute program in
      ( List.concat_map (fun c -> match c with Query a -> Answer.lines m a | Fact _ | Rule _ -> []) program,
        0 )
  in
  List.iter (fun l -> print_string l; print_char '\n') lines;
  exit status

let () = run ()
