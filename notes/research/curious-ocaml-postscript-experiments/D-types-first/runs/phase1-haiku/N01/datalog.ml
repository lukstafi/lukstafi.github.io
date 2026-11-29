(* A Datalog interpreter, following SPEC.md.
   Reads a program on stdin, checks it statically, computes the stratified
   model with semi-naive evaluation, and answers the queries. *)

exception Parse_error
exception Static of string

(* ---------- values and ordering ---------- *)

type value = I of int | S of string

let compare_val a b =
  match (a, b) with
  | I x, I y -> compare (x : int) y
  | S x, S y -> compare (x : string) y
  | I _, S _ -> -1
  | S _, I _ -> 1

let compare_tuple (a : value array) (b : value array) =
  let n = min (Array.length a) (Array.length b) in
  let rec go i =
    if i = n then compare (Array.length a) (Array.length b)
    else
      let c = compare_val a.(i) b.(i) in
      if c <> 0 then c else go (i + 1)
  in
  go 0

let value_str = function I n -> string_of_int n | S s -> s

module TH = Hashtbl.Make (struct
  type t = value array

  let equal (a : value array) (b : value array) = a = b
  let hash (a : value array) = Hashtbl.hash a
end)

(* ---------- lexer ---------- *)

type tok =
  | LOWER of string
  | NOT
  | UPPER of string
  | ANON
  | INT of int
  | LP
  | RP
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
let is_idc c = is_lower c || is_upper c || is_digit c || c = '_'

let lex (s : string) : tok array =
  let n = String.length s in
  let toks = ref [] in
  let push t = toks := t :: !toks in
  let i = ref 0 in
  let peekc k = if !i + k < n then s.[!i + k] else '\000' in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do
        incr i
      done
    end
    else if is_lower c then begin
      let st = !i in
      while !i < n && is_idc s.[!i] do
        incr i
      done;
      let w = String.sub s st (!i - st) in
      push (if w = "not" then NOT else LOWER w)
    end
    else if is_upper c then begin
      let st = !i in
      while !i < n && is_idc s.[!i] do
        incr i
      done;
      push (UPPER (String.sub s st (!i - st)))
    end
    else if c = '_' then begin
      if is_idc (peekc 1) then raise Parse_error;
      incr i;
      push ANON
    end
    else if is_digit c then begin
      let st = !i in
      while !i < n && is_digit s.[!i] do
        incr i
      done;
      if !i - st > 18 then raise Parse_error;
      let v = ref 0 in
      for k = st to !i - 1 do
        v := (!v * 10) + (Char.code s.[k] - 48)
      done;
      push (INT !v)
    end
    else begin
      let c2 = peekc 1 in
      (match c with
      | '(' -> push LP
      | ')' -> push RP
      | ',' -> push COMMA
      | '.' -> push DOT
      | '=' -> push EQ
      | ':' when c2 = '-' ->
          push IMPL;
          incr i
      | '?' when c2 = '-' ->
          push QUERY;
          incr i
      | '!' when c2 = '=' ->
          push NEQ;
          incr i
      | _ -> raise Parse_error);
      incr i
    end
  done;
  push EOF;
  Array.of_list (List.rev !toks)

(* ---------- parser ---------- *)

type aterm = Const of value | Var of string | Anon
type atom = { pred : string; args : aterm array }
type lit = Pos of atom | Neg of atom | Eq of aterm * aterm | Neq of aterm * aterm
type clause = Fact of atom | Rule of atom * lit list | Query of atom

let parse (toks : tok array) : clause list =
  let pos = ref 0 in
  let peek () = toks.(!pos) in
  let peek2 () = if !pos + 1 < Array.length toks then toks.(!pos + 1) else EOF in
  let adv () = incr pos in
  let expect t = if peek () = t then adv () else raise Parse_error in
  let parse_term () =
    match peek () with
    | LOWER s ->
        adv ();
        Const (S s)
    | INT n ->
        adv ();
        Const (I n)
    | UPPER s ->
        adv ();
        Var s
    | ANON ->
        adv ();
        Anon
    | _ -> raise Parse_error
  in
  let parse_atom () =
    match peek () with
    | LOWER s ->
        adv ();
        if peek () = LP then begin
          adv ();
          let first = parse_term () in
          let rest = ref [] in
          while peek () = COMMA do
            adv ();
            rest := parse_term () :: !rest
          done;
          expect RP;
          { pred = s; args = Array.of_list (first :: List.rev !rest) }
        end
        else { pred = s; args = [||] }
    | _ -> raise Parse_error
  in
  let parse_cmp_op () =
    match peek () with
    | EQ ->
        adv ();
        true
    | NEQ ->
        adv ();
        false
    | _ -> raise Parse_error
  in
  let parse_comparison () =
    let t1 = parse_term () in
    let eq = parse_cmp_op () in
    let t2 = parse_term () in
    if eq then Eq (t1, t2) else Neq (t1, t2)
  in
  let parse_literal () =
    match peek () with
    | NOT ->
        adv ();
        Neg (parse_atom ())
    | LOWER _ when peek2 () = EQ || peek2 () = NEQ -> parse_comparison ()
    | LOWER _ -> Pos (parse_atom ())
    | INT _ | UPPER _ | ANON -> parse_comparison ()
    | _ -> raise Parse_error
  in
  let parse_clause () =
    match peek () with
    | QUERY ->
        adv ();
        let a = parse_atom () in
        expect DOT;
        Query a
    | _ -> (
        let h = parse_atom () in
        match peek () with
        | DOT ->
            adv ();
            Fact h
        | IMPL ->
            adv ();
            let lits = ref [ parse_literal () ] in
            while peek () = COMMA do
              adv ();
              lits := parse_literal () :: !lits
            done;
            expect DOT;
            Rule (h, List.rev !lits)
        | _ -> raise Parse_error)
  in
  let clauses = ref [] in
  while peek () <> EOF do
    clauses := parse_clause () :: !clauses
  done;
  List.rev !clauses

(* ---------- static checks ---------- *)

let atoms_of = function
  | Fact a | Query a -> [ a ]
  | Rule (h, body) -> h :: List.filter_map (function Pos a | Neg a -> Some a | _ -> None) body

let check_arity clauses =
  let ar = Hashtbl.create 32 in
  let check (a : atom) =
    let n = Array.length a.args in
    match Hashtbl.find_opt ar a.pred with
    | None -> Hashtbl.replace ar a.pred n
    | Some m -> if m <> n then raise (Static "arity")
  in
  List.iter (fun c -> List.iter check (atoms_of c)) clauses

let check_unsafe clauses =
  let unsafe () = raise (Static "unsafe") in
  List.iter
    (function
      | Fact a -> Array.iter (function Const _ -> () | _ -> unsafe ()) a.args
      | Query _ -> ()
      | Rule (h, body) ->
          Array.iter (function Anon -> unsafe () | _ -> ()) h.args;
          let posvars = Hashtbl.create 8 in
          List.iter
            (function
              | Pos a ->
                  Array.iter
                    (function Var x -> Hashtbl.replace posvars x () | _ -> ())
                    a.args
              | _ -> ())
            body;
          let need_bound t =
            match t with Var x -> if not (Hashtbl.mem posvars x) then unsafe () | _ -> ()
          in
          Array.iter need_bound h.args;
          List.iter
            (function
              | Pos _ -> ()
              | Neg a -> Array.iter need_bound a.args
              | Eq (t1, t2) | Neq (t1, t2) ->
                  List.iter
                    (fun t ->
                      (match t with Anon -> unsafe () | _ -> ());
                      need_bound t)
                    [ t1; t2 ])
            body)
    clauses

(* Edges (head, body predicate, negative?) of the dependency graph. *)
let edges_of clauses =
  List.concat_map
    (function
      | Rule (h, body) ->
          List.filter_map
            (function
              | Pos a -> Some (h.pred, a.pred, false)
              | Neg a -> Some (h.pred, a.pred, true)
              | _ -> None)
            body
      | _ -> [])
    clauses

(* Returns the stratum of every predicate with an edge; raises Static
   "unstratifiable" when a negative edge lies on a cycle. *)
let stratify clauses =
  let edges = edges_of clauses in
  let adj = Hashtbl.create 32 in
  List.iter
    (fun (h, q, _) ->
      let prev = Option.value ~default:[] (Hashtbl.find_opt adj h) in
      Hashtbl.replace adj h (q :: prev))
    edges;
  let succ x = Option.value ~default:[] (Hashtbl.find_opt adj x) in
  let reaches src dst =
    let seen = Hashtbl.create 32 in
    let rec go = function
      | [] -> false
      | x :: rest ->
          if x = dst then true
          else if Hashtbl.mem seen x then go rest
          else begin
            Hashtbl.replace seen x ();
            go (succ x @ rest)
          end
    in
    go [ src ]
  in
  List.iter
    (fun (h, q, neg) -> if neg && reaches q h then raise (Static "unstratifiable"))
    edges;
  let s = Hashtbl.create 32 in
  let get p = Option.value ~default:0 (Hashtbl.find_opt s p) in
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
  s

(* ---------- compiled rules ---------- *)

type cterm = TC of value | TV of int | TA

type catom = { pr : string; ts : cterm array; fk : string; dk : string }

type crule = {
  head : catom;
  pos : catom array;
  negs : catom list;
  cmps : (bool * cterm * cterm) list;  (* true for =, false for != *)
  nvars : int;
}

let compile_rule (h : atom) (body : lit list) : crule =
  let vm = Hashtbl.create 8 in
  let idx x =
    match Hashtbl.find_opt vm x with
    | Some i -> i
    | None ->
        let i = Hashtbl.length vm in
        Hashtbl.add vm x i;
        i
  in
  let ct = function Const v -> TC v | Var x -> TV (idx x) | Anon -> TA in
  let ca (a : atom) =
    { pr = a.pred; ts = Array.map ct a.args; fk = "F:" ^ a.pred; dk = "D:" ^ a.pred }
  in
  let head = ca h in
  let pos = ref [] and negs = ref [] and cmps = ref [] in
  List.iter
    (function
      | Pos a -> pos := ca a :: !pos
      | Neg a -> negs := ca a :: !negs
      | Eq (t1, t2) ->
          let c1 = ct t1 in
          let c2 = ct t2 in
          cmps := (true, c1, c2) :: !cmps
      | Neq (t1, t2) ->
          let c1 = ct t1 in
          let c2 = ct t2 in
          cmps := (false, c1, c2) :: !cmps)
    body;
  {
    head;
    pos = Array.of_list (List.rev !pos);
    negs = List.rev !negs;
    cmps = List.rev !cmps;
    nvars = Hashtbl.length vm;
  }

(* ---------- database and indexes ---------- *)

let db : (string, unit TH.t) Hashtbl.t = Hashtbl.create 64

let rel_of p =
  match Hashtbl.find_opt db p with
  | Some r -> r
  | None ->
      let r = TH.create 16 in
      Hashtbl.replace db p r;
      r

let all_tuples p () = TH.fold (fun t () acc -> t :: acc) (rel_of p) []

(* Indexes on a set of argument positions, valid for one round only. *)
let idx_cache : (string * int array, value array list TH.t) Hashtbl.t = Hashtbl.create 64

let get_index skey (tuples : unit -> value array list) (positions : int array) =
  let k = (skey, positions) in
  match Hashtbl.find_opt idx_cache k with
  | Some ix -> ix
  | None ->
      let ix = TH.create 64 in
      List.iter
        (fun t ->
          let key = Array.map (fun p -> t.(p)) positions in
          let prev = match TH.find_opt ix key with Some l -> l | None -> [] in
          TH.replace ix key (t :: prev))
        (tuples ());
      Hashtbl.replace idx_cache k ix;
      ix

let candidates skey (tuples : unit -> value array list) (positions : int array) key =
  if Array.length positions = 0 then tuples ()
  else
    let ix = get_index skey tuples positions in
    match TH.find_opt ix key with Some l -> l | None -> []

(* Argument positions bound by constants or by the current assignment. *)
let bound_of (at : catom) (env : value option array) =
  let pos = ref [] and key = ref [] in
  for p = Array.length at.ts - 1 downto 0 do
    match at.ts.(p) with
    | TC v ->
        pos := p :: !pos;
        key := v :: !key
    | TV x -> (
        match env.(x) with
        | Some v ->
            pos := p :: !pos;
            key := v :: !key
        | None -> ())
    | TA -> ()
  done;
  (Array.of_list !pos, Array.of_list !key)

(* Fire a rule. If dj >= 0, the dj-th positive atom ranges over dl (the
   delta of its predicate); other atoms range over the full relations. *)
let fire (r : crule) (dj : int) (dl : value array list) (emit : string -> value array -> unit) =
  let env : value option array = Array.make r.nvars None in
  let npos = Array.length r.pos in
  let term_val = function
    | TC v -> v
    | TV x -> ( match env.(x) with Some v -> v | None -> failwith "unbound variable")
    | TA -> failwith "anonymous variable in value position"
  in
  let neg_holds (at : catom) =
    let positions, key = bound_of at env in
    if Array.length positions = 0 then TH.length (rel_of at.pr) > 0
    else
      match candidates at.fk (all_tuples at.pr) positions key with
      | [] -> false
      | _ -> true
  in
  let cmp_ok (is_eq, t1, t2) = term_val t1 = term_val t2 = is_eq in
  let rec join i =
    if i = npos then begin
      if List.for_all (fun at -> not (neg_holds at)) r.negs && List.for_all cmp_ok r.cmps
      then emit r.head.pr (Array.map term_val r.head.ts)
    end
    else begin
      let at = r.pos.(i) in
      let positions, key = bound_of at env in
      let cands =
        if i = dj then candidates at.dk (fun () -> dl) positions key
        else candidates at.fk (all_tuples at.pr) positions key
      in
      let n = Array.length at.ts in
      List.iter
        (fun t ->
          let undo = ref [] in
          let ok = ref true in
          let p = ref 0 in
          while !ok && !p < n do
            (match at.ts.(!p) with
            | TC v -> if v <> t.(!p) then ok := false
            | TA -> ()
            | TV x -> (
                match env.(x) with
                | Some v -> if v <> t.(!p) then ok := false
                | None ->
                    env.(x) <- Some t.(!p);
                    undo := x :: !undo));
            incr p
          done;
          if !ok then join (i + 1);
          List.iter (fun x -> env.(x) <- None) !undo)
        cands
    end
  in
  join 0

(* Insert pending facts; return the genuinely new ones, grouped by predicate. *)
let merge pending =
  let nd : (string, value array list) Hashtbl.t = Hashtbl.create 16 in
  List.iter
    (fun (p, t) ->
      let r = rel_of p in
      if not (TH.mem r t) then begin
        TH.replace r t ();
        let prev = Option.value ~default:[] (Hashtbl.find_opt nd p) in
        Hashtbl.replace nd p (t :: prev)
      end)
    pending;
  nd

(* Semi-naive evaluation, stratum by stratum. *)
let evaluate (by_stratum : crule list array) =
  Array.iter
    (fun rules ->
      Hashtbl.reset idx_cache;
      let pending = ref [] in
      let emit p t = pending := (p, t) :: !pending in
      List.iter (fun r -> fire r (-1) [] emit) rules;
      let delta = ref (merge !pending) in
      while Hashtbl.length !delta > 0 do
        Hashtbl.reset idx_cache;
        pending := [];
        List.iter
          (fun r ->
            Array.iteri
              (fun j (at : catom) ->
                match Hashtbl.find_opt !delta at.pr with
                | Some dl -> fire r j dl emit
                | None -> ())
              r.pos)
          rules;
        delta := merge !pending
      done)
    by_stratum

(* ---------- queries ---------- *)

let answer (at : atom) : string list =
  let names = ref [] in
  Array.iter
    (function
      | Var x -> if not (List.mem x !names) then names := !names @ [ x ]
      | _ -> ())
    at.args;
  let names = Array.of_list !names in
  let m = Array.length names in
  let index_of x =
    let rec f i = if names.(i) = x then i else f (i + 1) in
    f 0
  in
  let n = Array.length at.args in
  let term_str = function Const v -> value_str v | Var x -> x | Anon -> "_" in
  let header =
    "?- " ^ at.pred
    ^ (if n = 0 then ""
       else "(" ^ String.concat ", " (Array.to_list (Array.map term_str at.args)) ^ ")")
    ^ "."
  in
  let rel = match Hashtbl.find_opt db at.pred with Some r -> r | None -> TH.create 1 in
  let found = ref false in
  let results = ref [] in
  TH.iter
    (fun t () ->
      let env : value option array = Array.make m None in
      let ok = ref true in
      for p = 0 to n - 1 do
        if !ok then begin
          match at.args.(p) with
          | Const v -> if v <> t.(p) then ok := false
          | Anon -> ()
          | Var x -> (
              let xi = index_of x in
              match env.(xi) with
              | Some v -> if v <> t.(p) then ok := false
              | None -> env.(xi) <- Some t.(p))
        end
      done;
      if !ok then
        if m = 0 then found := true
        else
          results :=
            Array.map (function Some v -> v | None -> failwith "unbound") env :: !results)
    rel;
  let body =
    if m = 0 then [ (if !found then "yes" else "no") ]
    else
      match List.sort_uniq compare_tuple !results with
      | [] -> [ "no" ]
      | l ->
          List.map
            (fun t ->
              String.concat ", "
                (List.mapi (fun i v -> names.(i) ^ " = " ^ value_str v) (Array.to_list t)))
            l
  in
  header :: body

(* ---------- main ---------- *)

let read_all () =
  let buf = Buffer.create 65536 in
  let chunk = Bytes.create 65536 in
  let rec loop () =
    let n = input stdin chunk 0 65536 in
    if n > 0 then begin
      Buffer.add_subbytes buf chunk 0 n;
      loop ()
    end
  in
  loop ();
  Buffer.contents buf

let () =
  set_binary_mode_in stdin true;
  let src = read_all () in
  let checked =
    try
      let clauses = try parse (lex src) with Parse_error -> raise (Static "parse") in
      check_arity clauses;
      check_unsafe clauses;
      let strata = stratify clauses in
      Ok (clauses, strata)
    with Static cat -> Error cat
  in
  match checked with
  | Error cat ->
      print_string ("error: " ^ cat ^ "\n");
      exit 1
  | Ok (clauses, strata) ->
      List.iter
        (function
          | Fact a ->
              let tup = Array.map (function Const v -> v | _ -> failwith "fact") a.args in
              TH.replace (rel_of a.pred) tup ()
          | _ -> ())
        clauses;
      let k = Hashtbl.fold (fun _ v acc -> max v acc) strata 0 in
      let by = Array.make (k + 1) [] in
      List.iter
        (function
          | Rule (h, body) ->
              let r = compile_rule h body in
              let st = Option.value ~default:0 (Hashtbl.find_opt strata h.pred) in
              by.(st) <- r :: by.(st)
          | _ -> ())
        clauses;
      let by = Array.map List.rev by in
      evaluate by;
      let out = Buffer.create 1024 in
      List.iter
        (function
          | Query a ->
              List.iter
                (fun l ->
                  Buffer.add_string out l;
                  Buffer.add_char out '\n')
                (answer a)
          | _ -> ())
        clauses;
      print_string (Buffer.contents out);
      exit 0
