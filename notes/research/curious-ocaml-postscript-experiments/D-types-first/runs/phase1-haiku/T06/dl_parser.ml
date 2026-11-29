(* Syntactic analysis: see dl_parser.mli. Recursive descent over the grammar
   of SPEC section 3. *)

open Types

type state = { toks : token array; mutable pos : int }

let peek st = if st.pos < Array.length st.toks then st.toks.(st.pos) else EOF
let peek2 st = if st.pos + 1 < Array.length st.toks then st.toks.(st.pos + 1) else EOF
let advance st = st.pos <- st.pos + 1

let expect st t = if peek st = t then advance st else raise Parse_error

let term st =
  match peek st with
  | LOWER s -> advance st; Const (Ident s)
  | INT n -> advance st; Const (Int n)
  | UPPER s -> advance st; Var s
  | ANON -> advance st; Anon
  | _ -> raise Parse_error

let atom st =
  match peek st with
  | LOWER p ->
    advance st;
    if peek st = LPAREN then begin
      advance st;
      let first = term st in
      let rec more acc =
        match peek st with
        | COMMA -> advance st; let t = term st in more (t :: acc)
        | RPAREN -> advance st; List.rev acc
        | _ -> raise Parse_error
      in
      { pred = p; args = more [ first ] }
    end
    else { pred = p; args = [] }
  | _ -> raise Parse_error

let comparison st t1 =
  match peek st with
  | EQ -> advance st; Eq (t1, term st)
  | NEQ -> advance st; Neq (t1, term st)
  | _ -> raise Parse_error

let literal st =
  match peek st with
  | NOT -> advance st; Neg (atom st)
  | LOWER _ when peek2 st = EQ || peek2 st = NEQ -> comparison st (term st)
  | LOWER _ -> Pos (atom st)
  | _ -> comparison st (term st)

let clause st =
  match peek st with
  | QUERY ->
    advance st;
    let a = atom st in
    expect st DOT;
    Query a
  | _ ->
    let head = atom st in
    (match peek st with
     | DOT -> advance st; Fact head
     | COLONDASH ->
       advance st;
       let first = literal st in
       let rec body acc =
         match peek st with
         | COMMA -> advance st; let l = literal st in body (l :: acc)
         | DOT -> advance st; List.rev acc
         | _ -> raise Parse_error
       in
       Rule (head, body [ first ])
     | _ -> raise Parse_error)

let parse toks =
  let st = { toks; pos = 0 } in
  let rec loop acc =
    if peek st = EOF then List.rev acc
    else
      let c = clause st in
      loop (c :: acc)
  in
  loop []
