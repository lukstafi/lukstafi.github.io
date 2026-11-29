(* A Datalog interpreter, following SPEC.md. *)

exception Parse_error
exception Static_error of string

(* ---------- terms, atoms, clauses ---------- *)

type value = Int of int | Id of string

type term = Const of value | Var of string | Anon

type atom = { pred : string; args : term list }

type literal =
  | Pos of atom
  | Neg of atom
  | Eq of term * term
  | Neq of term * term

type clause =
  | Fact of atom
  | Rule of atom * literal list
  | Query of atom

let compare_value a b =
  match a, b with
  | Int x, Int y -> compare x y
  | Int _, Id _ -> -1
  | Id _, Int _ -> 1
  | Id x, Id y -> String.compare x y

let rec compare_tuple a b =
  match a, b with
  | [], [] -> 0
  | [], _ -> -1
  | _, [] -> 1
  | x :: xs, y :: ys ->
    let c = compare_value x y in
    if c <> 0 then c else compare_tuple xs ys

let string_of_value = function Int n -> string_of_int n | Id s -> s

(* ---------- lexer ---------- *)

type token =
  | LOWER of string
  | KNOT
  | UPPER of string
  | ANON
  | INT of int
  | LP | RP | COMMA | DOT | NECK | QUERY | EQT | NEQT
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
  let nxt k = if !i + k < n then Some s.[!i + k] else None in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end
    else if is_lower c || is_upper c then begin
      let start = !i in
      while !i < n && is_word s.[!i] do incr i done;
      let w = String.sub s start (!i - start) in
      if is_lower c then (if w = "not" then push KNOT else push (LOWER w))
      else push (UPPER w)
    end
    else if c = '_' then begin
      (match nxt 1 with
       | Some d when is_word d -> raise Parse_error
       | _ -> ());
      push ANON;
      incr i
    end
    else if is_digit c then begin
      let start = !i in
      while !i < n && is_digit s.[!i] do incr i done;
      if !i - start > 18 then raise Parse_error;
      let v = ref 0 in
      for k = start to !i - 1 do
        v := (!v * 10) + (Char.code s.[k] - 48)
      done;
      push (INT !v)
    end
    else begin
      match c, nxt 1 with
      | '(', _ -> push LP; incr i
      | ')', _ -> push RP; incr i
      | ',', _ -> push COMMA; incr i
      | '.', _ -> push DOT; incr i
      | '=', _ -> push EQT; incr i
      | ':', Some '-' -> push NECK; i := !i + 2
      | '?', Some '-' -> push QUERY; i := !i + 2
      | '!', Some '=' -> push NEQT; i := !i + 2
      | _ -> raise Parse_error
    end
  done;
  push EOF;
  Array.of_list (List.rev !toks)

(* ---------- parser ---------- *)

let parse_program (toks : token array) : clause list =
  let pos = ref 0 in
  let peek () = toks.(!pos) in
  let peek1 () = if !pos + 1 < Array.length toks then toks.(!pos + 1) else EOF in
  let advance () = if !pos < Array.length toks - 1 then incr pos in
  let expect t = if peek () = t then advance () else raise Parse_error in
  let term () =
    match peek () with
    | LOWER s -> advance (); Const (Id s)
    | INT n -> advance (); Const (Int n)
    | UPPER s -> advance (); Var s
    | ANON -> advance (); Anon
    | _ -> raise Parse_error
  in
  let atom () =
    match peek () with
    | LOWER name ->
      advance ();
      if peek () = LP then begin
        advance ();
        let first = term () in
        let rec more acc =
          if peek () = COMMA then begin
            advance ();
            let t = term () in
            more (t :: acc)
          end
          else List.rev acc
        in
        let args = more [ first ] in
        expect RP;
        { pred = name; args }
      end
      else { pred = name; args = [] }
    | _ -> raise Parse_error
  in
  let rec literal () =
    match peek () with
    | KNOT -> advance (); Neg (atom ())
    | LOWER _ when peek1 () = EQT || peek1 () = NEQT -> comparison ()
    | LOWER _ -> Pos (atom ())
    | UPPER _ | ANON | INT _ -> comparison ()
    | _ -> raise Parse_error
  and comparison () =
    let t1 = term () in
    let op = peek () in
    (match op with
     | EQT | NEQT -> advance ()
     | _ -> raise Parse_error);
    let t2 = term () in
    if op = EQT then Eq (t1, t2) else Neq (t1, t2)
  in
  let clause () =
    if peek () = QUERY then begin
      advance ();
      let a = atom () in
      expect DOT;
      Query a
    end
    else begin
      let head =
        match literal () with
        | Pos a -> a
        | _ -> raise Parse_error
      in
      match peek () with
      | DOT -> advance (); Fact head
      | NECK ->
        advance ();
        let first = literal () in
        let rec more acc =
          if peek () = COMMA then begin
            advance ();
            let l = literal () in
            more (l :: acc)
          end
          else List.rev acc
        in
        let body = more [ first ] in
        expect DOT;
        Rule (head, body)
      | _ -> raise Parse_error
    end
  in
  let rec loop acc =
    if peek () = EOF then List.rev acc
    else
      let c = clause () in
      loop (c :: acc)
  in
  loop []

(* ---------- static checks ---------- *)

let named_vars ts = List.filter_map (function Var x -> Some x | _ -> None) ts

let has_anon ts = List.exists (fun t -> t = Anon) ts

let check_arity clauses =
  let tbl = Hashtbl.create 16 in
  let note a =
    let k = List.length a.args in
    match Hashtbl.find_opt tbl a.pred with
    | None -> Hashtbl.add tbl a.pred k
    | Some k' -> if k <> k' then raise (Static_error "arity")
  in
  List.iter
    (function
      | Fact a | Query a -> note a
      | Rule (h, body) ->
        note h;
        List.iter (function Pos a | Neg a -> note a | Eq _ | Neq _ -> ()) body)
    clauses

let check_safety clauses =
  let unsafe () = raise (Static_error "unsafe") in
  List.iter
    (function
      | Fact a ->
        if List.exists (function Const _ -> false | _ -> true) a.args then unsafe ()
      | Query _ -> ()
      | Rule (h, body) ->
        if has_anon h.args then unsafe ();
        List.iter
          (function
            | Eq (a, b) | Neq (a, b) -> if has_anon [ a; b ] then unsafe ()
            | Pos _ | Neg _ -> ())
          body;
        let bound =
          List.concat_map (function Pos a -> named_vars a.args | _ -> []) body
        in
        let needed =
          named_vars h.args
          @ List.concat_map
              (function
                | Neg a -> named_vars a.args
                | Eq (a, b) | Neq (a, b) -> named_vars [ a; b ]
                | Pos _ -> [])
              body
        in
        if List.exists (fun x -> not (List.mem x bound)) needed then unsafe ())
    clauses

(* Edges of the dependency graph: (head, body predicate, negative?). *)
let rule_edges clauses =
  List.concat_map
    (function
      | Rule (h, body) ->
        List.filter_map
          (function
            | Pos a -> Some (h.pred, a.pred, false)
            | Neg a -> Some (h.pred, a.pred, true)
            | Eq _ | Neq _ -> None)
          body
      | Fact _ | Query _ -> [])
    clauses

let check_stratifiable edges =
  let succ = Hashtbl.create 16 in
  List.iter (fun (h, q, _) -> Hashtbl.add succ h q) edges;
  let reachable src dst =
    let seen = Hashtbl.create 16 in
    let rec dfs v =
      if v = dst then true
      else if Hashtbl.mem seen v then false
      else begin
        Hashtbl.add seen v ();
        List.exists dfs (Hashtbl.find_all succ v)
      end
    in
    dfs src
  in
  List.iter
    (fun (h, q, neg) ->
      if neg && reachable q h then raise (Static_error "unstratifiable"))
    edges

(* Least stratification: s(h) >= s(q) for positive edges, s(h) > s(q) for negative. *)
let strata edges =
  let s = Hashtbl.create 16 in
  let get p = try Hashtbl.find s p with Not_found -> 0 in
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

(* ---------- evaluation ---------- *)

module SM = Map.Make (String)

(* A relation: the set of its tuples. *)
type rel = (value list, unit) Hashtbl.t

type model = (string, rel) Hashtbl.t

let rel_of (m : model) p : rel =
  match Hashtbl.find_opt m p with
  | Some r -> r
  | None ->
    let r = Hashtbl.create 8 in
    Hashtbl.add m p r;
    r

let rec unify args tup theta =
  match args, tup with
  | [], [] -> Some theta
  | t :: ts, v :: vs -> (
    match t with
    | Anon -> unify ts vs theta
    | Const c -> if c = v then unify ts vs theta else None
    | Var x -> (
      match SM.find_opt x theta with
      | Some w -> if w = v then unify ts vs theta else None
      | None -> unify ts vs (SM.add x v theta)))
  | _ -> None

let value_of theta = function
  | Const c -> c
  | Var x -> SM.find x theta
  | Anon -> failwith "anonymous variable has no value"

type prule = {
  head : atom;
  pos : atom list;
  negs : atom list;
  cmps : (term * term * bool) list; (* true for '=', false for '!=' *)
}

let prepare_rule h body =
  {
    head = h;
    pos = List.filter_map (function Pos a -> Some a | _ -> None) body;
    negs = List.filter_map (function Neg a -> Some a | _ -> None) body;
    cmps =
      List.filter_map
        (function
          | Eq (a, b) -> Some (a, b, true)
          | Neq (a, b) -> Some (a, b, false)
          | Pos _ | Neg _ -> None)
        body;
  }

(* Calls [emit pred tuple] for every instance of rule [r] that fires in [model].
   The positive atom with index [dj] is matched against [delta] (the facts new in
   the last round); the others against [model]. [dj = -1] matches all against [model]. *)
let fire (model : model) (delta : model) (dj : int) (r : prule) emit =
  let exists_match a theta =
    let found = ref false in
    (try
       Hashtbl.iter
         (fun tup () ->
           match unify a.args tup theta with
           | Some _ -> found := true; raise Exit
           | None -> ())
         (rel_of model a.pred)
     with Exit -> ());
    !found
  in
  let check theta =
    let neg_ok = List.for_all (fun a -> not (exists_match a theta)) r.negs in
    let cmp_ok =
      List.for_all
        (fun (t1, t2, eq) -> value_of theta t1 = value_of theta t2 = eq)
        r.cmps
    in
    if neg_ok && cmp_ok then emit r.head.pred (List.map (value_of theta) r.head.args)
  in
  let rec join idx pos theta =
    match pos with
    | [] -> check theta
    | a :: rest ->
      let src = if idx = dj then rel_of delta a.pred else rel_of model a.pred in
      Hashtbl.iter
        (fun tup () ->
          match unify a.args tup theta with
          | Some th -> join (idx + 1) rest th
          | None -> ())
        src
  in
  join 0 r.pos SM.empty

let compute_model clauses strat_of k : model =
  let model : model = Hashtbl.create 16 in
  List.iter
    (function
      | Fact a ->
        let rel = rel_of model a.pred in
        let tup = List.map (function Const c -> c | _ -> failwith "fact") a.args in
        if not (Hashtbl.mem rel tup) then Hashtbl.add rel tup ()
      | Rule _ | Query _ -> ())
    clauses;
  let rules =
    List.filter_map
      (function Rule (h, body) -> Some (h.pred, prepare_rule h body) | _ -> None)
      clauses
  in
  for i = 0 to k do
    let stratum_rules =
      List.filter_map
        (fun (p, r) -> if strat_of p = i then Some r else None)
        rules
    in
    (* Round one uses the whole model as the delta; later rounds use the new facts only. *)
    let delta = ref model in
    let continue = ref true in
    while !continue do
      let pending = ref [] in
      let emit p tup = pending := (p, tup) :: !pending in
      List.iter
        (fun r ->
          if r.pos = [] then fire model !delta (-1) r emit
          else
            List.iteri (fun j _ -> fire model !delta j r emit) r.pos)
        stratum_rules;
      let fresh : model = Hashtbl.create 16 in
      List.iter
        (fun (p, tup) ->
          let rel = rel_of model p in
          if not (Hashtbl.mem rel tup) then begin
            Hashtbl.add rel tup ();
            Hashtbl.replace (rel_of fresh p) tup ()
          end)
        !pending;
      delta := fresh;
      continue := Hashtbl.fold (fun _ r acc -> acc || Hashtbl.length r > 0) fresh false
    done
  done;
  model

(* ---------- queries ---------- *)

let show_term = function
  | Const c -> string_of_value c
  | Var x -> x
  | Anon -> "_"

let answer (model : model) (q : atom) : string list =
  let header =
    "?- " ^ q.pred
    ^ (if q.args = [] then ""
       else "(" ^ String.concat ", " (List.map show_term q.args) ^ ")")
    ^ "."
  in
  let rec collect acc = function
    | [] -> List.rev acc
    | Var x :: rest -> if List.mem x acc then collect acc rest else collect (x :: acc) rest
    | _ :: rest -> collect acc rest
  in
  let named = collect [] q.args in
  let results =
    Hashtbl.fold
      (fun tup () acc ->
        match unify q.args tup SM.empty with
        | Some th -> List.map (fun x -> SM.find x th) named :: acc
        | None -> acc)
      (rel_of model q.pred) []
  in
  let body =
    if named = [] then [ (if results = [] then "no" else "yes") ]
    else
      match List.sort_uniq compare_tuple results with
      | [] -> [ "no" ]
      | tuples ->
        List.map
          (fun t ->
            String.concat ", "
              (List.map2 (fun x v -> x ^ " = " ^ string_of_value v) named t))
          tuples
  in
  header :: body

(* ---------- main ---------- *)

let read_all () =
  let buf = Buffer.create 4096 in
  let chunk = Bytes.create 4096 in
  let rec loop () =
    let k = input stdin chunk 0 4096 in
    if k > 0 then begin
      Buffer.add_subbytes buf chunk 0 k;
      loop ()
    end
  in
  loop ();
  Buffer.contents buf

let () =
  let src = read_all () in
  let result =
    try
      let clauses = parse_program (tokenize src) in
      check_arity clauses;
      check_safety clauses;
      let edges = rule_edges clauses in
      check_stratifiable edges;
      let strat_of = strata edges in
      let k =
        List.fold_left
          (fun m c -> match c with Rule (h, _) -> max m (strat_of h.pred) | _ -> m)
          0 clauses
      in
      let model = compute_model clauses strat_of k in
      Ok (List.concat_map (function Query q -> answer model q | _ -> []) clauses)
    with
    | Parse_error -> Error "parse"
    | Static_error c -> Error c
  in
  match result with
  | Ok lines ->
    List.iter (fun l -> print_string l; print_char '\n') lines;
    exit 0
  | Error c ->
    print_string ("error: " ^ c ^ "\n");
    exit 1
