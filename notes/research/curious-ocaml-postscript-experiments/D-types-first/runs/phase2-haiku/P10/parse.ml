open Types

exception Fail

type token =
  | LOWER of string | NOT | COUNT | UPPER of string | ANON | INT of int | STRING of string
  | LP | RP | COMMA | DOT | IF | QUERY | EQ | NEQ | LT | LE

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_alnum c = is_lower c || is_upper c || is_digit c || c = '_'

let lex (s : string) : token list =
  let n = String.length s in
  let toks = ref [] in
  let add t = toks := t :: !toks in
  let i = ref 0 in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end else if is_lower c || is_upper c then begin
      let j = ref !i in
      while !j < n && is_alnum s.[!j] do incr j done;
      let w = String.sub s !i (!j - !i) in
      i := !j;
      if is_upper c then add (UPPER w)
      else if w = "not" then add NOT
      else if w = "count" then add COUNT
      else add (LOWER w)
    end else if c = '"' then begin
      let b = Buffer.create 16 in
      incr i;
      let closed = ref false in
      while not !closed do
        if !i >= n then raise Fail;
        let d = s.[!i] in
        if d = '"' then begin closed := true; incr i end
        else if d = '\n' then raise Fail
        else if d = '\\' then begin
          if !i + 1 >= n then raise Fail;
          (match s.[!i + 1] with
           | '"' -> Buffer.add_char b '"'
           | '\\' -> Buffer.add_char b '\\'
           | _ -> raise Fail);
          i := !i + 2
        end else begin
          Buffer.add_char b d; incr i
        end
      done;
      add (STRING (Buffer.contents b))
    end else if is_digit c then begin
      let j = ref !i in
      while !j < n && is_digit s.[!j] do incr j done;
      if !j - !i > 18 then raise Fail;
      add (INT (int_of_string (String.sub s !i (!j - !i))));
      i := !j
    end else if c = '_' then begin
      if !i + 1 < n && is_alnum s.[!i + 1] then raise Fail;
      add ANON; incr i
    end else begin
      let nxt = if !i + 1 < n then s.[!i + 1] else ' ' in
      match c with
      | '(' -> add LP; incr i
      | ')' -> add RP; incr i
      | ',' -> add COMMA; incr i
      | '.' -> add DOT; incr i
      | '=' -> add EQ; incr i
      | ':' when nxt = '-' -> add IF; i := !i + 2
      | '?' when nxt = '-' -> add QUERY; i := !i + 2
      | '!' when nxt = '=' -> add NEQ; i := !i + 2
      | '<' when nxt = '=' -> add LE; i := !i + 2
      | '<' -> add LT; incr i
      | _ -> raise Fail
    end
  done;
  List.rev !toks

let term = function
  | LOWER w :: r -> Const (Id w), r
  | INT k :: r -> Const (Int k), r
  | STRING s :: r -> Const (Str s), r
  | UPPER v :: r -> Var v, r
  | ANON :: r -> Anon, r
  | _ -> raise Fail

let atom = function
  | LOWER p :: LP :: r ->
    let rec args acc r =
      let t, r = term r in
      match r with
      | COMMA :: r -> args (t :: acc) r
      | RP :: r -> List.rev (t :: acc), r
      | _ -> raise Fail
    in
    let a, r = args [] r in
    { pred = p; args = a }, r
  | LOWER p :: r -> { pred = p; args = [] }, r
  | _ -> raise Fail

let literal toks =
  match toks with
  | NOT :: r -> let a, r = atom r in Neg a, r
  | LOWER _ :: (EQ | NEQ | LT | LE) :: _ | (INT _ | STRING _ | UPPER _ | ANON) :: _ ->
    let t1, r = term toks in
    (match r with
     | EQ :: r -> let t2, r = term r in Eq (t1, t2), r
     | NEQ :: r -> let t2, r = term r in Neq (t1, t2), r
     | LT :: r -> let t2, r = term r in Lt (t1, t2), r
     | LE :: r -> let t2, r = term r in Le (t1, t2), r
     | _ -> raise Fail)
  | _ -> let a, r = atom toks in Pos a, r

let clause = function
  | QUERY :: COUNT :: r ->
    let a, r = atom r in
    (match r with DOT :: r -> CountQuery a, r | _ -> raise Fail)
  | QUERY :: r ->
    let a, r = atom r in
    (match r with DOT :: r -> Query a, r | _ -> raise Fail)
  | toks ->
    let h, r = atom toks in
    (match r with
     | DOT :: r -> Fact h, r
     | IF :: r ->
       let rec body acc r =
         let l, r = literal r in
         match r with
         | COMMA :: r -> body (l :: acc) r
         | DOT :: r -> List.rev (l :: acc), r
         | _ -> raise Fail
       in
       let b, r = body [] r in
       Rule (h, b), r
     | _ -> raise Fail)

let program s =
  try
    let rec go acc = function
      | [] -> List.rev acc
      | toks -> let c, r = clause toks in go (c :: acc) r
    in
    Some (go [] (lex s))
  with Fail -> None
