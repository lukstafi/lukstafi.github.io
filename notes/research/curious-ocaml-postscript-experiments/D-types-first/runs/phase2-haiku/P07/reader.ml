open Ast

exception Parse_error

type token =
  | TLower of string | TNot | TCount | TUpper of string | TAnon | TInt of int | TStr of string
  | TLp | TRp | TComma | TDot | TImpl | TQuery | TEq | TNeq | TLt | TLe

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_ident c = is_lower c || is_upper c || is_digit c || c = '_'

let lex (s : string) : token array =
  let n = String.length s in
  let toks = ref [] in
  let i = ref 0 in
  let push t = toks := t :: !toks in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end
    else if is_lower c || is_upper c then begin
      let j = ref !i in
      while !j < n && is_ident s.[!j] do incr j done;
      let w = String.sub s !i (!j - !i) in
      push (if is_upper c then TUpper w
            else if w = "not" then TNot
            else if w = "count" then TCount
            else TLower w);
      i := !j
    end
    else if c = '_' then begin
      if !i + 1 < n && is_ident s.[!i + 1] then raise Parse_error;
      push TAnon; incr i
    end
    else if is_digit c then begin
      let j = ref !i in
      while !j < n && is_digit s.[!j] do incr j done;
      if !j - !i > 18 then raise Parse_error;
      push (TInt (int_of_string (String.sub s !i (!j - !i))));
      i := !j
    end
    else if c = '"' then begin
      let buf = Buffer.create 16 in
      let j = ref (!i + 1) in
      let closed = ref false in
      while not !closed do
        if !j >= n then raise Parse_error;
        let d = s.[!j] in
        if d = '"' then begin closed := true; incr j end
        else if d = '\n' then raise Parse_error
        else if d = '\\' then begin
          if !j + 1 < n && (s.[!j + 1] = '"' || s.[!j + 1] = '\\') then begin
            Buffer.add_char buf s.[!j + 1]; j := !j + 2
          end
          else raise Parse_error
        end
        else begin Buffer.add_char buf d; incr j end
      done;
      push (TStr (Buffer.contents buf));
      i := !j
    end
    else begin
      let next = if !i + 1 < n then s.[!i + 1] else ' ' in
      match c with
      | '(' -> push TLp; incr i
      | ')' -> push TRp; incr i
      | ',' -> push TComma; incr i
      | '.' -> push TDot; incr i
      | '=' -> push TEq; incr i
      | '<' when next = '=' -> push TLe; i := !i + 2
      | '<' -> push TLt; incr i
      | ':' when next = '-' -> push TImpl; i := !i + 2
      | '?' when next = '-' -> push TQuery; i := !i + 2
      | '!' when next = '=' -> push TNeq; i := !i + 2
      | _ -> raise Parse_error
    end
  done;
  Array.of_list (List.rev !toks)

let parse (src : string) : clause list =
  let toks = lex src in
  let n = Array.length toks in
  let pos = ref 0 in
  let peek () = if !pos < n then Some toks.(!pos) else None
  and peek2 () = if !pos + 1 < n then Some toks.(!pos + 1) else None in
  let adv () = incr pos in
  let expect t = if peek () = Some t then adv () else raise Parse_error in
  let term () =
    match peek () with
    | Some (TLower s) -> adv (); Const (Id s)
    | Some (TInt k) -> adv (); Const (Int k)
    | Some (TStr s) -> adv (); Const (Str s)
    | Some (TUpper s) -> adv (); Var s
    | Some TAnon -> adv (); Anon
    | _ -> raise Parse_error
  in
  let atom () =
    match peek () with
    | Some (TLower p) ->
      adv ();
      if peek () = Some TLp then begin
        adv ();
        let first = term () in
        let args = ref [ first ] in
        while peek () = Some TComma do adv (); args := term () :: !args done;
        expect TRp;
        { pred = p; args = List.rev !args }
      end else { pred = p; args = [] }
    | _ -> raise Parse_error
  in
  let literal () =
    match peek () with
    | Some TNot -> adv (); Neg (atom ())
    | Some (TLower _)
      when (match peek2 () with Some (TEq | TNeq | TLt | TLe) -> false | _ -> true) ->
      Pos (atom ())
    | _ ->
      let a = term () in
      (match peek () with
       | Some TEq -> adv (); Eq (a, term ())
       | Some TNeq -> adv (); Neq (a, term ())
       | Some TLt -> adv (); Lt (a, term ())
       | Some TLe -> adv (); Le (a, term ())
       | _ -> raise Parse_error)
  in
  let clauses = ref [] in
  while !pos < n do
    match peek () with
    | Some TQuery ->
      adv ();
      if peek () = Some TCount then begin
        adv ();
        let a = atom () in
        expect TDot;
        clauses := CountQuery a :: !clauses
      end else begin
        let a = atom () in
        expect TDot;
        clauses := Query a :: !clauses
      end
    | _ ->
      let h = atom () in
      (match peek () with
       | Some TDot -> adv (); clauses := Fact h :: !clauses
       | Some TImpl ->
         adv ();
         let first = literal () in
         let body = ref [ first ] in
         while peek () = Some TComma do adv (); body := literal () :: !body done;
         expect TDot;
         clauses := Rule (h, List.rev !body) :: !clauses
       | _ -> raise Parse_error)
  done;
  List.rev !clauses
