open Ast
exception Parse_error

type tok = LOWER of string | NOT | COUNT | UPPER of string | ANON | INT of int | STRING of string
         | LP | RP | COMMA | DOT | IMPL | QUERY | EQ | NEQ | LT | LE

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_alnum c = is_lower c || is_upper c || is_digit c || c = '_'

let lex (s : string) : tok list =
  let n = String.length s in
  let toks = ref [] in
  let push t = toks := t :: !toks in
  let i = ref 0 in
  let span p =
    let j = ref !i in
    while !j < n && p s.[!j] do incr j done;
    let r = String.sub s !i (!j - !i) in
    i := !j; r in
  (* A string starts at the opening quote at !i; returns its contents. *)
  let string_token () =
    let b = Buffer.create 16 in
    incr i;
    let closed = ref false in
    while not !closed do
      if !i >= n then raise Parse_error;
      let d = s.[!i] in
      if d = '"' then (closed := true; incr i)
      else if d = '\n' then raise Parse_error
      else if d = '\\' then begin
        if !i + 1 >= n then raise Parse_error;
        let e = s.[!i + 1] in
        if e = '"' || e = '\\' then (Buffer.add_char b e; i := !i + 2)
        else raise Parse_error
      end else (Buffer.add_char b d; incr i)
    done;
    Buffer.contents b in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then (while !i < n && s.[!i] <> '\n' do incr i done)
    else if is_lower c then begin
      let w = span is_alnum in
      push (match w with "not" -> NOT | "count" -> COUNT | _ -> LOWER w)
    end else if is_upper c then push (UPPER (span is_alnum))
    else if c = '_' then begin
      if !i + 1 < n && is_alnum s.[!i + 1] then raise Parse_error;
      incr i; push ANON
    end else if is_digit c then begin
      let d = span is_digit in
      if String.length d > 18 then raise Parse_error;
      push (INT (int_of_string d))
    end else if c = '"' then push (STRING (string_token ()))
    else begin
      let nxt = if !i + 1 < n then s.[!i + 1] else ' ' in
      (match c with
       | '(' -> push LP; incr i
       | ')' -> push RP; incr i
       | ',' -> push COMMA; incr i
       | '.' -> push DOT; incr i
       | '=' -> push EQ; incr i
       | '<' when nxt = '=' -> push LE; i := !i + 2
       | '<' -> push LT; incr i
       | ':' when nxt = '-' -> push IMPL; i := !i + 2
       | '?' when nxt = '-' -> push QUERY; i := !i + 2
       | '!' when nxt = '=' -> push NEQ; i := !i + 2
       | _ -> raise Parse_error)
    end
  done;
  List.rev !toks

let program (s : string) : clause list =
  let toks = ref (lex s) in
  let peek () = match !toks with t :: _ -> Some t | [] -> None in
  let next () = match !toks with t :: r -> toks := r; t | [] -> raise Parse_error in
  let expect t = if next () <> t then raise Parse_error in
  let term () = match next () with
    | LOWER w -> Const (Id w)
    | INT k -> Const (Int k)
    | STRING x -> Const (Str x)
    | UPPER v -> Var v
    | ANON -> Anon
    | _ -> raise Parse_error in
  let atom () =
    match next () with
    | LOWER p ->
      if peek () = Some LP then begin
        ignore (next ());
        let first = term () in
        let rec more acc =
          match next () with
          | COMMA -> more (term () :: acc)
          | RP -> List.rev acc
          | _ -> raise Parse_error in
        { pred = p; args = more [first] }
      end else { pred = p; args = [] }
    | _ -> raise Parse_error in
  let literal () =
    let cmp t1 =
      match next () with
      | EQ -> Eq (t1, term ())
      | NEQ -> Neq (t1, term ())
      | LT -> Lt (t1, term ())
      | LE -> Le (t1, term ())
      | _ -> raise Parse_error in
    match !toks with
    | NOT :: _ -> ignore (next ()); Neg (atom ())
    | LOWER w :: (EQ | NEQ | LT | LE) :: _ -> ignore (next ()); cmp (Const (Id w))
    | LOWER _ :: _ -> Pos (atom ())
    | _ -> let t1 = term () in cmp t1 in
  let clause () =
    match peek () with
    | Some QUERY ->
      ignore (next ());
      if peek () = Some COUNT then begin
        ignore (next ());
        let a = atom () in expect DOT; CountQuery a
      end else begin
        let a = atom () in expect DOT; Query a
      end
    | _ ->
      let h = atom () in
      (match next () with
       | DOT -> Fact h
       | IMPL ->
         let first = literal () in
         let rec more acc =
           match next () with
           | COMMA -> more (literal () :: acc)
           | DOT -> List.rev acc
           | _ -> raise Parse_error in
         Rule (h, more [first])
       | _ -> raise Parse_error) in
  let rec loop acc =
    if !toks = [] then List.rev acc else loop (clause () :: acc) in
  loop []
