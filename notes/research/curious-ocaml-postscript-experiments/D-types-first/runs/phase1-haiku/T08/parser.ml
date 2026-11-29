open Ast

exception Syntax

let parse src =
  match Lexer.tokenize src with
  | Error _ -> Error "parse"
  | Ok toks ->
    let st = ref toks in
    let fail () = raise Syntax in
    let peek () = match !st with [] -> None | t :: _ -> Some t in
    let peek2 () = match !st with _ :: t :: _ -> Some t | _ -> None in
    let advance () = match !st with [] -> fail () | _ :: r -> st := r in
    let expect t = if peek () = Some t then advance () else fail () in
    let parse_term () =
      match peek () with
      | Some (Lexer.LOWER s) -> advance (); Const (Value.Id s)
      | Some (Lexer.INT n) -> advance (); Const (Value.Int n)
      | Some (Lexer.UPPER s) -> advance (); Var s
      | Some Lexer.ANON -> advance (); Anon
      | _ -> fail ()
    in
    let parse_atom () =
      match peek () with
      | Some (Lexer.LOWER p) ->
        advance ();
        if peek () = Some Lexer.LPAREN then begin
          advance ();
          let first = parse_term () in
          let rec more acc =
            match peek () with
            | Some Lexer.COMMA -> advance (); more (parse_term () :: acc)
            | _ -> List.rev acc
          in
          let args = more [ first ] in
          expect Lexer.RPAREN;
          { pred = p; args }
        end
        else { pred = p; args = [] }
      | _ -> fail ()
    in
    let parse_cmp () =
      let t1 = parse_term () in
      let op =
        match peek () with
        | Some Lexer.EQ -> advance (); `Eq
        | Some Lexer.NEQ -> advance (); `Neq
        | _ -> fail ()
      in
      let t2 = parse_term () in
      Cmp (if op = `Eq then Eq (t1, t2) else Neq (t1, t2))
    in
    let parse_literal () =
      match peek () with
      | Some Lexer.NOT -> advance (); Neg (parse_atom ())
      | Some (Lexer.LOWER _)
        when peek2 () = Some Lexer.EQ || peek2 () = Some Lexer.NEQ ->
        parse_cmp ()
      | Some (Lexer.LOWER _) -> Pos (parse_atom ())
      | Some (Lexer.UPPER _ | Lexer.ANON | Lexer.INT _) -> parse_cmp ()
      | _ -> fail ()
    in
    let parse_clause () =
      match peek () with
      | Some Lexer.QUERY_DASH ->
        advance ();
        let a = parse_atom () in
        expect Lexer.DOT;
        Query a
      | Some (Lexer.LOWER _) ->
        let h = parse_atom () in
        (match peek () with
         | Some Lexer.DOT -> advance (); Fact h
         | Some Lexer.COLON_DASH ->
           advance ();
           let first = parse_literal () in
           let rec more acc =
             match peek () with
             | Some Lexer.COMMA -> advance (); more (parse_literal () :: acc)
             | _ -> List.rev acc
           in
           let body = more [ first ] in
           expect Lexer.DOT;
           Rule (h, body)
         | _ -> fail ())
      | _ -> fail ()
    in
    (try
       let rec loop acc =
         if !st = [] then List.rev acc else loop (parse_clause () :: acc)
       in
       Ok (loop [])
     with Syntax -> Error "parse")
