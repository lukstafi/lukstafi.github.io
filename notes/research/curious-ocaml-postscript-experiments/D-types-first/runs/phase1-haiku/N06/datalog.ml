(* Datalog interpreter, as specified in SPEC.md.
   Reads one program on standard input. Prints the answers to its queries,
   or "error: <category>" and exits with status 1 on a static error. *)

exception Parse_error
exception Static_error of string

(* ---------- values and their order ---------- *)

type value = VId of string | VInt of int

let compare_value a b =
  match a, b with
  | VInt x, VInt y -> Int.compare x y
  | VInt _, VId _ -> -1
  | VId _, VInt _ -> 1
  | VId x, VId y -> String.compare x y

let rec compare_tuple a b =
  match a, b with
  | [], [] -> 0
  | [], _ -> -1
  | _, [] -> 1
  | x :: xs, y :: ys ->
    let c = compare_value x y in
    if c <> 0 then c else compare_tuple xs ys

let show_value = function
  | VId s -> s
  | VInt n -> string_of_int n

(* ---------- lexer ---------- *)

type token =
  | LOWER of string
  | NOT
  | UPPER of string
  | ANON
  | INT of int
  | LP | RP | COMMA | DOT
  | IMPL | QUERY | EQ | NEQ
  | EOF

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_word c = is_lower c || is_upper c || is_digit c || c = '_'

let tokenize (s : string) : token array =
  let n = String.length s in
  let toks = ref [] in
  let push t = toks := t :: !toks in
  let i = ref 0 in
  let at j = if j < n then Some s.[j] else None in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end
    else if is_lower c then begin
      let st = !i in
      while !i < n && is_word s.[!i] do incr i done;
      let w = String.sub s st (!i - st) in
      push (if w = "not" then NOT else LOWER w)
    end
    else if is_upper c then begin
      let st = !i in
      while !i < n && is_word s.[!i] do incr i done;
      push (UPPER (String.sub s st (!i - st)))
    end
    else if c = '_' then begin
      (match at (!i + 1) with
       | Some d when is_word d -> raise Parse_error
       | _ -> ());
      push ANON;
      incr i
    end
    else if is_digit c then begin
      let st = !i in
      while !i < n && is_digit s.[!i] do incr i done;
      if !i - st > 18 then raise Parse_error;
      let v = ref 0 in
      for j = st to !i - 1 do
        v := !v * 10 + (Char.code s.[j] - Char.code '0')
      done;
      push (INT !v)
    end
    else begin
      match c with
      | '(' -> push LP; incr i
      | ')' -> push RP; incr i
      | ',' -> push COMMA; incr i
      | '.' -> push DOT; incr i
      | '=' -> push EQ; incr i
      | ':' when at (!i + 1) = Some '-' -> push IMPL; i := !i + 2
      | '?' when at (!i + 1) = Some '-' -> push QUERY; i := !i + 2
      | '!' when at (!i + 1) = Some '=' -> push NEQ; i := !i + 2
      | _ -> raise Parse_error
    end
  done;
  push EOF;
  Array.of_list (List.rev !toks)

(* ---------- syntax tree and parser ---------- *)

type term = Const of value | Var of string | Anon
type atom = { pred : string; args : term list }
type cmp_op = Eq | Ne
type literal = Pos of atom | Neg of atom | Cmp of term * cmp_op * term
type clause = Fact of atom | Rule of atom * literal list | Query of atom

let parse (toks : token array) : clause list =
  let pos = ref 0 in
  let peek () = toks.(!pos) in
  let peek2 () = if !pos + 1 < Array.length toks then toks.(!pos + 1) else EOF in
  let advance () = if !pos < Array.length toks - 1 then incr pos in
  let expect t = if peek () = t then advance () else raise Parse_error in
  let parse_term () =
    match peek () with
    | LOWER s -> advance (); Const (VId s)
    | INT n -> advance (); Const (VInt n)
    | UPPER x -> advance (); Var x
    | ANON -> advance (); Anon
    | _ -> raise Parse_error
  in
  let parse_atom () =
    match peek () with
    | LOWER name ->
      advance ();
      if peek () = LP then begin
        advance ();
        let first = parse_term () in
        let rest = ref [] in
        while peek () = COMMA do
          advance ();
          rest := parse_term () :: !rest
        done;
        expect RP;
        { pred = name; args = first :: List.rev !rest }
      end
      else { pred = name; args = [] }
    | _ -> raise Parse_error
  in
  let parse_cmp () =
    let t1 = parse_term () in
    let op =
      match peek () with
      | EQ -> advance (); Eq
      | NEQ -> advance (); Ne
      | _ -> raise Parse_error
    in
    let t2 = parse_term () in
    Cmp (t1, op, t2)
  in
  let parse_literal () =
    match peek () with
    | NOT -> advance (); Neg (parse_atom ())
    | LOWER _ when peek2 () = EQ || peek2 () = NEQ -> parse_cmp ()
    | UPPER _ | ANON | INT _ -> parse_cmp ()
    | LOWER _ -> Pos (parse_atom ())
    | _ -> raise Parse_error
  in
  let parse_clause () =
    match peek () with
    | QUERY ->
      advance ();
      let a = parse_atom () in
      expect DOT;
      Query a
    | _ ->
      let head = parse_atom () in
      begin
        match peek () with
        | DOT -> advance (); Fact head
        | IMPL ->
          advance ();
          let lits = ref [ parse_literal () ] in
          while peek () = COMMA do
            advance ();
            lits := parse_literal () :: !lits
          done;
          expect DOT;
          Rule (head, List.rev !lits)
        | _ -> raise Parse_error
      end
  in
  let clauses = ref [] in
  while peek () <> EOF do
    clauses := parse_clause () :: !clauses
  done;
  List.rev !clauses

(* ---------- static checks ---------- *)

let lit_atoms lits = List.filter_map (function Pos a | Neg a -> Some a | Cmp _ -> None) lits

let check_arity clauses =
  let tbl : (string, int) Hashtbl.t = Hashtbl.create 16 in
  let check a =
    let k = List.length a.args in
    match Hashtbl.find_opt tbl a.pred with
    | None -> Hashtbl.add tbl a.pred k
    | Some k' -> if k <> k' then raise (Static_error "arity")
  in
  List.iter
    (function
      | Fact a | Query a -> check a
      | Rule (h, lits) -> check h; List.iter check (lit_atoms lits))
    clauses

let is_anon = function Anon -> true | _ -> false
let term_vars = function Var x -> [ x ] | _ -> []
let atom_vars a = List.concat_map term_vars a.args

let check_safety clauses =
  let unsafe () = raise (Static_error "unsafe") in
  List.iter
    (function
      | Query _ -> ()
      | Fact a ->
        if List.exists (fun t -> match t with Const _ -> false | _ -> true) a.args
        then unsafe ()
      | Rule (h, lits) ->
        if List.exists is_anon h.args then unsafe ();
        let pos_vars = List.concat_map (function Pos a -> atom_vars a | _ -> []) lits in
        let need = ref (atom_vars h) in
        List.iter
          (function
            | Pos _ -> ()
            | Neg a -> need := atom_vars a @ !need
            | Cmp (t1, _, t2) ->
              if is_anon t1 || is_anon t2 then unsafe ();
              need := term_vars t1 @ term_vars t2 @ !need)
          lits;
        if List.exists (fun x -> not (List.mem x pos_vars)) !need then unsafe ())
    clauses

let build_edges clauses =
  List.concat_map
    (function
      | Rule (h, lits) ->
        List.filter_map
          (function
            | Pos a -> Some (h.pred, a.pred, false)
            | Neg a -> Some (h.pred, a.pred, true)
            | Cmp _ -> None)
          lits
      | Fact _ | Query _ -> [])
    clauses

let check_stratifiable edges =
  let succ : (string, string) Hashtbl.t = Hashtbl.create 16 in
  List.iter (fun (h, q, _) -> Hashtbl.add succ h q) edges;
  let reaches src dst =
    let seen = Hashtbl.create 16 in
    let rec dfs x =
      if x = dst then true
      else if Hashtbl.mem seen x then false
      else begin
        Hashtbl.add seen x ();
        List.exists dfs (Hashtbl.find_all succ x)
      end
    in
    dfs src
  in
  List.iter
    (fun (h, q, neg) -> if neg && reaches q h then raise (Static_error "unstratifiable"))
    edges

(* Least stratification: s(h) >= s(q) for positive edges, s(h) > s(q) for negative ones. *)
let compute_strata edges =
  let s : (string, int) Hashtbl.t = Hashtbl.create 16 in
  let get p = match Hashtbl.find_opt s p with Some v -> v | None -> 0 in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter
      (fun (h, q, neg) ->
        let need = get q + (if neg then 1 else 0) in
        if get h < need then begin
          Hashtbl.replace s h need;
          changed := true
        end)
      edges
  done;
  get

(* ---------- relations and rules ---------- *)

type rel = { set : (value list, unit) Hashtbl.t; mutable items : value list list }

let new_rel () = { set = Hashtbl.create 16; items = [] }

let rel_add r t =
  if Hashtbl.mem r.set t then false
  else begin
    Hashtbl.add r.set t ();
    r.items <- t :: r.items;
    true
  end

let get_rel model p =
  match Hashtbl.find_opt model p with
  | Some r -> r
  | None ->
    let r = new_rel () in
    Hashtbl.add model p r;
    r

type rule = {
  head : atom;
  pos : atom list;
  negs : atom list;
  cmps : (term * cmp_op * term) list;
}

let rule_of h lits =
  {
    head = h;
    pos = List.filter_map (function Pos a -> Some a | _ -> None) lits;
    negs = List.filter_map (function Neg a -> Some a | _ -> None) lits;
    cmps = List.filter_map (function Cmp (a, o, b) -> Some (a, o, b) | _ -> None) lits;
  }

let resolve env = function
  | Const v -> Some v
  | Var x -> List.assoc_opt x env
  | Anon -> None

let resolve_all env args =
  let rec go acc = function
    | [] -> Some (List.rev acc)
    | t :: ts ->
      (match resolve env t with
       | Some v -> go (v :: acc) ts
       | None -> None)
  in
  go [] args

(* Match argument terms against a stored tuple, extending the environment. *)
let rec match_args args tup env =
  match args, tup with
  | [], [] -> Some env
  | Anon :: ar, _ :: tr -> match_args ar tr env
  | Const v :: ar, x :: tr -> if v = x then match_args ar tr env else None
  | Var n :: ar, x :: tr ->
    (match List.assoc_opt n env with
     | Some y -> if y = x then match_args ar tr env else None
     | None -> match_args ar tr ((n, x) :: env))
  | _ -> None

(* Join the positive atoms left to right. The atom whose index is [dpos]
   ranges over [delta]; the others range over [model]. Fully ground atoms
   are checked by membership. *)
let rec solve model delta dpos atoms env k =
  match atoms with
  | [] -> k env
  | (j, a) :: rest ->
    let is_delta = Some j = dpos in
    let ground = if is_delta then None else resolve_all env a.args in
    (match ground with
     | Some tup ->
       (match Hashtbl.find_opt model a.pred with
        | Some r when Hashtbl.mem r.set tup -> solve model delta dpos rest env k
        | _ -> ())
     | None ->
       let src = if is_delta then delta else model in
       let items = match Hashtbl.find_opt src a.pred with Some r -> r.items | None -> [] in
       List.iter
         (fun t ->
           match match_args a.args t env with
           | Some env' -> solve model delta dpos rest env' k
           | None -> ())
         items)

let neg_holds model a env =
  match Hashtbl.find_opt model a.pred with
  | None -> true
  | Some r ->
    (match resolve_all env a.args with
     | Some tup -> not (Hashtbl.mem r.set tup)
     | None ->
       not (List.exists (fun t -> Option.is_some (match_args a.args t env)) r.items))

let cmp_holds env (t1, op, t2) =
  match resolve env t1, resolve env t2, op with
  | Some v1, Some v2, Eq -> v1 = v2
  | Some v1, Some v2, Ne -> v1 <> v2
  | _ -> false

let fire model delta dpos rule emit =
  let atoms = List.mapi (fun j a -> (j, a)) rule.pos in
  solve model delta dpos atoms [] (fun env ->
      if List.for_all (fun a -> neg_holds model a env) rule.negs
         && List.for_all (cmp_holds env) rule.cmps
      then
        match resolve_all env rule.head.args with
        | Some tup -> emit rule.head.pred tup
        | None -> ())

(* Semi-naive fixpoint for one stratum. Round 0 uses the whole model; each
   later round requires one recursive atom to match a fact new in the
   previous round. Negated atoms refer only to lower, completed strata. *)
let eval_stratum model stratum_of level rules =
  let buf = ref [] in
  let emit p t = buf := (p, t) :: !buf in
  let apply () =
    let delta : (string, rel) Hashtbl.t = Hashtbl.create 16 in
    List.iter
      (fun (p, t) ->
        if rel_add (get_rel model p) t then begin
          let d =
            match Hashtbl.find_opt delta p with
            | Some d -> d
            | None ->
              let d = new_rel () in
              Hashtbl.add delta p d;
              d
          in
          ignore (rel_add d t)
        end)
      (List.rev !buf);
    buf := [];
    delta
  in
  let no_delta : (string, rel) Hashtbl.t = Hashtbl.create 1 in
  List.iter (fun rule -> fire model no_delta None rule emit) rules;
  let delta = ref (apply ()) in
  while Hashtbl.length !delta > 0 do
    List.iter
      (fun rule ->
        List.iteri
          (fun j a -> if stratum_of a.pred = level then fire model !delta (Some j) rule emit)
          rule.pos)
      rules;
    delta := apply ()
  done

(* ---------- queries and output ---------- *)

let show_term = function
  | Const v -> show_value v
  | Var x -> x
  | Anon -> "_"

let header a =
  let args =
    match a.args with
    | [] -> ""
    | l -> "(" ^ String.concat ", " (List.map show_term l) ^ ")"
  in
  "?- " ^ a.pred ^ args ^ "."

let answer model out q =
  let line s =
    Buffer.add_string out s;
    Buffer.add_char out '\n'
  in
  line (header q);
  let rows = match Hashtbl.find_opt model q.pred with Some r -> r.items | None -> [] in
  let matches = List.filter_map (fun t -> match_args q.args t []) rows in
  let names =
    List.fold_left
      (fun acc t ->
        match t with
        | Var x when not (List.mem x acc) -> acc @ [ x ]
        | _ -> acc)
      [] q.args
  in
  if names = [] then
    line (match matches with [] -> "no" | _ -> "yes")
  else begin
    let tuples = List.map (fun env -> List.map (fun x -> List.assoc x env) names) matches in
    match List.sort_uniq compare_tuple tuples with
    | [] -> line "no"
    | sorted ->
      List.iter
        (fun tup ->
          line (String.concat ", " (List.map2 (fun x v -> x ^ " = " ^ show_value v) names tup)))
        sorted
  end

let run clauses =
  check_arity clauses;
  check_safety clauses;
  let edges = build_edges clauses in
  check_stratifiable edges;
  let stratum_of = compute_strata edges in
  let model : (string, rel) Hashtbl.t = Hashtbl.create 16 in
  let const_value = function Const v -> v | _ -> raise (Static_error "unsafe") in
  List.iter
    (function
      | Fact a -> ignore (rel_add (get_rel model a.pred) (List.map const_value a.args))
      | _ -> ())
    clauses;
  let rules =
    List.filter_map
      (function Rule (h, lits) -> Some (stratum_of h.pred, rule_of h lits) | _ -> None)
      clauses
  in
  let top = List.fold_left (fun acc (s, _) -> max acc s) 0 rules in
  for level = 0 to top do
    let here = List.filter_map (fun (s, r) -> if s = level then Some r else None) rules in
    match here with
    | [] -> ()
    | _ -> eval_stratum model stratum_of level here
  done;
  let out = Buffer.create 1024 in
  List.iter (function Query q -> answer model out q | _ -> ()) clauses;
  Buffer.contents out

let read_all ic =
  let buf = Buffer.create 65536 in
  let chunk = Bytes.create 65536 in
  let rec loop () =
    let n = input ic chunk 0 (Bytes.length chunk) in
    if n > 0 then begin
      Buffer.add_subbytes buf chunk 0 n;
      loop ()
    end
  in
  loop ();
  Buffer.contents buf

let () =
  let input = read_all stdin in
  let result =
    try Ok (run (parse (tokenize input))) with
    | Parse_error -> Error "parse"
    | Static_error c -> Error c
  in
  match result with
  | Ok out ->
    print_string out;
    exit 0
  | Error c ->
    print_string ("error: " ^ c ^ "\n");
    exit 1
