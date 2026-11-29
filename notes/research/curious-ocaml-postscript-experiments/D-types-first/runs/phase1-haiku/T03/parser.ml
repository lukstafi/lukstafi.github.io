open Types

exception Parse_error

type state = { toks : token array; mutable pos : int }

let peek st = if st.pos < Array.length st.toks then Some st.toks.(st.pos) else None

let peek_at st k =
  let i = st.pos + k in
  if i < Array.length st.toks then Some st.toks.(i) else None

let advance st = st.pos <- st.pos + 1

let expect st t = if peek st = Some t then advance st else raise Parse_error

let parse_term st =
  match peek st with
  | Some (LOWER s) -> advance st; Const (Ident s)
  | Some (INT n) -> advance st; Const (Int n)
  | Some (UPPER s) -> advance st; Var s
  | Some ANON -> advance st; Anon
  | _ -> raise Parse_error

(* The predicate name has been consumed; reads the optional argument list. *)
let parse_atom_rest st name =
  if peek st = Some LPAREN then begin
    advance st;
    let first = parse_term st in
    let rec more acc =
      if peek st = Some COMMA then begin
        advance st;
        let t = parse_term st in
        more (t :: acc)
      end
      else List.rev acc
    in
    let args = more [ first ] in
    expect st RPAREN;
    { pred = name; args }
  end
  else { pred = name; args = [] }

let parse_atom st =
  match peek st with
  | Some (LOWER s) -> advance st; parse_atom_rest st s
  | _ -> raise Parse_error

(* Reads the rest of a comparison whose left term is already parsed. *)
let parse_cmp_rest st t1 =
  match peek st with
  | Some EQ -> advance st; Eq (t1, parse_term st)
  | Some NEQ -> advance st; Neq (t1, parse_term st)
  | _ -> raise Parse_error

let parse_literal st =
  match peek st with
  | Some NOT -> advance st; Neg (parse_atom st)
  | Some (LOWER s) when peek_at st 1 = Some EQ || peek_at st 1 = Some NEQ ->
      advance st;
      parse_cmp_rest st (Const (Ident s))
  | Some (LOWER _) -> Pos (parse_atom st)
  | Some (UPPER _ | ANON | INT _) -> parse_cmp_rest st (parse_term st)
  | _ -> raise Parse_error

let parse_clause st =
  match peek st with
  | Some QUERY ->
      advance st;
      let a = parse_atom st in
      expect st DOT;
      Query a
  | _ -> (
      let head = parse_atom st in
      match peek st with
      | Some DOT -> advance st; Fact head
      | Some IMPLIES ->
          advance st;
          let first = parse_literal st in
          let rec more acc =
            if peek st = Some COMMA then begin
              advance st;
              let l = parse_literal st in
              more (l :: acc)
            end
            else List.rev acc
          in
          let body = more [ first ] in
          expect st DOT;
          Rule (head, body)
      | _ -> raise Parse_error)

let parse (src : string) : program =
  let toks =
    try Array.of_list (Lexer.tokenize src) with Lexer.Lex_error -> raise Parse_error
  in
  let st = { toks; pos = 0 } in
  let rec loop acc =
    if st.pos >= Array.length st.toks then List.rev acc
    else loop (parse_clause st :: acc)
  in
  loop []
