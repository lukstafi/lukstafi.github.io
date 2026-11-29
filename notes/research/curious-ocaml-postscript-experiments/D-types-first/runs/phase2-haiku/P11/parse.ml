open Types

type token =
  | LOWER of string | UPPER of string | ANON | INT of int | STR of string
  | NOT | COUNT
  | LP | RP | COMMA | DOT | IF | QUERY | EQ | NEQ | LT | LE

exception Fail

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_word c = is_lower c || is_upper c || is_digit c || c = '_'

(* Lex a string starting at the opening quote at index i; returns its contents and
   the index after the closing quote. *)
let lex_string (s : string) (i : int) : string * int =
  let n = String.length s in
  let buf = Buffer.create 16 in
  let rec go j =
    if j >= n then raise Fail
    else
      match s.[j] with
      | '"' -> (Buffer.contents buf, j + 1)
      | '\n' -> raise Fail
      | '\\' ->
        if j + 1 < n && (s.[j + 1] = '"' || s.[j + 1] = '\\') then begin
          Buffer.add_char buf s.[j + 1];
          go (j + 2)
        end
        else raise Fail
      | c -> Buffer.add_char buf c; go (j + 1)
  in
  go (i + 1)

let tokenize (s : string) : token list =
  let n = String.length s in
  let rec go i acc =
    if i >= n then List.rev acc
    else
      let c = s.[i] in
      match c with
      | ' ' | '\t' | '\n' | '\r' -> go (i + 1) acc
      | '%' ->
        let j = try String.index_from s i '\n' with Not_found -> n in
        go j acc
      | '"' ->
        let contents, j = lex_string s i in
        go j (STR contents :: acc)
      | '(' -> go (i + 1) (LP :: acc)
      | ')' -> go (i + 1) (RP :: acc)
      | ',' -> go (i + 1) (COMMA :: acc)
      | '.' -> go (i + 1) (DOT :: acc)
      | '=' -> go (i + 1) (EQ :: acc)
      | '<' ->
        if i + 1 < n && s.[i + 1] = '=' then go (i + 2) (LE :: acc) else go (i + 1) (LT :: acc)
      | ':' -> if i + 1 < n && s.[i + 1] = '-' then go (i + 2) (IF :: acc) else raise Fail
      | '?' -> if i + 1 < n && s.[i + 1] = '-' then go (i + 2) (QUERY :: acc) else raise Fail
      | '!' -> if i + 1 < n && s.[i + 1] = '=' then go (i + 2) (NEQ :: acc) else raise Fail
      | '_' ->
        if i + 1 < n && is_word s.[i + 1] then raise Fail else go (i + 1) (ANON :: acc)
      | _ when is_digit c ->
        let j = ref i in
        while !j < n && is_digit s.[!j] do incr j done;
        if !j - i > 18 then raise Fail;
        go !j (INT (int_of_string (String.sub s i (!j - i))) :: acc)
      | _ when is_lower c || is_upper c ->
        let j = ref i in
        while !j < n && is_word s.[!j] do incr j done;
        let w = String.sub s i (!j - i) in
        let t =
          if is_upper c then UPPER w
          else if w = "not" then NOT
          else if w = "count" then COUNT
          else LOWER w
        in
        go !j (t :: acc)
      | _ -> raise Fail
  in
  go 0 []

let parse_term = function
  | LOWER w :: r -> (Const (Sym w), r)
  | INT k :: r -> (Const (Int k), r)
  | STR s :: r -> (Const (Str s), r)
  | UPPER v :: r -> (Var v, r)
  | ANON :: r -> (Anon, r)
  | _ -> raise Fail

let parse_atom = function
  | LOWER p :: LP :: r ->
    let rec terms r acc =
      let t, r = parse_term r in
      match r with
      | COMMA :: r -> terms r (t :: acc)
      | RP :: r -> (List.rev (t :: acc), r)
      | _ -> raise Fail
    in
    let args, r = terms r [] in
    ({ pred = p; args }, r)
  | LOWER p :: r -> ({ pred = p; args = [] }, r)
  | _ -> raise Fail

let parse_literal toks =
  match toks with
  | NOT :: r -> let a, r = parse_atom r in (Neg a, r)
  | LOWER _ :: (EQ | NEQ | LT | LE) :: _
  | (UPPER _ | INT _ | STR _ | ANON) :: _ ->
    let t1, r = parse_term toks in
    (match r with
     | EQ :: r -> let t2, r = parse_term r in (Eq (t1, t2), r)
     | NEQ :: r -> let t2, r = parse_term r in (Neq (t1, t2), r)
     | LT :: r -> let t2, r = parse_term r in (Lt (t1, t2), r)
     | LE :: r -> let t2, r = parse_term r in (Le (t1, t2), r)
     | _ -> raise Fail)
  | _ -> let a, r = parse_atom toks in (Pos a, r)

let rec parse_clauses toks acc =
  match toks with
  | [] -> List.rev acc
  | QUERY :: COUNT :: r ->
    let a, r = parse_atom r in
    (match r with DOT :: r -> parse_clauses r (CountQuery a :: acc) | _ -> raise Fail)
  | QUERY :: r ->
    let a, r = parse_atom r in
    (match r with DOT :: r -> parse_clauses r (Query a :: acc) | _ -> raise Fail)
  | _ ->
    let h, r = parse_atom toks in
    (match r with
     | DOT :: r -> parse_clauses r (Fact h :: acc)
     | IF :: r ->
       let rec body r lits =
         let l, r = parse_literal r in
         match r with
         | COMMA :: r -> body r (l :: lits)
         | DOT :: r -> (List.rev (l :: lits), r)
         | _ -> raise Fail
       in
       let lits, r = body r [] in
       parse_clauses r (Rule (h, lits) :: acc)
     | _ -> raise Fail)

let program s =
  try Ok (parse_clauses (tokenize s) []) with Fail -> Error Parse
