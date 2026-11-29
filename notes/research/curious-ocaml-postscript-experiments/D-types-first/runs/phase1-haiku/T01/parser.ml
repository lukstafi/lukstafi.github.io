open Lexer

exception Fail of string

let parse src =
  match Lexer.tokenize src with
  | Error m -> Error m
  | Ok toks ->
      let toks = ref toks in
      let peek () = List.hd !toks in
      let peek2 () = match !toks with _ :: t :: _ -> t | _ -> EOF in
      let advance () = match !toks with _ :: (_ :: _ as r) -> toks := r | _ -> () in
      let expect t what = if peek () = t then advance () else raise (Fail what) in
      let term () =
        let t =
          match peek () with
          | LOWER w -> Ast.Id w
          | INT n -> Ast.Num n
          | UPPER v -> Ast.Var v
          | ANON -> Ast.Anon
          | _ -> raise (Fail "term")
        in
        advance ();
        t
      in
      let atom_after_name name =
        if peek () = LPAREN then begin
          advance ();
          let first = term () in
          let rec more acc =
            if peek () = COMMA then begin
              advance ();
              let t = term () in
              more (t :: acc)
            end
            else List.rev acc
          in
          let args = more [ first ] in
          expect RPAREN ")";
          { Ast.pred = name; args }
        end
        else { Ast.pred = name; args = [] }
      in
      let atom () =
        match peek () with
        | LOWER w ->
            advance ();
            atom_after_name w
        | _ -> raise (Fail "atom")
      in
      let comparison t1 =
        match peek () with
        | EQ ->
            advance ();
            Ast.Eq (t1, term ())
        | NEQ ->
            advance ();
            Ast.Neq (t1, term ())
        | _ -> raise (Fail "comparison")
      in
      let literal () =
        match peek () with
        | NOT ->
            advance ();
            Ast.Neg (atom ())
        | LOWER w when peek2 () = EQ || peek2 () = NEQ ->
            advance ();
            comparison (Ast.Id w)
        | LOWER _ -> Ast.Pos (atom ())
        | INT _ | UPPER _ | ANON -> comparison (term ())
        | _ -> raise (Fail "literal")
      in
      let clause () =
        match peek () with
        | QUERY ->
            advance ();
            let a = atom () in
            expect DOT ".";
            Ast.Query a
        | LOWER _ -> (
            let h = atom () in
            match peek () with
            | DOT ->
                advance ();
                Ast.Fact h
            | NECK ->
                advance ();
                let first = literal () in
                let rec more acc =
                  if peek () = COMMA then begin
                    advance ();
                    let l = literal () in
                    more (l :: acc)
                  end
                  else List.rev acc
                in
                let body = more [ first ] in
                expect DOT ".";
                Ast.Rule (h, body)
            | _ -> raise (Fail "clause"))
        | _ -> raise (Fail "clause")
      in
      let rec program acc =
        if peek () = EOF then List.rev acc
        else
          let c = clause () in
          program (c :: acc)
      in
      (try Ok (program []) with Fail m -> Error m)
