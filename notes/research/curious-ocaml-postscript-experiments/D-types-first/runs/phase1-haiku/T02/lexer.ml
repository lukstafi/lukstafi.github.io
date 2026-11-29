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
  | TURNSTILE
  | QUERY_OPEN
  | EQ
  | NEQ
  | EOF

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_word c = is_lower c || is_upper c || is_digit c || c = '_'
let is_space c = c = ' ' || c = '\t' || c = '\n' || c = '\r'

let tokenize s =
  let n = String.length s in
  let toks = ref [] in
  let add t = toks := t :: !toks in
  let scan_while p i =
    let j = ref i in
    while !j < n && p s.[!j] do incr j done;
    !j
  in
  let rec go i =
    if i >= n then add EOF
    else
      let c = s.[i] in
      if is_space c then go (i + 1)
      else if c = '%' then go (scan_while (fun c -> c <> '\n') i)
      else if is_lower c then begin
        let j = scan_while is_word i in
        let w = String.sub s i (j - i) in
        add (if w = "not" then NOT else LOWER w);
        go j
      end
      else if is_upper c then begin
        let j = scan_while is_word i in
        add (UPPER (String.sub s i (j - i)));
        go j
      end
      else if c = '_' then begin
        if i + 1 < n && is_word s.[i + 1] then raise Ast.Parse_error;
        add ANON;
        go (i + 1)
      end
      else if is_digit c then begin
        let j = scan_while is_digit i in
        if j - i > 18 then raise Ast.Parse_error;
        let v = ref 0 in
        for k = i to j - 1 do
          v := (!v * 10) + (Char.code s.[k] - Char.code '0')
        done;
        add (INT !v);
        go j
      end
      else
        let next = if i + 1 < n then s.[i + 1] else '\000' in
        match c with
        | '(' -> add LPAREN; go (i + 1)
        | ')' -> add RPAREN; go (i + 1)
        | ',' -> add COMMA; go (i + 1)
        | '.' -> add DOT; go (i + 1)
        | ':' when next = '-' -> add TURNSTILE; go (i + 2)
        | '?' when next = '-' -> add QUERY_OPEN; go (i + 2)
        | '=' -> add EQ; go (i + 1)
        | '!' when next = '=' -> add NEQ; go (i + 2)
        | _ -> raise Ast.Parse_error
  in
  go 0;
  List.rev !toks
