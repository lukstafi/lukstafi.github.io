open Types
exception Parse_error

type tok = TLower of string | TNot | TUpper of string | TAnon | TInt of int
         | LP | RP | Comma | Dot | Neck | QMark | EqT | NeqT

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_alnum c = is_lower c || is_upper c || is_digit c || c = '_'

let tokenize s =
  let n = String.length s in
  let toks = ref [] in
  let add t = toks := t :: !toks in
  let i = ref 0 in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end else if is_lower c || is_upper c then begin
      let j = ref !i in
      while !j < n && is_alnum s.[!j] do incr j done;
      let w = String.sub s !i (!j - !i) in
      add (if is_upper c then TUpper w else if w = "not" then TNot else TLower w);
      i := !j
    end else if c = '_' then begin
      if !i + 1 < n && is_alnum s.[!i + 1] then raise Parse_error;
      add TAnon; incr i
    end else if is_digit c then begin
      let j = ref !i in
      while !j < n && is_digit s.[!j] do incr j done;
      if !j - !i > 18 then raise Parse_error;
      add (TInt (int_of_string (String.sub s !i (!j - !i))));
      i := !j
    end else begin
      let nx = if !i + 1 < n then s.[!i + 1] else ' ' in
      match c with
      | '(' -> add LP; incr i
      | ')' -> add RP; incr i
      | ',' -> add Comma; incr i
      | '.' -> add Dot; incr i
      | '=' -> add EqT; incr i
      | ':' when nx = '-' -> add Neck; i := !i + 2
      | '?' when nx = '-' -> add QMark; i := !i + 2
      | '!' when nx = '=' -> add NeqT; i := !i + 2
      | _ -> raise Parse_error
    end
  done;
  List.rev !toks

let program s =
  let toks = ref (tokenize s) in
  let peek () = match !toks with [] -> None | t :: _ -> Some t in
  let peek2 () = match !toks with _ :: t :: _ -> Some t | _ -> None in
  let adv () = match !toks with [] -> raise Parse_error | _ :: r -> toks := r in
  let expect t = if peek () = Some t then adv () else raise Parse_error in
  let term () =
    match peek () with
    | Some (TLower w) -> adv (); Const (Id w)
    | Some (TInt k) -> adv (); Const (Int k)
    | Some (TUpper v) -> adv (); Var v
    | Some TAnon -> adv (); Anon
    | _ -> raise Parse_error in
  let atom () =
    match peek () with
    | Some (TLower p) ->
      adv ();
      if peek () = Some LP then begin
        adv ();
        let first = term () in
        let rec more acc =
          if peek () = Some Comma then (adv (); more (term () :: acc))
          else List.rev acc in
        let args = more [first] in
        expect RP;
        { pred = p; args }
      end else { pred = p; args = [] }
    | _ -> raise Parse_error in
  let literal () =
    match peek () with
    | Some TNot -> adv (); Neg (atom ())
    | Some (TLower _) when (peek2 () = Some EqT || peek2 () = Some NeqT) ->
      let a = term () in
      let op = peek () in adv ();
      let b = term () in
      if op = Some EqT then Eq (a, b) else Neq (a, b)
    | Some (TLower _) -> Pos (atom ())
    | Some _ ->
      let a = term () in
      let op = peek () in
      (match op with Some EqT | Some NeqT -> adv () | _ -> raise Parse_error);
      let b = term () in
      if op = Some EqT then Eq (a, b) else Neq (a, b)
    | None -> raise Parse_error in
  let clause () =
    if peek () = Some QMark then begin
      adv (); let a = atom () in expect Dot; Query a
    end else begin
      let h = atom () in
      match peek () with
      | Some Dot -> adv (); Fact h
      | Some Neck ->
        adv ();
        let first = literal () in
        let rec more acc =
          if peek () = Some Comma then (adv (); more (literal () :: acc))
          else List.rev acc in
        let body = more [first] in
        expect Dot; Rule (h, body)
      | _ -> raise Parse_error
    end in
  let rec loop acc =
    if !toks = [] then List.rev acc else loop (clause () :: acc) in
  loop []
