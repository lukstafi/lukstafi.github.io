type token =
  | Lower of string
  | Not
  | Upper of string
  | Anon
  | Int of int
  | Lparen
  | Rparen
  | Comma
  | Dot
  | Colon_dash
  | Query_dash
  | Eq
  | Neq
  | Eof

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_word c = is_lower c || is_upper c || is_digit c || c = '_'

let tokenize s =
  let n = String.length s in
  let toks = ref [] in
  let push t = toks := t :: !toks in
  let scan p i =
    let j = ref i in
    while !j < n && p s.[!j] do
      incr j
    done;
    !j
  in
  let peek_at i = if i < n then Some s.[i] else None in
  let rec go i =
    if i >= n then begin
      push Eof;
      Ok (Array.of_list (List.rev !toks))
    end
    else
      match s.[i] with
      | ' ' | '\t' | '\n' | '\r' -> go (i + 1)
      | '%' -> go (scan (fun c -> c <> '\n') i)
      | '(' -> push Lparen; go (i + 1)
      | ')' -> push Rparen; go (i + 1)
      | ',' -> push Comma; go (i + 1)
      | '.' -> push Dot; go (i + 1)
      | '=' -> push Eq; go (i + 1)
      | ':' ->
        if peek_at (i + 1) = Some '-' then begin
          push Colon_dash;
          go (i + 2)
        end
        else Error "stray ':'"
      | '?' ->
        if peek_at (i + 1) = Some '-' then begin
          push Query_dash;
          go (i + 2)
        end
        else Error "stray '?'"
      | '!' ->
        if peek_at (i + 1) = Some '=' then begin
          push Neq;
          go (i + 2)
        end
        else Error "stray '!'"
      | '_' ->
        if i + 1 < n && is_word s.[i + 1] then Error "identifier may not begin with '_'"
        else begin
          push Anon;
          go (i + 1)
        end
      | c when is_lower c ->
        let j = scan is_word i in
        let w = String.sub s i (j - i) in
        push (if w = "not" then Not else Lower w);
        go j
      | c when is_upper c ->
        let j = scan is_word i in
        push (Upper (String.sub s i (j - i)));
        go j
      | c when is_digit c ->
        let j = scan is_digit i in
        if j - i > 18 then Error "integer longer than 18 digits"
        else begin
          push (Int (int_of_string (String.sub s i (j - i))));
          go j
        end
      | _ -> Error "unexpected byte"
  in
  go 0
