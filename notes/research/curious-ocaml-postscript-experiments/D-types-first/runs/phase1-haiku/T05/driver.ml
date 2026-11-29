let category_name = function
  | Syntax.Parse -> "parse"
  | Syntax.Arity -> "arity"
  | Syntax.Unsafe -> "unsafe"
  | Syntax.Unstratifiable -> "unstratifiable"

let run text =
  match Parser.parse_program text with
  | Error _ -> ("error: parse\n", 1)
  | Ok prog -> (
    match Analysis.check prog with
    | Error cat -> ("error: " ^ category_name cat ^ "\n", 1)
    | Ok strata ->
      let db = Eval.model prog strata in
      let lines =
        List.concat_map (function Syntax.Query q -> Query.render db q | _ -> []) prog
      in
      (String.concat "" (List.map (fun l -> l ^ "\n") lines), 0))
