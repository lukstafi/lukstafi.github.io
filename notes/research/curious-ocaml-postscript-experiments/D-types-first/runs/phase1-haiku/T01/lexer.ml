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
  | NECK
  | QUERY
  | EQ
  | NEQ
  | EOF

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_word c = is_lower c || is_upper c || is_digit c || c = '_'

let tokenize s =
  let n = String.length s in
  let rec skip i =
    if i >= n then i
    else
      match s.[i] with
      | ' ' | '\t' | '\n' | '\r' -> skip (i + 1)
      | '%' -> skip (skip_comment (i + 1))
      | _ -> i
  and skip_comment i =
    if i >= n || s.[i] = '\n' then i else skip_comment (i + 1)
  in
  let rec scan p i = if i < n && p s.[i] then scan p (i + 1) else i in
  let rec go i acc =
    let i = skip i in
    if i >= n then Ok (List.rev (EOF :: acc))
    else
      let c = s.[i] in
      let next tok = go (i + 1) (tok :: acc) in
      let two tok = go (i + 2) (tok :: acc) in
      let peek_at k = if i + k < n then s.[i + k] else '\000' in
      match c with
      | '(' -> next LPAREN
      | ')' -> next RPAREN
      | ',' -> next COMMA
      | '.' -> next DOT
      | ':' when peek_at 1 = '-' -> two NECK
      | '?' when peek_at 1 = '-' -> two QUERY
      | '!' when peek_at 1 = '=' -> two NEQ
      | '=' -> next EQ
      | '_' ->
          if is_word (peek_at 1) && peek_at 1 <> '\000' then
            Error (Printf.sprintf "bad use of _ at byte %d" i)
          else next ANON
      | '0' .. '9' ->
          let j = scan is_digit i in
          if j - i > 18 then Error (Printf.sprintf "integer too long at byte %d" i)
          else
            let v = ref 0 in
            for k = i to j - 1 do
              v := (!v * 10) + (Char.code s.[k] - Char.code '0')
            done;
            go j (INT !v :: acc)
      | 'a' .. 'z' ->
          let j = scan is_word i in
          let w = String.sub s i (j - i) in
          go j ((if w = "not" then NOT else LOWER w) :: acc)
      | 'A' .. 'Z' ->
          let j = scan is_word i in
          go j (UPPER (String.sub s i (j - i)) :: acc)
      | _ -> Error (Printf.sprintf "unexpected byte %d at %d" (Char.code c) i)
  in
  go 0 []
