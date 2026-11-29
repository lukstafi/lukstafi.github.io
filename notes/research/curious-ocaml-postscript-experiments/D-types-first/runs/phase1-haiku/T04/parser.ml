open Ast

exception Fail

let parse toks =
  let toks = Array.of_list toks in
  let n = Array.length toks in
  let pos = ref 0 in
  let peek () = if !pos < n then Some toks.(!pos) else None in
  let peek_at k = if !pos + k < n then Some toks.(!pos + k) else None in
  let advance () = incr pos in
  let expect t = if peek () = Some t then advance () else raise Fail in
  let term () =
    match peek () with
    | Some (Lower s) -> advance (); Const (Id s)
    | Some (Integer k) -> advance (); Const (Int k)
    | Some (Upper s) -> advance (); Var s
    | Some Anon -> advance (); Wild
    | _ -> raise Fail
  in
  (* the arguments of an atom, after its opening parenthesis: one or more terms, then [)] *)
  let args () =
    let first = term () in
    let rec more acc =
      if peek () = Some Comma then begin
        advance ();
        more (term () :: acc)
      end
      else List.rev acc
    in
    let ts = more [ first ] in
    expect Rparen;
    ts
  in
  let atom () =
    match peek () with
    | Some (Lower p) ->
      advance ();
      if peek () = Some Lparen then begin
        advance ();
        { pred = p; args = args () }
      end
      else { pred = p; args = [] }
    | _ -> raise Fail
  in
  let comparison () =
    let l = term () in
    match peek () with
    | Some Equal -> advance (); Cmp_eq (l, term ())
    | Some Unequal -> advance (); Cmp_neq (l, term ())
    | _ -> raise Fail
  in
  let literal () =
    match peek () with
    | Some Not -> advance (); Negated (atom ())
    | Some (Lower _) when peek_at 1 = Some Equal || peek_at 1 = Some Unequal -> comparison ()
    | Some (Lower _) -> Atom (atom ())
    | Some (Integer _ | Upper _ | Anon) -> comparison ()
    | _ -> raise Fail
  in
  let rec literals acc =
    let l = literal () in
    if peek () = Some Comma then begin
      advance ();
      literals (l :: acc)
    end
    else List.rev (l :: acc)
  in
  let clause () =
    match peek () with
    | Some Ask ->
      advance ();
      let a = atom () in
      expect Dot;
      Query a
    | Some (Lower _) -> begin
        let h = atom () in
        match peek () with
        | Some Dot -> advance (); Fact h
        | Some Neck ->
          advance ();
          let body = literals [] in
          expect Dot;
          Rule (h, body)
        | _ -> raise Fail
      end
    | _ -> raise Fail
  in
  let rec program acc =
    if !pos >= n then List.rev acc else program (clause () :: acc)
  in
  try Ok (program []) with Fail -> Error ()
