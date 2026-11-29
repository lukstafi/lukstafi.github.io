open Ast

let check prog =
  let tbl = Hashtbl.create 16 in
  let ok = ref true in
  List.iter
    (fun c ->
       List.iter
         (fun a ->
            let n = List.length a.args in
            match Hashtbl.find_opt tbl a.pred with
            | None -> Hashtbl.add tbl a.pred n
            | Some m -> if m <> n then ok := false)
         (atoms_of_clause c))
    prog;
  if !ok then Ok () else Error "arity"
