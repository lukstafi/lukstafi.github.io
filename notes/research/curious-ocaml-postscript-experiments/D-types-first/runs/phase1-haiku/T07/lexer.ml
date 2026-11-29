open Types

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_word c = is_lower c || is_upper c || is_digit c || c = '_'

let tokenize (s : string) : token list =
  let n = String.length s in
  let toks = ref [] in
  let push t = toks := t :: !toks in
  (* the end index of the run of word bytes starting at i *)
  let rec scan_word j = if j < n && is_word s.[j] then scan_word (j + 1) else j in
  let rec scan_digits j = if j < n && is_digit s.[j] then scan_digits (j + 1) else j in
  let rec go i =
    if i >= n then ()
    else
      let c = s.[i] in
      if c = ' ' || c = '\t' || c = '\n' || c = '\r' then go (i + 1)
      else if c = '%' then begin
        let j = ref i in
        while !j < n && s.[!j] <> '\n' do incr j done;
        go !j
      end
      else if is_lower c then begin
        let j = scan_word i in
        let w = String.sub s i (j - i) in
        push (if w = "not" then KW_NOT else LOWER w);
        go j
      end
      else if is_upper c then begin
        let j = scan_word i in
        push (UPPER (String.sub s i (j - i)));
        go j
      end
      else if c = '_' then begin
        if i + 1 < n && is_word s.[i + 1] then raise Parse_error;
        push ANON;
        go (i + 1)
      end
      else if is_digit c then begin
        let j = scan_digits i in
        if j - i > 18 then raise Parse_error;
        let v = ref 0 in
        for k = i to j - 1 do
          v := (!v * 10) + (Char.code s.[k] - 48)
        done;
        push (INT !v);
        go j
      end
      else
        match c with
        | '(' -> push LPAREN; go (i + 1)
        | ')' -> push RPAREN; go (i + 1)
        | ',' -> push COMMA; go (i + 1)
        | '.' -> push DOT; go (i + 1)
        | '=' -> push EQ; go (i + 1)
        | ':' ->
          if i + 1 < n && s.[i + 1] = '-' then begin push COLON_DASH; go (i + 2) end
          else raise Parse_error
        | '?' ->
          if i + 1 < n && s.[i + 1] = '-' then begin push QUERY_DASH; go (i + 2) end
          else raise Parse_error
        | '!' ->
          if i + 1 < n && s.[i + 1] = '=' then begin push NEQ; go (i + 2) end
          else raise Parse_error
        | _ -> raise Parse_error
  in
  go 0;
  push EOF;
  List.rev !toks
