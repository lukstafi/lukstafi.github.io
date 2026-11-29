open Types
exception Parse_error

type token = LOWER of string | NOT | COUNT | UPPER of string | ANON | INT of int
  | STRING of string
  | LP | RP | COMMA | DOT | IF | QUERY | EQ | NEQ | LT | LE

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_alnum c = is_lower c || is_upper c || is_digit c || c = '_'

let tokenize s =
  let n = String.length s in
  let toks = ref [] in
  let i = ref 0 in
  let push t = toks := t :: !toks in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end else if c = '"' then begin
      (* a string literal: two escapes, backslash-quote and backslash-backslash *)
      let buf = Buffer.create 16 in
      let j = ref (!i + 1) in
      let closed = ref false in
      while not !closed do
        if !j >= n then raise Parse_error;
        let d = s.[!j] in
        if d = '\n' then raise Parse_error
        else if d = '"' then begin closed := true; incr j end
        else if d = '\\' then begin
          if !j + 1 >= n then raise Parse_error;
          let e = s.[!j + 1] in
          if e = '"' || e = '\\' then begin Buffer.add_char buf e; j := !j + 2 end
          else raise Parse_error
        end else begin Buffer.add_char buf d; incr j end
      done;
      push (STRING (Buffer.contents buf));
      i := !j
    end else if is_lower c || is_upper c || is_digit c || c = '_' then begin
      let j = ref (!i + 1) in
      if c = '_' then begin
        if !j < n && is_alnum s.[!j] then raise Parse_error;
        push ANON
      end else if is_digit c then begin
        while !j < n && is_digit s.[!j] do incr j done;
        if !j - !i > 18 then raise Parse_error;
        push (INT (int_of_string (String.sub s !i (!j - !i))))
      end else begin
        while !j < n && is_alnum s.[!j] do incr j done;
        let w = String.sub s !i (!j - !i) in
        push (if is_upper c then UPPER w
              else if w = "not" then NOT
              else if w = "count" then COUNT
              else LOWER w)
      end;
      i := !j
    end else begin
      let nx = if !i + 1 < n then s.[!i + 1] else ' ' in
      (match c with
       | '(' -> push LP; incr i
       | ')' -> push RP; incr i
       | ',' -> push COMMA; incr i
       | '.' -> push DOT; incr i
       | '=' -> push EQ; incr i
       | '<' when nx = '=' -> push LE; i := !i + 2
       | '<' -> push LT; incr i
       | ':' when nx = '-' -> push IF; i := !i + 2
       | '?' when nx = '-' -> push QUERY; i := !i + 2
       | '!' when nx = '=' -> push NEQ; i := !i + 2
       | _ -> raise Parse_error)
    end
  done;
  List.rev !toks

let program s =
  let toks = ref (tokenize s) in
  let peek () = match !toks with t :: _ -> Some t | [] -> None in
  let peek2 () = match !toks with _ :: t :: _ -> Some t | _ -> None in
  let adv () = match !toks with _ :: r -> toks := r | [] -> raise Parse_error in
  let expect t = if peek () = Some t then adv () else raise Parse_error in
  let term () =
    match peek () with
    | Some (LOWER w) -> adv (); Const (Id w)
    | Some (INT k) -> adv (); Const (Int k)
    | Some (STRING w) -> adv (); Const (Str w)
    | Some (UPPER v) -> adv (); Var v
    | Some ANON -> adv (); Anon
    | _ -> raise Parse_error in
  let atom () =
    match peek () with
    | Some (LOWER p) ->
      adv ();
      if peek () = Some LP then begin
        adv ();
        let first = term () in
        let args = ref [first] in
        while peek () = Some COMMA do adv (); args := term () :: !args done;
        expect RP;
        { pred = p; args = List.rev !args }
      end else { pred = p; args = [] }
    | _ -> raise Parse_error in
  let comparison () =
    let a = term () in
    match peek () with
    | Some EQ -> adv (); let b = term () in Eq (a, b)
    | Some NEQ -> adv (); let b = term () in Neq (a, b)
    | Some LT -> adv (); let b = term () in Lt (a, b)
    | Some LE -> adv (); let b = term () in Le (a, b)
    | _ -> raise Parse_error in
  let literal () =
    match peek () with
    | Some NOT -> adv (); Neg (atom ())
    | Some (LOWER _)
      when (match peek2 () with Some (EQ | NEQ | LT | LE) -> true | _ -> false) ->
      comparison ()
    | Some (LOWER _) -> Pos (atom ())
    | _ -> comparison () in
  let clause () =
    match peek () with
    | Some QUERY ->
      adv ();
      if peek () = Some COUNT then begin
        adv ();
        let a = atom () in
        expect DOT;
        CountQuery a
      end else begin
        let a = atom () in
        expect DOT;
        Query a
      end
    | _ ->
      let h = atom () in
      (match peek () with
       | Some DOT -> adv (); Fact h
       | Some IF ->
         adv ();
         let first = literal () in
         let body = ref [first] in
         while peek () = Some COMMA do adv (); body := literal () :: !body done;
         expect DOT;
         Rule (h, List.rev !body)
       | _ -> raise Parse_error) in
  let out = ref [] in
  while peek () <> None do out := clause () :: !out done;
  List.rev !out
