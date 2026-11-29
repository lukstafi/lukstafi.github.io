open Types

let parse (src : string) : program =
  let toks = ref (Lexer.tokenize src) in
  let peek () = match !toks with t :: _ -> t | [] -> EOF in
  let peek2 () = match !toks with _ :: t :: _ -> t | _ -> EOF in
  let advance () = match !toks with _ :: r when r <> [] -> toks := r | _ -> () in
  let expect t = if peek () = t then advance () else raise Parse_error in
  let parse_term () =
    match peek () with
    | LOWER w -> advance (); Const (Id w)
    | INT n -> advance (); Const (Int n)
    | UPPER v -> advance (); Var v
    | ANON -> advance (); Anon
    | _ -> raise Parse_error
  in
  let parse_atom () =
    match peek () with
    | LOWER name ->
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
        { pred = name; args }
      end
      else { pred = name; args = [] }
    | _ -> raise Parse_error
  in
  let parse_comparison () =
    let t1 = parse_term () in
    let op =
      match peek () with
      | EQ -> Eq
      | NEQ -> Neq
      | _ -> raise Parse_error
    in
    advance ();
    let t2 = parse_term () in
    Cmp (t1, op, t2)
  in
  let parse_literal () =
    match peek () with
    | KW_NOT ->
      advance ();
      Neg (parse_atom ())
    | LOWER _ when peek2 () = EQ || peek2 () = NEQ -> parse_comparison ()
    | LOWER _ -> Pos (parse_atom ())
    | UPPER _ | ANON | INT _ -> parse_comparison ()
    | _ -> raise Parse_error
  in
  let parse_body () =
    let first = parse_literal () in
    let rec more acc =
      if peek () = COMMA then begin
        advance ();
        more (parse_literal () :: acc)
      end
      else List.rev acc
    in
    more [ first ]
  in
  let parse_clause () =
    match peek () with
    | QUERY_DASH ->
      advance ();
      let a = parse_atom () in
      expect DOT;
      Query a
    | _ -> (
      let head = parse_atom () in
      match peek () with
      | DOT ->
        advance ();
        Fact head
      | COLON_DASH ->
        advance ();
        let body = parse_body () in
        expect DOT;
        Rule (head, body)
      | _ -> raise Parse_error)
  in
  let rec loop acc =
    if peek () = EOF then List.rev acc else loop (parse_clause () :: acc)
  in
  loop []
