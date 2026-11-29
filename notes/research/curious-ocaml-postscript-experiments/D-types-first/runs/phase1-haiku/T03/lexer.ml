open Types

exception Lex_error

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_word c = is_lower c || is_upper c || is_digit c || c = '_'

let tokenize (src : string) : token list =
  let n = String.length src in
  let toks = ref [] in
  let push t = toks := t :: !toks in
  let peek i = if i < n then Some src.[i] else None in
  let rec word_end i = if i < n && is_word src.[i] then word_end (i + 1) else i in
  let rec comment_end i =
    if i >= n then n else if src.[i] = '\n' then i else comment_end (i + 1)
  in
  let rec go i =
    if i >= n then ()
    else begin
      let c = src.[i] in
      if c = ' ' || c = '\t' || c = '\n' || c = '\r' then go (i + 1)
      else if c = '%' then go (comment_end i)
      else if is_lower c then begin
        let j = word_end i in
        let w = String.sub src i (j - i) in
        push (if w = "not" then NOT else LOWER w);
        go j
      end
      else if is_upper c then begin
        let j = word_end i in
        push (UPPER (String.sub src i (j - i)));
        go j
      end
      else if c = '_' then begin
        match peek (i + 1) with
        | Some d when is_word d -> raise Lex_error
        | _ -> push ANON; go (i + 1)
      end
      else if is_digit c then begin
        let j = ref i in
        while !j < n && is_digit src.[!j] do incr j done;
        if !j - i > 18 then raise Lex_error;
        let v = ref 0 in
        for k = i to !j - 1 do
          v := (!v * 10) + (Char.code src.[k] - Char.code '0')
        done;
        push (INT !v);
        go !j
      end
      else begin
        match c with
        | '(' -> push LPAREN; go (i + 1)
        | ')' -> push RPAREN; go (i + 1)
        | ',' -> push COMMA; go (i + 1)
        | '.' -> push DOT; go (i + 1)
        | '=' -> push EQ; go (i + 1)
        | ':' when peek (i + 1) = Some '-' -> push IMPLIES; go (i + 2)
        | '?' when peek (i + 1) = Some '-' -> push QUERY; go (i + 2)
        | '!' when peek (i + 1) = Some '=' -> push NEQ; go (i + 2)
        | _ -> raise Lex_error
      end
    end
  in
  go 0;
  List.rev !toks
