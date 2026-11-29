open Types
exception Parse_error

type token =
  | LOWER of string | NOT | UPPER of string | ANON | INT of int
  | LP | RP | COMMA | DOT | IMPL | QRY | EQ | NEQ | LT | LE | STRING of string | COUNT

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_alnum c = is_lower c || is_upper c || is_digit c || c = '_'

let tokenize s =
  let n = String.length s in
  let toks = ref [] in
  let add t = toks := t :: !toks in
  let i = ref 0 in
  let span p =
    let j = ref !i in
    while !j < n && p s.[!j] do incr j done;
    let r = String.sub s !i (!j - !i) in
    i := !j; r in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then
      (while !i < n && s.[!i] <> '\n' do incr i done)
    else if is_lower c then begin
      let w = span is_alnum in
      add (if w = "not" then NOT else if w = "count" then COUNT else LOWER w)
    end
    else if is_upper c then add (UPPER (span is_alnum))
    else if is_digit c then begin
      let w = span is_digit in
      if String.length w > 18 then raise Parse_error;
      add (INT (int_of_string w))
    end
    else if c = '_' then begin
      if !i + 1 < n && is_alnum s.[!i + 1] then raise Parse_error;
      incr i; add ANON
    end
    else if c = '(' then (incr i; add LP)
    else if c = ')' then (incr i; add RP)
    else if c = ',' then (incr i; add COMMA)
    else if c = '.' then (incr i; add DOT)
    else if c = '"' then begin
      let b = Buffer.create 16 in
      incr i;
      let fin = ref false in
      while not !fin do
        if !i >= n then raise Parse_error;
        let d = s.[!i] in
        if d = '"' then (incr i; fin := true)
        else if d = '\n' then raise Parse_error
        else if d = '\\' then begin
          if !i + 1 >= n then raise Parse_error;
          let e = s.[!i + 1] in
          if e = '"' || e = '\\' then (Buffer.add_char b e; i := !i + 2)
          else raise Parse_error
        end else (Buffer.add_char b d; incr i)
      done;
      add (STRING (Buffer.contents b))
    end
    else if c = '<' then begin
      if !i + 1 < n && s.[!i + 1] = '=' then (i := !i + 2; add LE) else (incr i; add LT)
    end
    else if c = '=' then (incr i; add EQ)
    else if c = ':' && !i + 1 < n && s.[!i + 1] = '-' then (i := !i + 2; add IMPL)
    else if c = '?' && !i + 1 < n && s.[!i + 1] = '-' then (i := !i + 2; add QRY)
    else if c = '!' && !i + 1 < n && s.[!i + 1] = '=' then (i := !i + 2; add NEQ)
    else raise Parse_error
  done;
  Array.of_list (List.rev !toks)

let program s =
  let toks = tokenize s in
  let n = Array.length toks in
  let pos = ref 0 in
  let peek () = if !pos < n then Some toks.(!pos) else None in
  let peek2 () = if !pos + 1 < n then Some toks.(!pos + 1) else None in
  let next () =
    match peek () with Some t -> incr pos; t | None -> raise Parse_error in
  let expect t = if next () <> t then raise Parse_error in
  let term () =
    match next () with
    | LOWER w -> Const (Sym w)
    | INT k -> Const (Int k)
    | UPPER v -> Var v
    | STRING s -> Const (Str s)
    | ANON -> Anon
    | _ -> raise Parse_error in
  let atom () =
    match next () with
    | LOWER p ->
      if peek () = Some LP then begin
        incr pos;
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
    match peek (), peek2 () with
    | Some NOT, _ -> incr pos; Neg (atom ())
    | Some (LOWER _), Some (EQ | NEQ | LT | LE) | Some (INT _ | UPPER _ | ANON | STRING _), _ ->
      let a = term () in
      (match next () with
       | EQ -> Eq (a, term ())
       | NEQ -> Neq (a, term ())
       | LT -> Lt (a, term ())
       | LE -> Le (a, term ())
       | _ -> raise Parse_error)
    | _ -> Pos (atom ()) in
  let clause () =
    if peek () = Some QRY then begin
      incr pos;
      if peek () = Some COUNT then begin
        incr pos;
        let a = atom () in expect DOT; CountQuery a
      end else
      let a = atom () in expect DOT; Query a
    end else begin
      let h = atom () in
      match next () with
      | DOT -> Fact h
      | IMPL ->
        let rec body acc =
          let l = literal () in
          match next () with
          | COMMA -> body (l :: acc)
          | DOT -> List.rev (l :: acc)
          | _ -> raise Parse_error in
        Rule (h, body [])
      | _ -> raise Parse_error
    end in
  let rec loop acc =
    if !pos >= n then List.rev acc else loop (clause () :: acc) in
  loop []
