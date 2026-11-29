(* A Datalog interpreter. Reads one program on standard input, checks it
   for static errors, computes its model and answers its queries.
   The behaviour is specified in SPEC.md. *)

exception Parse_error
exception Static_error of string

(* ---------- values and their order ---------- *)

type value = Sym of string | Num of int

let cmp_value a b =
  match (a, b) with
  | Num x, Num y -> compare (x : int) y
  | Num _, Sym _ -> -1
  | Sym _, Num _ -> 1
  | Sym x, Sym y -> String.compare x y

let compare_tuples (a : value array) (b : value array) =
  let n = min (Array.length a) (Array.length b) in
  let rec go i =
    if i >= n then compare (Array.length a) (Array.length b)
    else
      let c = cmp_value a.(i) b.(i) in
      if c <> 0 then c else go (i + 1)
  in
  go 0

let string_of_value = function Sym s -> s | Num n -> string_of_int n

(* ---------- lexer ---------- *)

type token =
  | LOWER of string
  | NOT
  | UPPER of string
  | ANON
  | INT of int
  | LPAREN
  | RPAREN
  | COMMA
  | DOT
  | COLONDASH
  | QDASH
  | EQ
  | NEQ
  | EOF

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_idchar c = is_lower c || is_upper c || is_digit c || c = '_'

let tokenize (s : string) : token array =
  let n = String.length s in
  let toks = ref [] in
  let push t = toks := t :: !toks in
  let i = ref 0 in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do
        incr i
      done
    end
    else if is_lower c then begin
      let j = ref !i in
      while !j < n && is_idchar s.[!j] do
        incr j
      done;
      let w = String.sub s !i (!j - !i) in
      push (if w = "not" then NOT else LOWER w);
      i := !j
    end
    else if is_upper c then begin
      let j = ref !i in
      while !j < n && is_idchar s.[!j] do
        incr j
      done;
      push (UPPER (String.sub s !i (!j - !i)));
      i := !j
    end
    else if c = '_' then begin
      if !i + 1 < n && is_idchar s.[!i + 1] then raise Parse_error;
      push ANON;
      incr i
    end
    else if is_digit c then begin
      let j = ref !i in
      while !j < n && is_digit s.[!j] do
        incr j
      done;
      if !j - !i > 18 then raise Parse_error;
      let v = ref 0 in
      for k = !i to !j - 1 do
        v := (!v * 10) + (Char.code s.[k] - 48)
      done;
      push (INT !v);
      i := !j
    end
    else begin
      let next = if !i + 1 < n then s.[!i + 1] else '\000' in
      match c with
      | '(' -> push LPAREN; incr i
      | ')' -> push RPAREN; incr i
      | ',' -> push COMMA; incr i
      | '.' -> push DOT; incr i
      | '=' -> push EQ; incr i
      | ':' when next = '-' -> push COLONDASH; i := !i + 2
      | '?' when next = '-' -> push QDASH; i := !i + 2
      | '!' when next = '=' -> push NEQ; i := !i + 2
      | _ -> raise Parse_error
    end
  done;
  Array.of_list (List.rev (EOF :: !toks))

(* ---------- syntax tree and parser ---------- *)

type term = Const of value | Var of string | Anon
type atom = { pred : string; args : term list }

(* Cmp (t1, t2, true) is t1 = t2; Cmp (t1, t2, false) is t1 != t2. *)
type literal = Pos of atom | Neg of atom | Cmp of term * term * bool
type clause = Fact of atom | Rule of atom * literal list | Query of atom

let parse (toks : token array) : clause list =
  let pos = ref 0 in
  let peek () = toks.(!pos) in
  let peek1 () = if !pos + 1 < Array.length toks then toks.(!pos + 1) else EOF in
  let advance () = if !pos < Array.length toks - 1 then incr pos in
  let expect t = if peek () = t then advance () else raise Parse_error in
  let parse_term () =
    match peek () with
    | LOWER s -> advance (); Const (Sym s)
    | INT n -> advance (); Const (Num n)
    | UPPER v -> advance (); Var v
    | ANON -> advance (); Anon
    | _ -> raise Parse_error
  in
  let parse_atom () =
    match peek () with
    | LOWER name ->
      advance ();
      if peek () = LPAREN then begin
        advance ();
        let first = parse_term () in
        let rec more acc =
          if peek () = COMMA then begin
            advance ();
            let t = parse_term () in
            more (t :: acc)
          end
          else List.rev acc
        in
        let args = more [ first ] in
        expect RPAREN;
        { pred = name; args }
      end
      else { pred = name; args = [] }
    | _ -> raise Parse_error
  in
  let parse_literal () =
    match peek () with
    | NOT ->
      advance ();
      Neg (parse_atom ())
    | LOWER _ when peek1 () = EQ || peek1 () = NEQ ->
      let t = parse_term () in
      let eq = peek () = EQ in
      advance ();
      let u = parse_term () in
      Cmp (t, u, eq)
    | LOWER _ -> Pos (parse_atom ())
    | UPPER _ | ANON | INT _ ->
      let t = parse_term () in
      let eq =
        match peek () with
        | EQ -> true
        | NEQ -> false
        | _ -> raise Parse_error
      in
      advance ();
      let u = parse_term () in
      Cmp (t, u, eq)
    | _ -> raise Parse_error
  in
  let parse_clause () =
    match peek () with
    | QDASH ->
      advance ();
      let a = parse_atom () in
      expect DOT;
      Query a
    | LOWER _ -> (
      let h = parse_atom () in
      match peek () with
      | DOT ->
        advance ();
        Fact h
      | COLONDASH ->
        advance ();
        let first = parse_literal () in
        let rec more acc =
          if peek () = COMMA then begin
            advance ();
            let l = parse_literal () in
            more (l :: acc)
          end
          else List.rev acc
        in
        let body = more [ first ] in
        expect DOT;
        Rule (h, body)
      | _ -> raise Parse_error)
    | _ -> raise Parse_error
  in
  let rec loop acc =
    if peek () = EOF then List.rev acc
    else
      let c = parse_clause () in
      loop (c :: acc)
  in
  loop []

(* ---------- static checks ---------- *)

let check_arity (clauses : clause list) =
  let arities = Hashtbl.create 16 in
  let see a =
    let k = List.length a.args in
    match Hashtbl.find_opt arities a.pred with
    | None -> Hashtbl.add arities a.pred k
    | Some k' -> if k <> k' then raise (Static_error "arity")
  in
  List.iter
    (function
      | Fact a | Query a -> see a
      | Rule (h, body) ->
        see h;
        List.iter (function Pos a | Neg a -> see a | Cmp _ -> ()) body)
    clauses

let check_safety (clauses : clause list) =
  let unsafe () = raise (Static_error "unsafe") in
  let named = function Var v -> [ v ] | _ -> [] in
  let check_terms ~anon_ok bound terms =
    List.iter
      (function
        | Const _ -> ()
        | Anon -> if not anon_ok then unsafe ()
        | Var v -> if not (List.mem v bound) then unsafe ())
      terms
  in
  List.iter
    (function
      | Fact a ->
        if List.exists (function Const _ -> false | _ -> true) a.args then unsafe ()
      | Query _ -> ()
      | Rule (h, body) ->
        let bound =
          List.concat_map (function Pos a -> List.concat_map named a.args | _ -> []) body
        in
        check_terms ~anon_ok:false bound h.args;
        List.iter
          (function
            | Pos _ -> ()
            | Neg a -> check_terms ~anon_ok:true bound a.args
            | Cmp (t1, t2, _) -> check_terms ~anon_ok:false bound [ t1; t2 ])
          body)
    clauses

(* Builds the dependency graph, rejects unstratifiable programs, and returns
   a stratification (least numbers) together with its largest number. *)
let stratify (clauses : clause list) : (string, int) Hashtbl.t * int =
  let nodes = Hashtbl.create 16 in
  let edges = ref [] in
  let note p = Hashtbl.replace nodes p () in
  List.iter
    (function
      | Fact a | Query a -> note a.pred
      | Rule (h, body) ->
        note h.pred;
        List.iter
          (function
            | Pos a ->
              note a.pred;
              edges := (h.pred, a.pred, false) :: !edges
            | Neg a ->
              note a.pred;
              edges := (h.pred, a.pred, true) :: !edges
            | Cmp _ -> ())
          body)
    clauses;
  let edges = !edges in
  let succs n = List.filter_map (fun (h, q, _) -> if h = n then Some q else None) edges in
  let reaches src dst =
    let seen = Hashtbl.create 16 in
    let rec dfs n =
      if not (Hashtbl.mem seen n) then begin
        Hashtbl.add seen n ();
        List.iter dfs (succs n)
      end
    in
    dfs src;
    Hashtbl.mem seen dst
  in
  List.iter
    (fun (h, q, neg) -> if neg && reaches q h then raise (Static_error "unstratifiable"))
    edges;
  let strata = Hashtbl.create 16 in
  Hashtbl.iter (fun p () -> Hashtbl.replace strata p 0) nodes;
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter
      (fun (h, q, neg) ->
        let need = Hashtbl.find strata q + (if neg then 1 else 0) in
        if Hashtbl.find strata h < need then begin
          Hashtbl.replace strata h need;
          changed := true
        end)
      edges
  done;
  let k = Hashtbl.fold (fun _ v acc -> max v acc) strata 0 in
  (strata, k)

(* ---------- compiled rules and the database ---------- *)

type cterm = CConst of value | CVar of int | CAnon
type catom = { cpred : string; cargs : cterm array }
type clit = CNeg of catom | CCmp of cterm * cterm * bool

type crule = {
  head : catom;
  pos : catom array; (* positive body atoms, in order *)
  checks : clit array; (* negated atoms and comparisons *)
  nvars : int;
}

(* idx caches, for some lists of bound column positions, a table from the
   values at those columns to the matching tuples. It is emptied whenever
   the relation gains a fact. *)
type relation = {
  tbl : (value array, unit) Hashtbl.t;
  mutable all : value array list;
  mutable idx : (int list * (value array, value array list) Hashtbl.t) list;
}

let db : (string, relation) Hashtbl.t = Hashtbl.create 16

let add_tuple rel tup =
  Hashtbl.add rel.tbl tup ();
  rel.all <- tup :: rel.all;
  rel.idx <- []

let get_rel p =
  match Hashtbl.find_opt db p with
  | Some r -> r
  | None ->
    let r = { tbl = Hashtbl.create 16; all = []; idx = [] } in
    Hashtbl.add db p r;
    r

let compile_rule (h : atom) (body : literal list) : crule =
  let vars = Hashtbl.create 8 in
  let nv = ref 0 in
  let ct t =
    match t with
    | Const v -> CConst v
    | Anon -> CAnon
    | Var n -> (
      match Hashtbl.find_opt vars n with
      | Some i -> CVar i
      | None ->
        let i = !nv in
        Hashtbl.add vars n i;
        incr nv;
        CVar i)
  in
  let ca a = { cpred = a.pred; cargs = Array.of_list (List.map ct a.args) } in
  let head = ca h in
  let pos = ref [] in
  let checks = ref [] in
  List.iter
    (function
      | Pos a -> pos := ca a :: !pos
      | Neg a -> checks := CNeg (ca a) :: !checks
      | Cmp (t1, t2, e) ->
        let c1 = ct t1 in
        let c2 = ct t2 in
        checks := CCmp (c1, c2, e) :: !checks)
    body;
  {
    head;
    pos = Array.of_list (List.rev !pos);
    checks = Array.of_list (List.rev !checks);
    nvars = !nv;
  }

(* Enumerates every assignment under which the rule fires. The positive atom
   at index delta_pos (if any) ranges over delta_tuples; the others range over
   the whole database. Negations and comparisons are judged at the end. *)
(* The tuples of rel whose values at the positions bp equal key. *)
let scan_list (rel : relation) (bp : int list) (key : value array) : value array list =
  match bp with
  | [] -> rel.all
  | _ ->
    let table =
      match List.assoc_opt bp rel.idx with
      | Some t -> t
      | None ->
        let t = Hashtbl.create 64 in
        List.iter
          (fun tup ->
            let k = Array.of_list (List.map (fun p -> tup.(p)) bp) in
            let prev = Option.value ~default:[] (Hashtbl.find_opt t k) in
            Hashtbl.replace t k (tup :: prev))
          rel.all;
        rel.idx <- (bp, t) :: rel.idx;
        t
    in
    Option.value ~default:[] (Hashtbl.find_opt table key)

let eval_rule (r : crule) (delta_pos : int) (delta_tuples : value array list)
    (emit : value array -> unit) =
  let env : value option array = Array.make r.nvars None in
  let val_of = function
    | CConst v -> v
    | CVar i -> ( match env.(i) with Some v -> v | None -> failwith "unbound variable")
    | CAnon -> failwith "anonymous variable in a value position"
  in
  let same a b = cmp_value a b = 0 in
  (* Positions of the atom whose value is already known. *)
  let bound_positions (a : catom) =
    List.filter
      (fun k ->
        match a.cargs.(k) with
        | CConst _ -> true
        | CVar i -> env.(i) <> None
        | CAnon -> false)
      (List.init (Array.length a.cargs) (fun k -> k))
  in
  let matches_pattern (cargs : cterm array) (t : value array) =
    let ok = ref true in
    Array.iteri
      (fun k c ->
        match c with
        | CAnon -> ()
        | _ -> if not (same (val_of c) t.(k)) then ok := false)
      cargs;
    !ok
  in
  let exists_match (a : catom) =
    match Hashtbl.find_opt db a.cpred with
    | None -> false
    | Some rel ->
      if Array.exists (function CAnon -> true | _ -> false) a.cargs then
        let bp = bound_positions a in
        let key = Array.of_list (List.map (fun p -> val_of a.cargs.(p)) bp) in
        List.exists (matches_pattern a.cargs) (scan_list rel bp key)
      else Hashtbl.mem rel.tbl (Array.map val_of a.cargs)
  in
  let check_ok = function
    | CCmp (x, y, eq) -> same (val_of x) (val_of y) = eq
    | CNeg a -> not (exists_match a)
  in
  let fully_bound (a : catom) =
    Array.for_all
      (function
        | CConst _ -> true
        | CVar i -> env.(i) <> None
        | CAnon -> false)
      a.cargs
  in
  let try_tuple (a : catom) (t : value array) (k : unit -> unit) =
    let bound = ref [] in
    let ok = ref true in
    Array.iteri
      (fun i c ->
        if !ok then
          match c with
          | CAnon -> ()
          | CConst v -> if not (same v t.(i)) then ok := false
          | CVar x -> (
            match env.(x) with
            | Some v -> if not (same v t.(i)) then ok := false
            | None ->
              env.(x) <- Some t.(i);
              bound := x :: !bound))
      a.cargs;
    if !ok then k ();
    List.iter (fun x -> env.(x) <- None) !bound
  in
  let rec go j =
    if j = Array.length r.pos then begin
      if Array.for_all check_ok r.checks then emit (Array.map val_of r.head.cargs)
    end
    else begin
      let a = r.pos.(j) in
      if j = delta_pos then
        List.iter (fun t -> try_tuple a t (fun () -> go (j + 1))) delta_tuples
      else if fully_bound a then begin
        match Hashtbl.find_opt db a.cpred with
        | Some rel when Hashtbl.mem rel.tbl (Array.map val_of a.cargs) -> go (j + 1)
        | _ -> ()
      end
      else begin
        match Hashtbl.find_opt db a.cpred with
        | None -> ()
        | Some rel ->
          let bp = bound_positions a in
          let key = Array.of_list (List.map (fun p -> val_of a.cargs.(p)) bp) in
          List.iter (fun t -> try_tuple a t (fun () -> go (j + 1))) (scan_list rel bp key)
      end
    end
  in
  go 0

(* Computes the model stratum by stratum, semi-naively. Within stratum i the
   first pass uses the whole database; each later round uses only the facts
   added in the previous round for one recursive positive atom at a time. *)
let run_model (rules : (int * crule) list) (k : int) (stratum : string -> int) =
  let pending = ref [] in
  let emit r tup = pending := (r.head.cpred, tup) :: !pending in
  let commit () =
    let delta = Hashtbl.create 8 in
    List.iter
      (fun (p, tup) ->
        let rel = get_rel p in
        if not (Hashtbl.mem rel.tbl tup) then begin
          add_tuple rel tup;
          let prev = Option.value ~default:[] (Hashtbl.find_opt delta p) in
          Hashtbl.replace delta p (tup :: prev)
        end)
      (List.rev !pending);
    pending := [];
    delta
  in
  for i = 0 to k do
    let rs = List.filter_map (fun (s, r) -> if s = i then Some r else None) rules in
    match rs with
    | [] -> ()
    | _ ->
      List.iter (fun r -> eval_rule r (-1) [] (emit r)) rs;
      let delta = ref (commit ()) in
      while Hashtbl.length !delta > 0 do
        let cur = !delta in
        List.iter
          (fun r ->
            Array.iteri
              (fun j (a : catom) ->
                if stratum a.cpred = i then
                  match Hashtbl.find_opt cur a.cpred with
                  | Some ts -> eval_rule r j ts (emit r)
                  | None -> ())
              r.pos)
          rs;
        delta := commit ()
      done
  done

(* ---------- queries ---------- *)

let format_header (a : atom) =
  let arg = function Const v -> string_of_value v | Var x -> x | Anon -> "_" in
  match a.args with
  | [] -> "?- " ^ a.pred ^ "."
  | args -> "?- " ^ a.pred ^ "(" ^ String.concat ", " (List.map arg args) ^ ")."

let named_vars (args : term list) =
  let rec go seen = function
    | [] -> List.rev seen
    | Var v :: rest -> if List.mem v seen then go seen rest else go (v :: seen) rest
    | _ :: rest -> go seen rest
  in
  go [] args

(* Matches a query's arguments against a fact; returns the bindings of named
   variables, or None when the fact does not match. *)
let match_query (args : term list) (tup : value array) : (string * value) list option =
  let rec go k env = function
    | [] -> Some env
    | t :: rest -> (
      match t with
      | Anon -> go (k + 1) env rest
      | Const v -> if cmp_value v tup.(k) = 0 then go (k + 1) env rest else None
      | Var x -> (
        match List.assoc_opt x env with
        | Some w -> if cmp_value w tup.(k) = 0 then go (k + 1) env rest else None
        | None -> go (k + 1) ((x, tup.(k)) :: env) rest))
  in
  go 0 [] args

let answer_query (a : atom) : string list =
  let vars = named_vars a.args in
  let facts = match Hashtbl.find_opt db a.pred with Some r -> r.all | None -> [] in
  let results = ref [] in
  List.iter
    (fun tup ->
      match match_query a.args tup with
      | Some env -> results := Array.of_list (List.map (fun x -> List.assoc x env) vars) :: !results
      | None -> ())
    facts;
  let header = format_header a in
  if vars = [] then [ header; (if !results <> [] then "yes" else "no") ]
  else
    let tuples = List.sort_uniq compare_tuples !results in
    if tuples = [] then [ header; "no" ]
    else
      header
      :: List.map
           (fun tup ->
             String.concat ", "
               (List.mapi (fun i x -> x ^ " = " ^ string_of_value tup.(i)) vars))
           tuples

(* ---------- main ---------- *)

let read_all () =
  let buf = Buffer.create 65536 in
  let chunk = Bytes.create 65536 in
  let rec go () =
    let n = input stdin chunk 0 65536 in
    if n > 0 then begin
      Buffer.add_subbytes buf chunk 0 n;
      go ()
    end
  in
  go ();
  Buffer.contents buf

let () =
  let src = read_all () in
  let fail cat =
    print_string ("error: " ^ cat ^ "\n");
    exit 1
  in
  let clauses = try parse (tokenize src) with Parse_error -> fail "parse" in
  try
    check_arity clauses;
    check_safety clauses;
    let strata, k = stratify clauses in
    let stratum p = Hashtbl.find strata p in
    List.iter
      (function
        | Fact a ->
          let tup =
            Array.of_list (List.map (function Const v -> v | _ -> assert false) a.args)
          in
          let rel = get_rel a.pred in
          if not (Hashtbl.mem rel.tbl tup) then add_tuple rel tup
        | _ -> ())
      clauses;
    let rules =
      List.filter_map
        (function Rule (h, body) -> Some (stratum h.pred, compile_rule h body) | _ -> None)
        clauses
    in
    run_model rules k stratum;
    let out = Buffer.create 256 in
    List.iter
      (function
        | Query a ->
          List.iter
            (fun line ->
              Buffer.add_string out line;
              Buffer.add_char out '\n')
            (answer_query a)
        | _ -> ())
      clauses;
    print_string (Buffer.contents out)
  with Static_error cat -> fail cat
