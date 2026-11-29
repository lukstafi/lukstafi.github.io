open Ast
open Lexer

let parse s =
  let toks = Array.of_list (Lexer.tokenize s) in
  let last = Array.length toks - 1 in
  let pos = ref 0 in
  let peek () = toks.(!pos) in
  let peek2 () = if !pos < last then toks.(!pos + 1) else EOF in
  let advance () = if !pos < last then incr pos in
  let expect t = if peek () = t then advance () else raise Ast.Parse_error in
  let parse_term () =
    match peek () with
    | LOWER w -> advance (); Const (Ident w)
    | INT n -> advance (); Const (Int n)
    | UPPER v -> advance (); Var v
    | ANON -> advance (); Anon
    | _ -> raise Ast.Parse_error
  in
  let parse_atom () =
    match peek () with
    | LOWER p ->
        advance ();
        if peek () = LPAREN then begin
          advance ();
          let first = parse_term () in
          let rec more acc =
            if peek () = COMMA then begin
              advance ();
              more (parse_term () :: acc)
            end
            else List.rev acc
          in
          let args = more [ first ] in
          expect RPAREN;
          { pred = p; args }
        end
        else { pred = p; args = [] }
    | _ -> raise Ast.Parse_error
  in
  let parse_literal () =
    match peek () with
    | NOT -> advance (); Neg (parse_atom ())
    | LOWER _ when peek2 () = EQ || peek2 () = NEQ ->
        let t1 = parse_term () in
        let op = peek () in
        advance ();
        let t2 = parse_term () in
        if op = EQ then Eq (t1, t2) else Neq (t1, t2)
    | LOWER _ -> Pos (parse_atom ())
    | UPPER _ | ANON | INT _ ->
        let t1 = parse_term () in
        let op = peek () in
        advance ();
        let t2 = parse_term () in
        if op = EQ then Eq (t1, t2)
        else if op = NEQ then Neq (t1, t2)
        else raise Ast.Parse_error
    | _ -> raise Ast.Parse_error
  in
  let parse_clause () =
    match peek () with
    | QUERY_OPEN ->
        advance ();
        let a = parse_atom () in
        expect DOT;
        Query a
    | LOWER _ -> (
        let head = parse_atom () in
        match peek () with
        | DOT -> advance (); Fact head
        | TURNSTILE ->
            advance ();
            let first = parse_literal () in
            let rec more acc =
              if peek () = COMMA then begin
                advance ();
                more (parse_literal () :: acc)
              end
              else List.rev acc
            in
            let body = more [ first ] in
            expect DOT;
            Rule { head; body }
        | _ -> raise Ast.Parse_error)
    | _ -> raise Ast.Parse_error
  in
  let rec loop acc =
    if peek () = EOF then List.rev acc else loop (parse_clause () :: acc)
  in
  loop []
