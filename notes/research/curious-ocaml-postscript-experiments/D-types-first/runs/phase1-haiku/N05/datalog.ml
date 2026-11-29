(* A Datalog interpreter, as specified in SPEC.md.
   Reads a program on standard input, checks it for static errors,
   computes the stratified model and answers the queries. *)

exception Parse_error

(* ---------- abstract syntax ---------- *)

type value = Id of string | Int of int

type term = Const of value | Var of string | Anon

(* An atom with no parentheses has [args = []]. *)
type atom = { pred : string; args : term list }

type literal =
  | Pos of atom
  | Neg of atom
  | Eq of term * term
  | Neq of term * term

(* A fact is a clause with an empty body. *)
type clause = { head : atom; body : literal list }

type item = Clause of clause | Query of atom

(* ---------- lexer ---------- *)

type tok =
  | LOWER of string
  | UPPER of string
  | ANON
  | INT of int
  | NOT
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

let tokenize (s : string) : tok array =
  let n = String.length s in
  let toks = ref [] in
  let push t = toks := t :: !toks in
  let i = ref 0 in
  let scan_while p =
    let j = ref !i in
    while !j < n && p s.[!j] do
      incr j
    done;
    !j
  in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do
        incr i
      done
    end
    else if is_lower c then begin
      let j = scan_while is_ident in
      let w = String.sub s !i (j - !i) in
      push (if w = "not" then NOT else LOWER w);
      i := j
    end
    else if is_upper c then begin
      let j = scan_while is_ident in
      push (UPPER (String.sub s !i (j - !i)));
      i := j
    end
    else if c = '_' then begin
      if !i + 1 < n && is_ident s.[!i + 1] then raise Parse_error;
      push ANON;
      incr i
    end
    else if is_digit c then begin
      let j = scan_while is_digit in
      if j - !i > 18 then raise Parse_error;
      let v = ref 0 in
      for k = !i to j - 1 do
        v := (!v * 10) + (Char.code s.[k] - 48)
      done;
      push (INT !v);
      i := j
    end
    else begin
      let next = if !i + 1 < n then s.[!i + 1] else '\000' in
      let one t =
        push t;
        incr i
      in
      let two t =
        push t;
        i := !i + 2
      in
      match c with
      | '(' -> one LPAREN
      | ')' -> one RPAREN
      | ',' -> one COMMA
      | '.' -> one DOT
      | '=' -> one EQ
      | ':' when next = '-' -> two IMPL
      | '?' when next = '-' -> two QUERY
      | '!' when next = '=' -> two NEQ
      | _ -> raise Parse_error
    end
  done;
  push EOF;
  Array.of_list (List.rev !toks)

(* ---------- parser (recursive descent) ---------- *)

let parse_program (toks : tok array) : item list =
  let pos = ref 0 in
  let last = Array.length toks - 1 in
  let peek () = toks.(!pos) in
  let peek2 () = if !pos < last then toks.(!pos + 1) else EOF in
  let advance () = if !pos < last then incr pos in
  let expect t = if peek () = t then advance () else raise Parse_error in
  let parse_term () =
    match peek () with
    | LOWER s ->
      advance ();
      Const (Id s)
    | INT n ->
      advance ();
      Const (Int n)
    | UPPER s ->
      advance ();
      Var s
    | ANON ->
      advance ();
      Anon
    | _ -> raise Parse_error
  in
  let parse_atom () =
    match peek () with
    | LOWER p ->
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
        { pred = p; args }
      end
      else { pred = p; args = [] }
    | _ -> raise Parse_error
  in
  let parse_cmp t =
    match peek () with
    | EQ ->
      advance ();
      Eq (t, parse_term ())
    | NEQ ->
      advance ();
      Neq (t, parse_term ())
    | _ -> raise Parse_error
  in
  let parse_literal () =
    match peek () with
    | NOT ->
      advance ();
      Neg (parse_atom ())
    | LOWER _ when peek2 () = EQ || peek2 () = NEQ -> parse_cmp (parse_term ())
    | LOWER _ -> Pos (parse_atom ())
    | _ -> parse_cmp (parse_term ())
  in
  let parse_clause () =
    match peek () with
    | QUERY ->
      advance ();
      let a = parse_atom () in
      expect DOT;
      Query a
    | _ -> (
      let h = parse_atom () in
      match peek () with
      | DOT ->
        advance ();
        Clause { head = h; body = [] }
      | IMPL ->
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
        Clause { head = h; body }
      | _ -> raise Parse_error)
  in
  let rec loop acc =
    if peek () = EOF then List.rev acc else loop (parse_clause () :: acc)
  in
  loop []

(* ---------- static checks ---------- *)

let arity_ok items =
  let tbl = Hashtbl.create 16 in
  let ok = ref true in
  let see a =
    let n = List.length a.args in
    match Hashtbl.find_opt tbl a.pred with
    | None -> Hashtbl.add tbl a.pred n
    | Some m -> if m <> n then ok := false
  in
  List.iter
    (function
      | Clause c ->
        see c.head;
        List.iter (function Pos a | Neg a -> see a | Eq _ | Neq _ -> ()) c.body
      | Query a -> see a)
    items;
  !ok

let named ts = List.filter_map (function Var x -> Some x | _ -> None) ts

let clause_safe c =
  let anon t = t = Anon in
  let positive = List.concat_map (function Pos a -> named a.args | _ -> []) c.body in
  let required =
    named c.head.args
    @ List.concat_map
        (function
          | Pos _ -> []
          | Neg a -> named a.args
          | Eq (t1, t2) | Neq (t1, t2) -> named [ t1; t2 ])
        c.body
  in
  let no_anon_in_comparisons =
    List.for_all
      (function
        | Eq (t1, t2) | Neq (t1, t2) -> not (anon t1 || anon t2)
        | Pos _ | Neg _ -> true)
      c.body
  in
  (not (List.exists anon c.head.args))
  && no_anon_in_comparisons
  && List.for_all (fun x -> List.mem x positive) required

let safe_item = function Clause c -> clause_safe c | Query _ -> true

(* Returns the stratum function of the least stratification, or None if the
   program is unstratifiable. *)
let stratify items : (string -> int) option =
  let edges =
    List.concat_map
      (function
        | Clause c when c.body <> [] ->
          List.filter_map
            (function
              | Pos a -> Some (c.head.pred, a.pred, false)
              | Neg a -> Some (c.head.pred, a.pred, true)
              | Eq _ | Neq _ -> None)
            c.body
        | Clause _ | Query _ -> [])
      items
  in
  let succ = Hashtbl.create 16 in
  List.iter (fun (h, q, _) -> Hashtbl.add succ h q) edges;
  let reaches q h =
    let seen = Hashtbl.create 16 in
    let rec dfs x =
      if not (Hashtbl.mem seen x) then begin
        Hashtbl.replace seen x ();
        List.iter dfs (Hashtbl.find_all succ x)
      end
    in
    dfs q;
    Hashtbl.mem seen h
  in
  if List.exists (fun (h, q, neg) -> neg && reaches q h) edges then None
  else begin
    let s = Hashtbl.create 16 in
    let get p = match Hashtbl.find_opt s p with Some v -> v | None -> 0 in
    let changed = ref true in
    while !changed do
      changed := false;
      List.iter
        (fun (h, q, neg) ->
          let need = get q + if neg then 1 else 0 in
          if get h < need then begin
            Hashtbl.replace s h need;
            changed := true
          end)
        edges
    done;
    Some get
  end

(* ---------- relations and matching ---------- *)

module SM = Map.Make (String)

type env = value SM.t

(* A relation keeps a membership table, the tuples, and an index on the
   first argument. The index is updated only when facts are committed, so
   it is stable while a pass enumerates rule instances. *)
type rel = {
  mem : (value list, unit) Hashtbl.t;
  mutable all : value list list;
  idx : (value, value list) Hashtbl.t;
}

let new_rel () = { mem = Hashtbl.create 16; all = []; idx = Hashtbl.create 16 }

let rel_add r t =
  if Hashtbl.mem r.mem t then false
  else begin
    Hashtbl.add r.mem t ();
    r.all <- t :: r.all;
    (match t with v :: _ -> Hashtbl.add r.idx v t | [] -> ());
    true
  end

let db : (string, rel) Hashtbl.t = Hashtbl.create 16

let get_rel p =
  match Hashtbl.find_opt db p with
  | Some r -> r
  | None ->
    let r = new_rel () in
    Hashtbl.add db p r;
    r

let candidates r args env =
  match args with
  | Const v :: _ -> Hashtbl.find_all r.idx v
  | Var x :: _ -> (
    match SM.find_opt x env with
    | Some v -> Hashtbl.find_all r.idx v
    | None -> r.all)
  | _ -> r.all

let match_tuple args tup env : env option =
  let rec go args tup env =
    match (args, tup) with
    | [], [] -> Some env
    | Anon :: ar, _ :: tr -> go ar tr env
    | Const c :: ar, v :: tr -> if c = v then go ar tr env else None
    | Var x :: ar, v :: tr -> (
      match SM.find_opt x env with
      | Some w -> if w = v then go ar tr env else None
      | None -> go ar tr (SM.add x v env))
    | _ -> None
  in
  go args tup env

let value_of env t =
  match t with
  | Const v -> v
  | Var x -> SM.find x env
  | Anon -> failwith "anonymous variable in an evaluated term"

let exists_match a env =
  let r = get_rel a.pred in
  List.exists
    (fun tup ->
      match match_tuple a.args tup env with Some _ -> true | None -> false)
    (candidates r a.args env)

(* Non-positive literals, checked once all positive atoms are matched. *)
let holds env lit =
  match lit with
  | Pos _ -> true
  | Neg a -> not (exists_match a env)
  | Eq (t1, t2) -> value_of env t1 = value_of env t2
  | Neq (t1, t2) -> value_of env t1 <> value_of env t2

(* Calls [emit] with the head tuple of every instance of the rule. *)
let fire c emit =
  let positives = List.filter_map (function Pos a -> Some a | _ -> None) c.body in
  let checks = List.filter (function Pos _ -> false | _ -> true) c.body in
  let rec go lits env =
    match lits with
    | [] ->
      if List.for_all (holds env) checks then
        emit (List.map (value_of env) c.head.args)
    | a :: rest ->
      let r = get_rel a.pred in
      List.iter
        (fun tup ->
          match match_tuple a.args tup env with
          | Some env' -> go rest env'
          | None -> ())
        (candidates r a.args env)
  in
  go positives SM.empty

(* ---------- evaluation ---------- *)

let eval_stratum rules =
  let changed = ref true in
  while !changed do
    changed := false;
    let pending = ref [] in
    List.iter (fun c -> fire c (fun t -> pending := (c.head.pred, t) :: !pending)) rules;
    List.iter
      (fun (p, t) -> if rel_add (get_rel p) t then changed := true)
      !pending
  done

let const_value = function
  | Const v -> v
  | Var _ | Anon -> failwith "non-ground fact"

let build_model items stratum =
  let rules =
    List.filter_map
      (function Clause c when c.body <> [] -> Some c | Clause _ | Query _ -> None)
      items
  in
  List.iter
    (function
      | Clause c when c.body = [] ->
        ignore (rel_add (get_rel c.head.pred) (List.map const_value c.head.args))
      | Clause _ | Query _ -> ())
    items;
  let k = List.fold_left (fun m c -> max m (stratum c.head.pred)) 0 rules in
  for i = 0 to k do
    eval_stratum (List.filter (fun c -> stratum c.head.pred = i) rules)
  done

(* ---------- output ---------- *)

let value_str = function Id s -> s | Int n -> string_of_int n

let term_str = function Const v -> value_str v | Var x -> x | Anon -> "_"

let header a =
  if a.args = [] then "?- " ^ a.pred ^ "."
  else "?- " ^ a.pred ^ "(" ^ String.concat ", " (List.map term_str a.args) ^ ")."

let cmp_value a b =
  match (a, b) with
  | Int x, Int y -> compare x y
  | Id x, Id y -> String.compare x y
  | Int _, Id _ -> -1
  | Id _, Int _ -> 1

let rec cmp_tuple a b =
  match (a, b) with
  | [], [] -> 0
  | [], _ -> -1
  | _, [] -> 1
  | x :: xs, y :: ys ->
    let c = cmp_value x y in
    if c <> 0 then c else cmp_tuple xs ys

let answer_query a =
  let r = get_rel a.pred in
  let vars =
    List.fold_left
      (fun acc t ->
        match t with
        | Var x when not (List.mem x acc) -> acc @ [ x ]
        | Var _ | Const _ | Anon -> acc)
      [] a.args
  in
  let matches =
    List.filter_map
      (fun tup -> match_tuple a.args tup SM.empty)
      (candidates r a.args SM.empty)
  in
  let head = header a in
  if vars = [] then head ^ "\n" ^ (if matches = [] then "no\n" else "yes\n")
  else begin
    let tuples =
      List.sort_uniq cmp_tuple
        (List.map (fun env -> List.map (fun x -> SM.find x env) vars) matches)
    in
    if tuples = [] then head ^ "\nno\n"
    else begin
      let buf = Buffer.create 256 in
      Buffer.add_string buf (head ^ "\n");
      List.iter
        (fun t ->
          let pairs = List.map2 (fun x v -> x ^ " = " ^ value_str v) vars t in
          Buffer.add_string buf (String.concat ", " pairs ^ "\n"))
        tuples;
      Buffer.contents buf
    end
  end

(* ---------- main ---------- *)

let run src : int * string =
  match try Ok (parse_program (tokenize src)) with Parse_error -> Error () with
  | Error () -> (1, "error: parse\n")
  | Ok items ->
    if not (arity_ok items) then (1, "error: arity\n")
    else if not (List.for_all safe_item items) then (1, "error: unsafe\n")
    else begin
      match stratify items with
      | None -> (1, "error: unstratifiable\n")
      | Some stratum ->
        build_model items stratum;
        let buf = Buffer.create 256 in
        List.iter
          (function
            | Query a -> Buffer.add_string buf (answer_query a)
            | Clause _ -> ())
          items;
        (0, Buffer.contents buf)
    end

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
  set_binary_mode_in stdin true;
  let src = read_all stdin in
  let code, out = run src in
  print_string out;
  exit code
