type value = Int of int | Id of string | Str of string
type term = Const of value | Var of string | Anon
type atom = { pred : string; args : term list }
type lit = Pos of atom | Neg of atom | Eq of term * term | Neq of term * term
  | Lt of term * term | Le of term * term
type clause = Fact of atom | Rule of atom * lit list | Query of atom * bool
type tok = TLower of string | TNot | TUpper of string | TAnon | TInt of int
  | TStr of string | TCount
  | TLp | TRp | TComma | TDot | TImp | TQ | TEq | TNeq | TLt | TLe

exception Parse_error
exception Static_error of string

let read_all () =
  let b = Buffer.create 4096 in
  (try while true do Buffer.add_channel b stdin 1 done with End_of_file -> ());
  Buffer.contents b

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_alnum c = is_lower c || is_upper c || is_digit c || c = '_'

let lex s =
  let n = String.length s in
  let toks = ref [] in
  let i = ref 0 in
  let add t = toks := t :: !toks in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end else if c = '"' then begin
      let b = Buffer.create 16 in
      let j = ref (!i + 1) in
      let fin = ref false in
      while not !fin do
        if !j >= n then raise Parse_error;
        let d = s.[!j] in
        if d = '\n' then raise Parse_error
        else if d = '"' then begin fin := true; incr j end
        else if d = '\\' then begin
          if !j + 1 >= n then raise Parse_error;
          let e = s.[!j + 1] in
          if e = '"' || e = '\\' then begin Buffer.add_char b e; j := !j + 2 end
          else raise Parse_error
        end else begin Buffer.add_char b d; incr j end
      done;
      add (TStr (Buffer.contents b));
      i := !j
    end else if is_lower c || is_upper c then begin
      let j = ref !i in
      while !j < n && is_alnum s.[!j] do incr j done;
      let w = String.sub s !i (!j - !i) in
      i := !j;
      if is_upper c then add (TUpper w)
      else if w = "not" then add TNot
      else if w = "count" then add TCount
      else add (TLower w)
    end else if is_digit c then begin
      let j = ref !i in
      while !j < n && is_digit s.[!j] do incr j done;
      if !j - !i > 18 then raise Parse_error;
      add (TInt (int_of_string (String.sub s !i (!j - !i))));
      i := !j
    end else if c = '_' then begin
      if !i + 1 < n && is_alnum s.[!i+1] then raise Parse_error;
      add TAnon; incr i
    end else begin
      let nx = if !i + 1 < n then s.[!i+1] else '\000' in
      match c with
      | '(' -> add TLp; incr i
      | ')' -> add TRp; incr i
      | ',' -> add TComma; incr i
      | '.' -> add TDot; incr i
      | '=' -> add TEq; incr i
      | ':' when nx = '-' -> add TImp; i := !i + 2
      | '?' when nx = '-' -> add TQ; i := !i + 2
      | '!' when nx = '=' -> add TNeq; i := !i + 2
      | '<' when nx = '=' -> add TLe; i := !i + 2
      | '<' -> add TLt; incr i
      | _ -> raise Parse_error
    end
  done;
  Array.of_list (List.rev !toks)

let parse toks =
  let n = Array.length toks in
  let pos = ref 0 in
  let peek () = if !pos < n then Some toks.(!pos) else None in
  let peek2 () = if !pos + 1 < n then Some toks.(!pos + 1) else None in
  let adv () = incr pos in
  let expect t = if peek () = Some t then adv () else raise Parse_error in
  let term () =
    match peek () with
    | Some (TLower s) -> adv (); Const (Id s)
    | Some (TInt k) -> adv (); Const (Int k)
    | Some (TStr s) -> adv (); Const (Str s)
    | Some (TUpper s) -> adv (); Var s
    | Some TAnon -> adv (); Anon
    | _ -> raise Parse_error in
  let atom () =
    match peek () with
    | Some (TLower p) ->
      adv ();
      if peek () = Some TLp then begin
        adv ();
        let first = term () in
        let args = ref [first] in
        while peek () = Some TComma do adv (); args := term () :: !args done;
        expect TRp;
        { pred = p; args = List.rev !args }
      end else { pred = p; args = [] }
    | _ -> raise Parse_error in
  let cmp () =
    let a = term () in
    let op = peek () in
    adv ();
    let b = term () in
    match op with
    | Some TEq -> Eq (a, b)
    | Some TNeq -> Neq (a, b)
    | Some TLt -> Lt (a, b)
    | Some TLe -> Le (a, b)
    | _ -> raise Parse_error in
  let literal () =
    match peek () with
    | Some TNot -> adv (); Neg (atom ())
    | Some (TLower _) ->
      (match peek2 () with
       | Some TEq | Some TNeq | Some TLt | Some TLe -> cmp ()
       | _ -> Pos (atom ()))
    | _ -> cmp () in
  let clauses = ref [] in
  while !pos < n do
    if peek () = Some TQ then begin
      adv ();
      let counting = (peek () = Some TCount) in
      if counting then adv ();
      let a = atom () in
      expect TDot; clauses := Query (a, counting) :: !clauses
    end else begin
      let h = atom () in
      match peek () with
      | Some TDot -> adv (); clauses := Fact h :: !clauses
      | Some TImp ->
        adv ();
        let l = ref [literal ()] in
        while peek () = Some TComma do adv (); l := literal () :: !l done;
        expect TDot;
        clauses := Rule (h, List.rev !l) :: !clauses
      | _ -> raise Parse_error
    end
  done;
  List.rev !clauses

let atoms_of_clause = function
  | Fact a | Query (a, _) -> [a]
  | Rule (h, body) ->
    h :: List.concat_map (function Pos a | Neg a -> [a] | _ -> []) body

let check clauses =
  (* arity *)
  let ar = Hashtbl.create 16 in
  List.iter (fun c -> List.iter (fun a ->
    let k = List.length a.args in
    match Hashtbl.find_opt ar a.pred with
    | None -> Hashtbl.add ar a.pred k
    | Some k' -> if k <> k' then raise (Static_error "arity")) (atoms_of_clause c)) clauses;
  (* undefined: a predicate is defined by a fact or a rule head *)
  let defined = Hashtbl.create 16 in
  List.iter (function
    | Fact a | Rule (a, _) -> Hashtbl.replace defined a.pred ()
    | Query _ -> ()) clauses;
  List.iter (fun c ->
    let used = match c with
      | Fact _ -> []
      | Rule (_, body) -> List.concat_map (function Pos a | Neg a -> [a] | _ -> []) body
      | Query (a, _) -> [a] in
    List.iter (fun a ->
      if not (Hashtbl.mem defined a.pred) then raise (Static_error "undefined")) used) clauses;
  (* unsafe *)
  let vars_of ts = List.filter_map (function Var v -> Some v | _ -> None) ts in
  let has_anon ts = List.exists (fun t -> t = Anon) ts in
  let unsafe = ref false in
  List.iter (function
    | Fact a -> if List.exists (fun t -> t <> Anon && (match t with Const _ -> false | _ -> true)) a.args
                  || has_anon a.args then unsafe := true
    | Query _ -> ()
    | Rule (h, body) ->
      if has_anon h.args then unsafe := true;
      let posv = List.concat_map (function Pos a -> vars_of a.args | _ -> []) body in
      let need = ref (vars_of h.args) in
      List.iter (function
        | Neg a -> need := vars_of a.args @ !need
        | Eq (a, b) | Neq (a, b) | Lt (a, b) | Le (a, b) ->
          if has_anon [a; b] then unsafe := true;
          need := vars_of [a; b] @ !need
        | Pos _ -> ()) body;
      if List.exists (fun v -> not (List.mem v posv)) !need then unsafe := true) clauses;
  if !unsafe then raise (Static_error "unsafe");
  (* stratification *)
  let idx = Hashtbl.create 16 in
  Hashtbl.iter (fun p _ -> Hashtbl.replace idx p (Hashtbl.length idx)) ar;
  let np = Hashtbl.length idx in
  let reach = Array.make_matrix np np false in
  let negs = ref [] in
  List.iter (function
    | Rule (h, body) ->
      let hi = Hashtbl.find idx h.pred in
      List.iter (function
        | Pos a -> reach.(hi).(Hashtbl.find idx a.pred) <- true
        | Neg a -> let q = Hashtbl.find idx a.pred in
          reach.(hi).(q) <- true; negs := (hi, q) :: !negs
        | _ -> ()) body
    | _ -> ()) clauses;
  for i = 0 to np - 1 do reach.(i).(i) <- true done;
  for k = 0 to np - 1 do for i = 0 to np - 1 do if reach.(i).(k) then
    for j = 0 to np - 1 do if reach.(k).(j) then reach.(i).(j) <- true done done done;
  if List.exists (fun (h, q) -> reach.(q).(h)) !negs then raise (Static_error "unstratifiable");
  (idx, np)

let compare_value a b = match a, b with
  | Int x, Int y -> compare x y
  | Int _, _ -> -1
  | _, Int _ -> 1
  | Id x, Id y -> compare x y
  | Id _, Str _ -> -1
  | Str _, Id _ -> 1
  | Str x, Str y -> compare x y

let rec compare_tuple a b = match a, b with
  | [], [] -> 0 | [], _ -> -1 | _, [] -> 1
  | x :: xs, y :: ys -> let c = compare_value x y in if c <> 0 then c else compare_tuple xs ys

let show_value = function
  | Int n -> string_of_int n
  | Id s -> s
  | Str s ->
    let b = Buffer.create (String.length s + 2) in
    Buffer.add_char b '"';
    String.iter (fun c -> match c with
      | '\\' -> Buffer.add_string b "\\\\"
      | '"' -> Buffer.add_string b "\\\""
      | c -> Buffer.add_char b c) s;
    Buffer.add_char b '"';
    Buffer.contents b
let show_term = function Const v -> show_value v | Var s -> s | Anon -> "_"
let show_atom a =
  if a.args = [] then a.pred
  else a.pred ^ "(" ^ String.concat ", " (List.map show_term a.args) ^ ")"

(* relations *)
type rel = { tbl : (value array, unit) Hashtbl.t; mutable all : value array list }
let rels : (string, rel) Hashtbl.t = Hashtbl.create 16
let get_rel p = match Hashtbl.find_opt rels p with
  | Some r -> r
  | None -> let r = { tbl = Hashtbl.create 16; all = [] } in Hashtbl.add rels p r; r
let add_fact p t =
  let r = get_rel p in
  if Hashtbl.mem r.tbl t then false
  else (Hashtbl.add r.tbl t (); r.all <- t :: r.all; true)

type cterm = CC of value | CV of int | CA
type catom = { cp : string; cargs : cterm array }
type clit = CPos of catom | CNeg of catom | CEq of cterm * cterm | CNeq of cterm * cterm
  | CLt of cterm * cterm | CLe of cterm * cterm
type crule = { head : catom; body : clit list; nvars : int; }

let compile_rule h body =
  let tbl = Hashtbl.create 8 in
  let ct = function
    | Const v -> CC v | Anon -> CA
    | Var s -> (match Hashtbl.find_opt tbl s with
        | Some i -> CV i
        | None -> let i = Hashtbl.length tbl in Hashtbl.add tbl s i; CV i) in
  let ca a = { cp = a.pred; cargs = Array.of_list (List.map ct a.args) } in
  let body' = List.map (function
    | Pos a -> CPos (ca a) | Neg a -> CNeg (ca a)
    | Eq (a, b) -> let a = ct a in let b = ct b in CEq (a, b)
    | Neq (a, b) -> let a = ct a in let b = ct b in CNeq (a, b)
    | Lt (a, b) -> let a = ct a in let b = ct b in CLt (a, b)
    | Le (a, b) -> let a = ct a in let b = ct b in CLe (a, b)) body in
  let head = ca h in
  { head; body = body'; nvars = Hashtbl.length tbl }

let () =
  let input = read_all () in
  let clauses =
    try parse (lex input) with Parse_error ->
      print_string "error: parse\n"; exit 1 in
  let (idx, np) =
    try check clauses with Static_error c ->
      print_string ("error: " ^ c ^ "\n"); exit 1 in
  (* strata *)
  let strat = Array.make np 0 in
  let edges = ref [] in
  List.iter (function
    | Rule (h, body) ->
      let hi = Hashtbl.find idx h.pred in
      List.iter (function
        | Pos a -> edges := (hi, Hashtbl.find idx a.pred, 0) :: !edges
        | Neg a -> edges := (hi, Hashtbl.find idx a.pred, 1) :: !edges
        | _ -> ()) body
    | _ -> ()) clauses;
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun (h, q, w) ->
      if strat.(h) < strat.(q) + w then (strat.(h) <- strat.(q) + w; changed := true)) !edges
  done;
  let maxs = Array.fold_left max 0 strat in
  List.iter (function
    | Fact a ->
      ignore (add_fact a.pred (Array.of_list (List.map (function Const v -> v | _ -> assert false) a.args)))
    | _ -> ()) clauses;
  let rules = List.filter_map (function
    | Rule (h, b) -> Some (Hashtbl.find idx h.pred, compile_rule h b) | _ -> None) clauses in
  let run_stratum k =
    let rs = List.filter_map (fun (hi, r) -> if strat.(hi) = k then Some r else None) rules in
    (* delta: pred -> tuples *)
    let delta : (string, value array list) Hashtbl.t = Hashtbl.create 16 in
    Hashtbl.iter (fun p r -> Hashtbl.replace delta p r.all) rels;
    let first = ref true in
    let continue = ref true in
    while !continue do
      let newd : (string, value array list) Hashtbl.t = Hashtbl.create 16 in
      let produced = ref false in
      List.iter (fun r ->
        let env = Array.make (max 1 r.nvars) None in
        let get = function CC v -> Some v | CV i -> env.(i) | CA -> None in
        let fire () =
          let t = Array.map (function CC v -> v | CV i -> (match env.(i) with Some v -> v | None -> assert false) | CA -> assert false) r.head.cargs in
          if add_fact r.head.cp t then begin
            produced := true;
            let l = try Hashtbl.find newd r.head.cp with Not_found -> [] in
            Hashtbl.replace newd r.head.cp (t :: l)
          end in
        let match_atom a t k =
          let trail = ref [] in
          let ok = ref true in
          let j = ref 0 in
          let n = Array.length a.cargs in
          while !ok && !j < n do
            (match a.cargs.(!j) with
             | CA -> ()
             | CC v -> if v <> t.(!j) then ok := false
             | CV i -> (match env.(i) with
                 | Some v -> if v <> t.(!j) then ok := false
                 | None -> env.(i) <- Some t.(!j); trail := i :: !trail));
            incr j
          done;
          if !ok then k ();
          List.iter (fun i -> env.(i) <- None) !trail in
        (* body ordering: positives first in order, then others *)
        let pos = List.filter (function CPos _ -> true | _ -> false) r.body in
        let others = List.filter (function CPos _ -> false | _ -> true) r.body in
        let checks () =
          List.for_all (function
            | CEq (a, b) -> get a = get b
            | CNeq (a, b) -> get a <> get b
            | CLt (a, b) -> compare_value (Option.get (get a)) (Option.get (get b)) < 0
            | CLe (a, b) -> compare_value (Option.get (get a)) (Option.get (get b)) <= 0
            | CNeg a ->
              let rl = get_rel a.cp in
              if Array.exists (fun t -> t = CA) a.cargs then begin
                not (List.exists (fun t ->
                  let ok = ref true in
                  Array.iteri (fun j c -> match c with
                    | CA -> ()
                    | _ -> if get c <> Some t.(j) then ok := false) a.cargs;
                  !ok) rl.all)
              end else begin
                let t = Array.map (fun c -> match get c with Some v -> v | None -> assert false) a.cargs in
                not (Hashtbl.mem rl.tbl t)
              end
            | CPos _ -> true) others in
        let rec go ps dpos i =
          match ps with
          | [] -> if checks () then fire ()
          | CPos a :: rest ->
            let src = if i = dpos then (try Hashtbl.find delta a.cp with Not_found -> [])
              else (get_rel a.cp).all in
            List.iter (fun t -> match_atom a t (fun () -> go rest dpos (i + 1))) src
          | _ -> () in
        let np_ = List.length pos in
        if np_ = 0 then (if !first then (if checks () then fire ()))
        else for d = 0 to np_ - 1 do go pos d 0 done) rs;
      first := false;
      Hashtbl.reset delta;
      Hashtbl.iter (fun p l -> Hashtbl.replace delta p l) newd;
      continue := !produced
    done in
  for k = 0 to maxs do run_stratum k done;
  (* queries *)
  let out = Buffer.create 1024 in
  List.iter (function
    | Query (q, counting) ->
      Buffer.add_string out ((if counting then "?- count " else "?- ") ^ show_atom q ^ ".\n");
      let vars = ref [] in
      List.iter (function Var v -> if not (List.mem v !vars) then vars := !vars @ [v] | _ -> ()) q.args;
      let qa = Array.of_list q.args in
      let res = ref [] in
      List.iter (fun t ->
        let env = Hashtbl.create 4 in
        let ok = ref true in
        Array.iteri (fun j c -> match c with
          | Anon -> ()
          | Const v -> if v <> t.(j) then ok := false
          | Var s -> (match Hashtbl.find_opt env s with
              | Some v -> if v <> t.(j) then ok := false
              | None -> Hashtbl.add env s t.(j))) qa;
        if !ok then res := List.map (fun v -> Hashtbl.find env v) !vars :: !res)
        (get_rel q.pred).all;
      if counting then begin
        let n =
          if !vars = [] then (if !res = [] then 0 else 1)
          else List.length (List.sort_uniq compare_tuple !res) in
        Buffer.add_string out ("count = " ^ string_of_int n ^ "\n")
      end
      else if !res = [] then Buffer.add_string out "no\n"
      else if !vars = [] then Buffer.add_string out "yes\n"
      else begin
        let sorted = List.sort_uniq compare_tuple !res in
        List.iter (fun tup ->
          Buffer.add_string out
            (String.concat ", " (List.map2 (fun v x -> v ^ " = " ^ show_value x) !vars tup));
          Buffer.add_char out '\n') sorted
      end
    | _ -> ()) clauses;
  print_string (Buffer.contents out)
