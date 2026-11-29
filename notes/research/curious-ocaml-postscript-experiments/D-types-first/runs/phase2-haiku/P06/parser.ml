open Types
exception Bad

type tok = Lower of string | Upper of string | AnonT | IntT of int | StrT of string
  | Not | Count
  | LP | RP | Comma | Dot | Neck | QMark | EqT | NeqT | LtT | LeT

let is_alnum c = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')
  || (c >= '0' && c <= '9') || c = '_'

let tokenize s =
  let n = String.length s in
  let toks = ref [] in
  let add t = toks := t :: !toks in
  let i = ref 0 in
  while !i < n do
    let c = s.[!i] in
    let word () =
      let j = ref !i in
      while !j < n && is_alnum s.[!j] do incr j done;
      let w = String.sub s !i (!j - !i) in i := !j; w in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then
      (while !i < n && s.[!i] <> '\n' do incr i done)
    else if c >= 'a' && c <= 'z' then
      (let w = word () in
       add (match w with "not" -> Not | "count" -> Count | _ -> Lower w))
    else if c >= 'A' && c <= 'Z' then add (Upper (word ()))
    else if c = '_' then begin
      if !i + 1 < n && is_alnum s.[!i + 1] then raise Bad;
      incr i; add AnonT
    end
    else if c >= '0' && c <= '9' then begin
      let j = ref !i in
      while !j < n && s.[!j] >= '0' && s.[!j] <= '9' do incr j done;
      if !j - !i > 18 then raise Bad;
      add (IntT (int_of_string (String.sub s !i (!j - !i)))); i := !j
    end
    else if c = '"' then begin
      let b = Buffer.create 16 in
      let j = ref (!i + 1) in
      let fin = ref false in
      while not !fin do
        if !j >= n then raise Bad;
        let d = s.[!j] in
        if d = '"' then (fin := true; incr j)
        else if d = '\n' then raise Bad
        else if d = '\\' then begin
          if !j + 1 >= n then raise Bad;
          let e = s.[!j + 1] in
          if e = '"' || e = '\\' then (Buffer.add_char b e; j := !j + 2)
          else raise Bad
        end
        else (Buffer.add_char b d; incr j)
      done;
      add (StrT (Buffer.contents b)); i := !j
    end
    else begin
      (match c with
       | '(' -> add LP | ')' -> add RP | ',' -> add Comma | '.' -> add Dot
       | '=' -> add EqT
       | '<' when !i + 1 < n && s.[!i + 1] = '=' -> add LeT; incr i
       | '<' -> add LtT
       | ':' when !i + 1 < n && s.[!i + 1] = '-' -> add Neck; incr i
       | '?' when !i + 1 < n && s.[!i + 1] = '-' -> add QMark; incr i
       | '!' when !i + 1 < n && s.[!i + 1] = '=' -> add NeqT; incr i
       | _ -> raise Bad);
      incr i
    end
  done;
  List.rev !toks

let parse_toks toks =
  let rest = ref toks in
  let peek () = match !rest with [] -> None | t :: _ -> Some t in
  let next () = match !rest with [] -> raise Bad | t :: r -> rest := r; t in
  let expect t = if next () <> t then raise Bad in
  let term () = match next () with
    | Lower w -> Const (Id w) | IntT k -> Const (Int k) | StrT s -> Const (Str s)
    | Upper v -> Var v | AnonT -> Anon | _ -> raise Bad in
  let atom () = match next () with
    | Lower p ->
      if peek () = Some LP then begin
        ignore (next ());
        let first = term () in
        let args = ref [first] in
        while peek () = Some Comma do ignore (next ()); args := term () :: !args done;
        expect RP;
        { pred = p; args = List.rev !args }
      end else { pred = p; args = [] }
    | _ -> raise Bad in
  let literal () =
    match !rest with
    | Not :: r -> rest := r; Neg (atom ())
    | Lower _ :: (EqT | NeqT | LtT | LeT) :: _
    | (Upper _ | IntT _ | StrT _ | AnonT) :: _ ->
      let a = term () in
      let op = next () in
      let b = term () in
      (match op with
       | EqT -> Eq (a, b) | NeqT -> Neq (a, b)
       | LtT -> Lt (a, b) | LeT -> Le (a, b)
       | _ -> raise Bad)
    | _ -> Pos (atom ()) in
  let clauses = ref [] in
  while !rest <> [] do
    if peek () = Some QMark then begin
      ignore (next ());
      if peek () = Some Count then begin
        ignore (next ()); let a = atom () in expect Dot;
        clauses := CountQuery a :: !clauses
      end else begin
        let a = atom () in expect Dot;
        clauses := Query a :: !clauses
      end
    end else begin
      let h = atom () in
      match next () with
      | Dot -> clauses := Fact h :: !clauses
      | Neck ->
        let lits = ref [literal ()] in
        while peek () = Some Comma do ignore (next ()); lits := literal () :: !lits done;
        expect Dot;
        clauses := Rule (h, List.rev !lits) :: !clauses
      | _ -> raise Bad
    end
  done;
  List.rev !clauses

let parse s = try Ok (parse_toks (tokenize s)) with Bad -> Error ()
