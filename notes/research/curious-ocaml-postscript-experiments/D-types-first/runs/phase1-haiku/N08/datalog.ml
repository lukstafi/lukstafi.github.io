(* A Datalog interpreter: reads one program on standard input, checks it
   for static errors, computes its model and answers its queries.
   See SPEC.md. *)

exception Parse_error
exception Static_error of string

type value = Id of string | Int of int

type term = Const of value | Var of string | Anon

type cmp_op = Eq | Neq

type atom = { pred : string; args : term list }

type literal = Pos of atom | Neg of atom | Cmp of term * cmp_op * term

type clause = Fact of atom | Rule of atom * literal list | Query of atom

(* ---------- lexical analysis ---------- *)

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
  | IMPL
  | QUERY
  | EQ
  | NEQ
  | EOF

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_ident c = is_lower c || is_upper c || is_digit c || c = '_'

let tokenize (s : string) : token array =
  let n = String.length s in
  let toks = ref [] in
  let push t = toks := t :: !toks in
  let i = ref 0 in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end
    else if is_lower c || is_upper c then begin
      let start = !i in
      while !i < n && is_ident s.[!i] do incr i done;
      let w = String.sub s start (!i - start) in
      if is_upper c then push (UPPER w)
      else if w = "not" then push NOT
      else push (LOWER w)
    end
    else if c = '_' then begin
      if !i + 1 < n && is_ident s.[!i + 1] then raise Parse_error;
      incr i;
      push ANON
    end
    else if is_digit c then begin
      let start = !i in
      while !i < n && is_digit s.[!i] do incr i done;
      if !i - start > 18 then raise Parse_error;
      let v = ref 0 in
      for k = start to !i - 1 do
        v := (!v * 10) + (Char.code s.[k] - Char.code '0')
      done;
      push (INT !v)
    end
    else begin
      let next = if !i + 1 < n then s.[!i + 1] else '\000' in
      (match c with
       | '(' -> push LPAREN
       | ')' -> push RPAREN
       | ',' -> push COMMA
       | '.' -> push DOT
       | '=' -> push EQ
       | ':' when next = '-' -> push IMPL; incr i
       | '?' when next = '-' -> push QUERY; incr i
       | '!' when next = '=' -> push NEQ; incr i
       | _ -> raise Parse_error);
      incr i
    end
  done;
  Array.of_list (List.rev (EOF :: !toks))

(* ---------- parser ---------- *)

let parse_program (toks : token array) : clause list =
  let n = Array.length toks in
  let pos = ref 0 in
  let peek () = toks.(!pos) in
  let peek2 () = if !pos + 1 < n then toks.(!pos + 1) else EOF in
  let advance () = if !pos < n - 1 then incr pos in
  let parse_term () =
    match peek () with
    | LOWER s -> advance (); Const (Id s)
    | INT v -> advance (); Const (Int v)
    | UPPER s -> advance (); Var s
    | ANON -> advance (); Anon
    | _ -> raise Parse_error
  in
  let parse_atom () =
    match peek () with
    | LOWER s ->
      advance ();
      if peek () = LPAREN then begin
        advance ();
        let first = parse_term () in
        let rec more acc =
          match peek () with
          | COMMA -> advance (); let t = parse_term () in more (t :: acc)
          | RPAREN -> advance (); List.rev acc
          | _ -> raise Parse_error
        in
        { pred = s; args = more [ first ] }
      end
      else { pred = s; args = [] }
    | _ -> raise Parse_error
  in
  let parse_cmp () =
    let t1 = parse_term () in
    let op = match peek () with EQ -> Eq | NEQ -> Neq | _ -> raise Parse_error in
    advance ();
    let t2 = parse_term () in
    Cmp (t1, op, t2)
  in
  let parse_literal () =
    match peek () with
    | NOT -> advance (); Neg (parse_atom ())
    | LOWER _ when peek2 () = EQ || peek2 () = NEQ -> parse_cmp ()
    | LOWER _ -> Pos (parse_atom ())
    | UPPER _ | ANON | INT _ -> parse_cmp ()
    | _ -> raise Parse_error
  in
  let expect_dot () = if peek () = DOT then advance () else raise Parse_error in
  let rec body acc =
    let l = parse_literal () in
    match peek () with
    | COMMA -> advance (); body (l :: acc)
    | DOT -> advance (); List.rev (l :: acc)
    | _ -> raise Parse_error
  in
  let parse_clause () =
    match peek () with
    | QUERY ->
      advance ();
      let a = parse_atom () in
      expect_dot ();
      Query a
    | _ ->
      let h = parse_atom () in
      (match peek () with
       | DOT -> advance (); Fact h
       | IMPL -> advance (); Rule (h, body [])
       | _ -> raise Parse_error)
  in
  let clauses = ref [] in
  while peek () <> EOF do
    clauses := parse_clause () :: !clauses
  done;
  List.rev !clauses

(* ---------- static checks ---------- *)

let term_vars (ts : term list) : string list =
  List.filter_map (function Var x -> Some x | _ -> None) ts

let has_var_or_anon (ts : term list) : bool =
  List.exists (function Const _ -> false | _ -> true) ts

let check_arity (clauses : clause list) : unit =
  let tbl = Hashtbl.create 16 in
  let check a =
    let k = List.length a.args in
    match Hashtbl.find_opt tbl a.pred with
    | None -> Hashtbl.replace tbl a.pred k
    | Some k' -> if k <> k' then raise (Static_error "arity")
  in
  List.iter
    (function
      | Fact a | Query a -> check a
      | Rule (h, body) ->
        check h;
        List.iter (function Pos a | Neg a -> check a | Cmp _ -> ()) body)
    clauses

let check_unsafe (clauses : clause list) : unit =
  let unsafe () = raise (Static_error "unsafe") in
  List.iter
    (function
      | Query _ -> ()
      | Fact a -> if has_var_or_anon a.args then unsafe ()
      | Rule (h, body) ->
        if List.mem Anon h.args then unsafe ();
        let pos_vars = Hashtbl.create 8 in
        List.iter
          (function
            | Pos a -> List.iter (fun x -> Hashtbl.replace pos_vars x ()) (term_vars a.args)
            | Neg _ | Cmp _ -> ())
          body;
        let bound x = if not (Hashtbl.mem pos_vars x) then unsafe () in
        List.iter bound (term_vars h.args);
        List.iter
          (function
            | Pos _ -> ()
            | Neg a -> List.iter bound (term_vars a.args)
            | Cmp (t1, _, t2) ->
              if List.mem Anon [ t1; t2 ] then unsafe ();
              List.iter bound (term_vars [ t1; t2 ]))
          body)
    clauses

(* Strata by relaxation from zero. A stratifiable program has a least
   stratification with all values below the number of predicates, so a value
   reaching that bound means a negative edge lies on a cycle. *)
let stratify (np : int) (pid : string -> int) (clauses : clause list) : int array =
  let edges = ref [] in
  List.iter
    (function
      | Rule (h, body) ->
        List.iter
          (function
            | Pos a -> edges := (pid h.pred, pid a.pred, false) :: !edges
            | Neg a -> edges := (pid h.pred, pid a.pred, true) :: !edges
            | Cmp _ -> ())
          body
      | Fact _ | Query _ -> ())
    clauses;
  let s = Array.make np 0 in
  let rec loop () =
    let changed = ref false in
    List.iter
      (fun (h, q, neg) ->
        let need = if neg then s.(q) + 1 else s.(q) in
        if s.(h) < need then begin
          if need >= np then raise (Static_error "unstratifiable");
          s.(h) <- need;
          changed := true
        end)
      !edges;
    if !changed then loop ()
  in
  loop ();
  s

(* ---------- values and tuples ---------- *)

let value_compare (a : value) (b : value) : int =
  match (a, b) with
  | Int x, Int y -> compare x y
  | Int _, Id _ -> -1
  | Id _, Int _ -> 1
  | Id x, Id y -> compare x y

type tuple = value array

let tuple_compare (a : tuple) (b : tuple) : int =
  let n = Array.length a in
  let rec go i =
    if i = n then 0
    else
      let c = value_compare a.(i) b.(i) in
      if c <> 0 then c else go (i + 1)
  in
  go 0

let show_value = function Id s -> s | Int n -> string_of_int n

(* ---------- compiled rules and queries ---------- *)

type cterm = CConst of value | CVar of int | CAny

type catom = { p : int; cargs : cterm array }

type clit = CNeg of catom | CCmp of cterm * cmp_op * cterm

type crule = {
  head : catom;
  pos : catom array;  (* positive body atoms, in order *)
  rest : clit array;  (* negated atoms and comparisons *)
  nv : int;           (* number of named variables *)
  hs : int;           (* stratum of the head predicate *)
}

type vtab = { vtbl : (string, int) Hashtbl.t; mutable vnames : string list }

let new_vt () = { vtbl = Hashtbl.create 8; vnames = [] }

let vidx (vt : vtab) (x : string) : int =
  match Hashtbl.find_opt vt.vtbl x with
  | Some i -> i
  | None ->
    let i = Hashtbl.length vt.vtbl in
    Hashtbl.add vt.vtbl x i;
    vt.vnames <- x :: vt.vnames;
    i

let cterm (vt : vtab) (t : term) : cterm =
  match t with
  | Const v -> CConst v
  | Var x -> CVar (vidx vt x)
  | Anon -> CAny

(* Left-to-right, so that variables are numbered by first occurrence. *)
let compile_args (vt : vtab) (ts : term list) : cterm array =
  Array.of_list (List.rev (List.fold_left (fun acc t -> cterm vt t :: acc) [] ts))

let catom_of (vt : vtab) (pid : string -> int) (a : atom) : catom =
  { p = pid a.pred; cargs = compile_args vt a.args }

let compile_rule (pid : string -> int) (strata : int array) (h : atom) (body : literal list) : crule =
  let vt = new_vt () in
  let head = catom_of vt pid h in
  let pos = ref [] and rest = ref [] in
  List.iter
    (function
      | Pos a -> pos := catom_of vt pid a :: !pos
      | Neg a -> rest := CNeg (catom_of vt pid a) :: !rest
      | Cmp (t1, op, t2) ->
        let c1 = cterm vt t1 in
        let c2 = cterm vt t2 in
        rest := CCmp (c1, op, c2) :: !rest)
    body;
  { head;
    pos = Array.of_list (List.rev !pos);
    rest = Array.of_list (List.rev !rest);
    nv = Hashtbl.length vt.vtbl;
    hs = strata.(head.p) }

(* ---------- relations ---------- *)

type rel = {
  mutable items : tuple list;
  mem : (tuple, unit) Hashtbl.t;
  mutable idx : (int list * (tuple, tuple list) Hashtbl.t) list;
      (* indexes on sets of positions; cleared whenever the relation grows *)
}

let new_rel () = { items = []; mem = Hashtbl.create 16; idx = [] }

let is_empty (r : rel) : bool = match r.items with [] -> true | _ -> false

let add_rel (r : rel) (tu : tuple) : bool =
  if Hashtbl.mem r.mem tu then false
  else begin
    Hashtbl.add r.mem tu ();
    r.items <- tu :: r.items;
    r.idx <- [];
    true
  end

let get_index (r : rel) (ps : int list) : (tuple, tuple list) Hashtbl.t =
  match List.assoc_opt ps r.idx with
  | Some t -> t
  | None ->
    let t = Hashtbl.create 64 in
    List.iter
      (fun tu ->
        let key = Array.of_list (List.map (fun p -> tu.(p)) ps) in
        let prev = match Hashtbl.find_opt t key with Some l -> l | None -> [] in
        Hashtbl.replace t key (tu :: prev))
      r.items;
    r.idx <- (ps, t) :: r.idx;
    t

let var_val (env : value option array) (x : int) : value =
  match env.(x) with Some v -> v | None -> failwith "unbound variable"

let term_val (t : cterm) (env : value option array) : value =
  match t with
  | CConst v -> v
  | CVar x -> var_val env x
  | CAny -> failwith "anonymous term in comparison"

(* The positions of an atom whose values are known, with those values. *)
let bound_list (a : catom) (env : value option array) : (int * value) list =
  let acc = ref [] in
  for i = Array.length a.cargs - 1 downto 0 do
    (match a.cargs.(i) with
     | CConst v -> acc := (i, v) :: !acc
     | CVar x -> (match env.(x) with Some v -> acc := (i, v) :: !acc | None -> ())
     | CAny -> ())
  done;
  !acc

(* Enumerate the facts matching the atom under env; for each, bind the new
   variables, call k, and unbind them. *)
let match_atom (a : catom) (r : rel) (env : value option array) (k : unit -> unit) : unit =
  let n = Array.length a.cargs in
  let bound = bound_list a env in
  let cands =
    match bound with
    | [] -> r.items
    | _ ->
      let ps = List.map fst bound in
      let key = Array.of_list (List.map snd bound) in
      (match Hashtbl.find_opt (get_index r ps) key with Some l -> l | None -> [])
  in
  List.iter
    (fun tu ->
      let trail = ref [] in
      let ok = ref true in
      for i = 0 to n - 1 do
        if !ok then
          (match a.cargs.(i) with
           | CConst v -> if v <> tu.(i) then ok := false
           | CAny -> ()
           | CVar x ->
             (match env.(x) with
              | Some v -> if v <> tu.(i) then ok := false
              | None ->
                env.(x) <- Some tu.(i);
                trail := x :: !trail))
      done;
      if !ok then k ();
      List.iter (fun x -> env.(x) <- None) !trail)
    cands

(* Whether some fact of r matches the negated atom under env; positions
   holding _ are wildcards. *)
let exists_match (a : catom) (env : value option array) (r : rel) : bool =
  match bound_list a env with
  | [] -> not (is_empty r)
  | bound ->
    let ps = List.map fst bound in
    let key = Array.of_list (List.map snd bound) in
    Hashtbl.mem (get_index r ps) key

let rest_ok (rels : rel array) (r : crule) (env : value option array) : bool =
  Array.for_all
    (function
      | CNeg a -> not (exists_match a env rels.(a.p))
      | CCmp (t1, op, t2) ->
        let v1 = term_val t1 env in
        let v2 = term_val t2 env in
        (match op with Eq -> v1 = v2 | Neq -> v1 <> v2))
    r.rest

(* Fire the rule. rel_for j gives the relation read by the j-th positive
   atom; each derived fact is passed to emit. Negations and comparisons are
   tested against rels, which is never changed during a round. *)
let eval_rule (rels : rel array) (r : crule) (rel_for : int -> rel)
    (emit : int -> tuple -> unit) : unit =
  let env = Array.make r.nv None in
  let npos = Array.length r.pos in
  let rec join i =
    if i = npos then begin
      if rest_ok rels r env then begin
        let tu =
          Array.map
            (fun ct ->
              match ct with
              | CConst v -> v
              | CVar x -> var_val env x
              | CAny -> failwith "anonymous term in head")
            r.head.cargs
        in
        emit r.head.p tu
      end
    end
    else match_atom r.pos.(i) (rel_for i) env (fun () -> join (i + 1))
  in
  join 0

(* Add pending facts to rels; return the new facts as a delta, and whether
   there were any. *)
let merge (rels : rel array) (pending : (int * tuple) list) : rel array * bool =
  let delta = Array.init (Array.length rels) (fun _ -> new_rel ()) in
  let any = ref false in
  List.iter
    (fun (p, tu) ->
      if add_rel rels.(p) tu then begin
        ignore (add_rel delta.(p) tu);
        any := true
      end)
    pending;
  (delta, !any)

(* ---------- queries ---------- *)

let show_term = function Const v -> show_value v | Var x -> x | Anon -> "_"

let header (a : atom) : string =
  match a.args with
  | [] -> a.pred ^ "."
  | args -> a.pred ^ "(" ^ String.concat ", " (List.map show_term args) ^ ")."

(* The projection of tu on the query's named variables, if tu matches. *)
let query_match (args : cterm array) (m : int) (tu : tuple) : tuple option =
  let env = Array.make m None in
  let ok = ref true in
  Array.iteri
    (fun i ct ->
      if !ok then
        (match ct with
         | CConst v -> if v <> tu.(i) then ok := false
         | CAny -> ()
         | CVar x ->
           (match env.(x) with
            | None -> env.(x) <- Some tu.(i)
            | Some v -> if v <> tu.(i) then ok := false)))
    args;
  if !ok then Some (Array.map (function Some v -> v | None -> failwith "unbound") env)
  else None

let answer (pid : string -> int) (rels : rel array) (a : atom) : string =
  let vt = new_vt () in
  let qargs = compile_args vt a.args in
  let m = Hashtbl.length vt.vtbl in
  let names = Array.of_list (List.rev vt.vnames) in
  let head = "?- " ^ header a ^ "\n" in
  let matches = List.filter_map (fun tu -> query_match qargs m tu) rels.(pid a.pred).items in
  if m = 0 then head ^ (match matches with [] -> "no\n" | _ -> "yes\n")
  else
    match List.sort_uniq tuple_compare matches with
    | [] -> head ^ "no\n"
    | rows ->
      let line row =
        String.concat ", "
          (List.mapi (fun k v -> names.(k) ^ " = " ^ show_value v) (Array.to_list row))
        ^ "\n"
      in
      head ^ String.concat "" (List.map line rows)

(* ---------- driver ---------- *)

let run (input : string) : string =
  let clauses = parse_program (tokenize input) in
  check_arity clauses;
  check_unsafe clauses;
  let tbl = Hashtbl.create 16 in
  let add name = if not (Hashtbl.mem tbl name) then Hashtbl.add tbl name (Hashtbl.length tbl) in
  List.iter
    (function
      | Fact a | Query a -> add a.pred
      | Rule (h, body) ->
        add h.pred;
        List.iter (function Pos a | Neg a -> add a.pred | Cmp _ -> ()) body)
    clauses;
  let np = Hashtbl.length tbl in
  let pid name = Hashtbl.find tbl name in
  let strata = stratify np pid clauses in
  let maxs = Array.fold_left max 0 strata in
  let rules =
    List.filter_map
      (function Rule (h, body) -> Some (compile_rule pid strata h body) | _ -> None)
      clauses
  in
  let by = Array.make (maxs + 1) [] in
  List.iter (fun r -> by.(r.hs) <- r :: by.(r.hs)) rules;
  let rels = Array.init np (fun _ -> new_rel ()) in
  List.iter
    (function
      | Fact a ->
        let tu =
          Array.of_list
            (List.map (function Const v -> v | _ -> failwith "fact variable") a.args)
        in
        ignore (add_rel rels.(pid a.pred) tu)
      | _ -> ())
    clauses;
  (* Semi-naive evaluation, stratum by stratum. *)
  for i = 0 to maxs do
    let rules_i = by.(i) in
    let pending = ref [] in
    List.iter
      (fun r ->
        eval_rule rels r
          (fun j -> rels.(r.pos.(j).p))
          (fun p tu -> pending := (p, tu) :: !pending))
      rules_i;
    let rec fix (delta, any) =
      if any then begin
        let pend = ref [] in
        List.iter
          (fun r ->
            Array.iteri
              (fun jd (a : catom) ->
                if strata.(a.p) = i && not (is_empty delta.(a.p)) then
                  eval_rule rels r
                    (fun j -> if j = jd then delta.(a.p) else rels.(r.pos.(j).p))
                    (fun p tu -> pend := (p, tu) :: !pend))
              r.pos)
          rules_i;
        fix (merge rels !pend)
      end
    in
    fix (merge rels !pending)
  done;
  let out = Buffer.create 256 in
  List.iter
    (function
      | Query a -> Buffer.add_string out (answer pid rels a)
      | _ -> ())
    clauses;
  Buffer.contents out

let read_all (ic : in_channel) : string =
  let buf = Buffer.create 65536 in
  let chunk = Bytes.create 65536 in
  let rec go () =
    let k = input ic chunk 0 (Bytes.length chunk) in
    if k > 0 then begin
      Buffer.add_subbytes buf chunk 0 k;
      go ()
    end
  in
  go ();
  Buffer.contents buf

let () =
  set_binary_mode_in stdin true;
  let input = read_all stdin in
  match (try Ok (run input) with Parse_error -> Error "parse" | Static_error c -> Error c) with
  | Ok out ->
    print_string out;
    exit 0
  | Error c ->
    print_string ("error: " ^ c ^ "\n");
    exit 1
