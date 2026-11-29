(* Lexical analysis: see dl_lexer.mli. *)

open Types

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_word c = is_lower c || is_upper c || is_digit c || c = '_'

let max_digits = 18

let tokenize (s : string) : token array =
  let n = String.length s in
  let toks = ref [] in
  let push t = toks := t :: !toks in
  (* index of the first byte at or after i that is not whitespace or inside a comment *)
  let rec skip i =
    if i >= n then i
    else
      match s.[i] with
      | ' ' | '\t' | '\n' | '\r' -> skip (i + 1)
      | '%' ->
        let j = ref i in
        while !j < n && s.[!j] <> '\n' do incr j done;
        skip !j
      | _ -> i
  in
  (* index of the first byte at or after i that does not satisfy p *)
  let run_end p i =
    let j = ref i in
    while !j < n && p s.[!j] do incr j done;
    !j
  in
  let rec scan i =
    let i = skip i in
    if i >= n then push EOF
    else
      let c = s.[i] in
      if is_lower c then begin
        let j = run_end is_word i in
        let w = String.sub s i (j - i) in
        push (if w = "not" then NOT else LOWER w);
        scan j
      end
      else if is_upper c then begin
        let j = run_end is_word i in
        push (UPPER (String.sub s i (j - i)));
        scan j
      end
      else if c = '_' then begin
        if i + 1 < n && is_word s.[i + 1] then raise Parse_error;
        push ANON;
        scan (i + 1)
      end
      else if is_digit c then begin
        let j = run_end is_digit i in
        if j - i > max_digits then raise Parse_error;
        let v = ref 0 in
        for k = i to j - 1 do
          v := (!v * 10) + (Char.code s.[k] - Char.code '0')
        done;
        push (INT !v);
        scan j
      end
      else begin
        let next = if i + 1 < n then Some s.[i + 1] else None in
        match c with
        | '(' -> push LPAREN; scan (i + 1)
        | ')' -> push RPAREN; scan (i + 1)
        | ',' -> push COMMA; scan (i + 1)
        | '.' -> push DOT; scan (i + 1)
        | '=' -> push EQ; scan (i + 1)
        | ':' when next = Some '-' -> push COLONDASH; scan (i + 2)
        | '?' when next = Some '-' -> push QUERY; scan (i + 2)
        | '!' when next = Some '=' -> push NEQ; scan (i + 2)
        | _ -> raise Parse_error
      end
  in
  scan 0;
  Array.of_list (List.rev !toks)
