open Lexer

exception Fail of string

let parse_program text =
  match tokenize text with
  | Error e -> Error e
  | Ok toks ->
    let pos = ref 0 in
    let peek () = toks.(!pos) in
    let peek2 () = if !pos + 1 < Array.length toks then toks.(!pos + 1) else Eof in
    let advance () = if toks.(!pos) <> Eof then incr pos in
    let fail msg = raise (Fail msg) in
    let expect t = if peek () = t then advance () else fail "unexpected token" in
    let term () =
      match peek () with
      | Lower s -> advance (); Syntax.Const (Value.Ident s)
      | Int n -> advance (); Syntax.Const (Value.Int n)
      | Upper s -> advance (); Syntax.Var s
      | Anon -> advance (); Syntax.Anon
      | _ -> fail "term expected"
    in
    let atom () =
      match peek () with
      | Lower p ->
        advance ();
        if peek () = Lparen then begin
          advance ();
          let args = ref [ term () ] in
          while peek () = Comma do
            advance ();
            args := term () :: !args
          done;
          expect Rparen;
          { Syntax.pred = p; Syntax.args = List.rev !args }
        end
        else { Syntax.pred = p; Syntax.args = [] }
      | _ -> fail "atom expected"
    in
    let comparison () =
      let t1 = term () in
      let op =
        match peek () with
        | Eq -> advance (); Syntax.Eq
        | Neq -> advance (); Syntax.Neq
        | _ -> fail "comparison operator expected"
      in
      let t2 = term () in
      Syntax.Cmp (t1, op, t2)
    in
    let literal () =
      match peek () with
      | Not -> advance (); Syntax.Neg (atom ())
      | Lower _ when peek2 () = Eq || peek2 () = Neq -> comparison ()
      | Lower _ -> Syntax.Pos (atom ())
      | Int _ | Upper _ | Anon -> comparison ()
      | _ -> fail "literal expected"
    in
    let clause () =
      match peek () with
      | Query_dash ->
        advance ();
        let a = atom () in
        expect Dot;
        Syntax.Query a
      | _ ->
        let h = atom () in
        (match peek () with
         | Dot -> advance (); Syntax.Fact h
         | Colon_dash ->
           advance ();
           let body = ref [ literal () ] in
           while peek () = Comma do
             advance ();
             body := literal () :: !body
           done;
           expect Dot;
           Syntax.Rule { Syntax.head = h; Syntax.body = List.rev !body }
         | _ -> fail "'.' or ':-' expected")
    in
    (try
       let clauses = ref [] in
       while peek () <> Eof do
         clauses := clause () :: !clauses
       done;
       Ok (List.rev !clauses)
     with Fail msg -> Error msg)
