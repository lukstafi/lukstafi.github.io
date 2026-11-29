open Ast

let error_text = function
  | Parse -> "error: parse"
  | Arity -> "error: arity"
  | Unsafe -> "error: unsafe"
  | Unstratifiable -> "error: unstratifiable"

let run input =
  let fail c = (error_text c ^ "\n", 1) in
  match Lexer.tokenize input with
  | Error () -> fail Parse
  | Ok toks -> (
    match Parser.parse toks with
    | Error () -> fail Parse
    | Ok prog ->
      if not (Checks.arity_ok prog) then fail Arity
      else if not (Checks.safe prog) then fail Unsafe
      else (
        match Stratify.stratify prog with
        | None -> fail Unstratifiable
        | Some strata ->
          let db = Eval.model prog strata in
          let lines = List.concat_map (function Query a -> Query.answer db a | Fact _ | Rule _ -> []) prog in
          (String.concat "" (List.map (fun l -> l ^ "\n") lines), 0)))
