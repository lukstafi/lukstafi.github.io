type token =
  | LOWER of string
  | NOT
  | UPPER of string
  | ANON
  | INT of int
  | LPAREN
  | RPAREN
  | COMMA
  | DOT
  | COLON_DASH
  | QUERY_DASH
  | EQ
  | NEQ

exception Lex_error of string

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_word c = is_lower c || is_upper c || is_digit c || c = '_'

let tokenize src =
  let n = String.length src in
  let rec skip i =
    if i >= n then i
    else
      match src.[i] with
      | ' ' | '\t' | '\n' | '\r' -> skip (i + 1)
      | '%' ->
        let rec eol j = if j >= n || src.[j] = '\n' then j else eol (j + 1) in
        skip (eol i)
      | _ -> i
  in
  let rec scan j pred = if j < n && pred src.[j] then scan (j + 1) pred else j in
  let next_is i c = i + 1 < n && src.[i + 1] = c in
  let rec go i acc =
    let i = skip i in
    if i >= n then List.rev acc
    else
      let c = src.[i] in
      if is_lower c then begin
        let j = scan i is_word in
        let w = String.sub src i (j - i) in
        go j ((if w = "not" then NOT else LOWER w) :: acc)
      end
      else if is_upper c then begin
        let j = scan i is_word in
        go j (UPPER (String.sub src i (j - i)) :: acc)
      end
      else if c = '_' then begin
        if i + 1 < n && is_word src.[i + 1] then raise (Lex_error "underscore")
        else go (i + 1) (ANON :: acc)
      end
      else if is_digit c then begin
        let j = scan i is_digit in
        if j - i > 18 then raise (Lex_error "integer too long");
        let v = ref 0 in
        for k = i to j - 1 do
          v := (!v * 10) + (Char.code src.[k] - Char.code '0')
        done;
        go j (INT !v :: acc)
      end
      else
        match c with
        | '(' -> go (i + 1) (LPAREN :: acc)
        | ')' -> go (i + 1) (RPAREN :: acc)
        | ',' -> go (i + 1) (COMMA :: acc)
        | '.' -> go (i + 1) (DOT :: acc)
        | '=' -> go (i + 1) (EQ :: acc)
        | ':' when next_is i '-' -> go (i + 2) (COLON_DASH :: acc)
        | '?' when next_is i '-' -> go (i + 2) (QUERY_DASH :: acc)
        | '!' when next_is i '=' -> go (i + 2) (NEQ :: acc)
        | _ -> raise (Lex_error "illegal byte")
  in
  try Ok (go 0 []) with Lex_error m -> Error m
