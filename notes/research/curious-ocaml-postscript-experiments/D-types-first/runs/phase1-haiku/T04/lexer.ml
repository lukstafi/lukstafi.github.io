exception Lex_error

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_word c = is_lower c || is_upper c || is_digit c || c = '_'
let is_space c = c = ' ' || c = '\t' || c = '\n' || c = '\r'

let tokenize s =
  let n = String.length s in
  (* [span i p] is the end of the maximal run of bytes from [i] that satisfy [p]. *)
  let rec span i p = if i < n && p s.[i] then span (i + 1) p else i in
  let rec go i acc =
    if i >= n then List.rev acc
    else
      let c = s.[i] in
      let next c' = i + 1 < n && s.[i + 1] = c' in
      if is_space c then go (i + 1) acc
      else if c = '%' then go (span i (fun ch -> ch <> '\n')) acc
      else if is_lower c then begin
        let j = span i is_word in
        let w = String.sub s i (j - i) in
        go j ((if w = "not" then Ast.Not else Ast.Lower w) :: acc)
      end
      else if is_upper c then begin
        let j = span i is_word in
        go j (Ast.Upper (String.sub s i (j - i)) :: acc)
      end
      else if c = '_' then begin
        if i + 1 < n && is_word s.[i + 1] then raise Lex_error;
        go (i + 1) (Ast.Anon :: acc)
      end
      else if is_digit c then begin
        let j = span i is_digit in
        if j - i > 18 then raise Lex_error;
        go j (Ast.Integer (int_of_string (String.sub s i (j - i))) :: acc)
      end
      else if c = '(' then go (i + 1) (Ast.Lparen :: acc)
      else if c = ')' then go (i + 1) (Ast.Rparen :: acc)
      else if c = ',' then go (i + 1) (Ast.Comma :: acc)
      else if c = '.' then go (i + 1) (Ast.Dot :: acc)
      else if c = '=' then go (i + 1) (Ast.Equal :: acc)
      else if c = ':' then begin
        if next '-' then go (i + 2) (Ast.Neck :: acc) else raise Lex_error
      end
      else if c = '?' then begin
        if next '-' then go (i + 2) (Ast.Ask :: acc) else raise Lex_error
      end
      else if c = '!' then begin
        if next '=' then go (i + 2) (Ast.Unequal :: acc) else raise Lex_error
      end
      else raise Lex_error
  in
  try Ok (go 0 []) with Lex_error -> Error ()
