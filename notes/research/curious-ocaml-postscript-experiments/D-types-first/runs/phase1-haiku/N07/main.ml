(* A Datalog interpreter (see SPEC.md).
   Reads one program on standard input, checks it for static errors,
   computes its stratified model, and prints the answers to its queries. *)

exception Parse_error

type value = Id of string | Int of int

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

(* ---------- Lexer ---------- *)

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
  | NEOP
  | QOP
  | EQ
  | NEQ
  | EOF

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_alnum c = is_lower c || is_upper c || is_digit c || c = '_'

let lex (s : string) : tok array =
  let n = String.length s in
  let toks = ref [] in
  let push t = toks := t :: !toks in
  let i = ref 0 in
  let fail () = raise Parse_error in
  while !i < n do
    let c = s.[!i] in
    let next = if !i + 1 < n then s.[!i + 1] else '\000' in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end
    else if is_lower c then begin
      let st = !i in
      while !i < n && is_alnum s.[!i] do incr i done;
      let w = String.sub s st (!i - st) in
      push (if w = "not" then NOT else LOWER w)
    end
    else if is_upper c then begin
      let st = !i in
      while !i < n && is_alnum s.[!i] do incr i done;
      push (UPPER (String.sub s st (!i - st)))
    end
    else if c = '_' then begin
      if is_alnum next then fail ();
      incr i;
      push ANON
    end
    else if is_digit c then begin
      let st = !i in
      while !i < n && is_digit s.[!i] do incr i done;
      if !i - st > 18 then fail ();
      let v = ref 0 in
      for k = st to !i - 1 do
        v := (!v * 10) + (Char.code s.[k] - 48)
      done;
      push (INT !v)
    end
    else begin
      incr i;
      match c with
      | '(' -> push LP
      | ')' -> push RP
      | ',' -> push COMMA
      | '.' -> push DOT
      | '=' -> push EQ
      | ':' -> if next = '-' then (incr i; push NEOP) else fail ()
      | '?' -> if next = '-' then (incr i; push QOP) else fail ()
      | '!' -> if next = '=' then (incr i; push NEQ) else fail ()
      | _ -> fail ()
    end
  done;
  push EOF;
  Array.of_list (List.rev !toks)

(* ---------- Parser ---------- *)

let parse_program (s : string) : clause list =
  let toks = lex s in
  let last = Array.length toks - 1 in
  let p = ref 0 in
  let peek () = toks.(!p) in
  let peek2 () = if !p < last then toks.(!p + 1) else EOF in
  let advance () = if !p < last then incr p in
  let expect t = if peek () = t then advance () else raise Parse_error in
  let parse_term () =
    let t =
      match peek () with
      | LOWER x -> Const (Id x)
      | INT n -> Const (Int n)
      | UPPER x -> Var x
      | ANON -> Anon
      | _ -> raise Parse_error
    in
    advance ();
    t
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
  let parse_literal () =
    match peek () with
    | NOT ->
        advance ();
        Neg (parse_atom ())
    | LOWER _ when peek2 () <> EQ && peek2 () <> NEQ -> Pos (parse_atom ())
    | LOWER _ | INT _ | UPPER _ | ANON -> (
        let t1 = parse_term () in
        match peek () with
        | EQ ->
            advance ();
            let t2 = parse_term () in
            Eq (t1, t2)
        | NEQ ->
            advance ();
            let t2 = parse_term () in
            Neq (t1, t2)
        | _ -> raise Parse_error)
    | _ -> raise Parse_error
  in
  let parse_clause () =
    match peek () with
    | QOP ->
        advance ();
        let a = parse_atom () in
        expect DOT;
        Query a
    | _ -> (
        let lit = parse_literal () in
        match peek () with
        | DOT -> (
            advance ();
            match lit with Pos a -> Fact a | _ -> raise Parse_error)
        | NEOP ->
            advance ();
            let h = match lit with Pos a -> a | _ -> raise Parse_error in
            let body = ref [ parse_literal () ] in
            while peek () = COMMA do
              advance ();
              body := parse_literal () :: !body
            done;
            expect DOT;
            Rule (h, List.rev !body)
        | _ -> raise Parse_error)
  in
  let clauses = ref [] in
  while peek () <> EOF do
    clauses := parse_clause () :: !clauses
  done;
  List.rev !clauses

(* ---------- Static checks ---------- *)

let atom_vars a = List.filter_map (function Var x -> Some x | _ -> None) a.args

(* true when some predicate is used with two different arities *)
let has_arity_error clauses =
  let tbl = Hashtbl.create 16 in
  let bad = ref false in
  let see a =
    let n = List.length a.args in
    match Hashtbl.find_opt tbl a.pred with
    | None -> Hashtbl.add tbl a.pred n
    | Some m -> if m <> n then bad := true
  in
  List.iter
    (function
      | Fact a | Query a -> see a
      | Rule (h, body) ->
          see h;
          List.iter (function Pos a | Neg a -> see a | _ -> ()) body)
    clauses;
  !bad

let has_unsafe clauses =
  let bad = ref false in
  List.iter
    (fun c ->
      match c with
      | Query _ -> ()
      | Fact a ->
          if List.exists (function Const _ -> false | _ -> true) a.args then
            bad := true
      | Rule (h, body) ->
          let pos_vars =
            List.concat_map (function Pos a -> atom_vars a | _ -> []) body
          in
          let safe x = List.mem x pos_vars in
          let unsafe_term = function
            | Var x -> not (safe x)
            | Anon -> true
            | Const _ -> false
          in
          let unsafe_neg a =
            List.exists (function Var x -> not (safe x) | _ -> false) a.args
          in
          if List.exists unsafe_term h.args then bad := true;
          List.iter
            (function
              | Pos _ -> ()
              | Neg a -> if unsafe_neg a then bad := true
              | Eq (t1, t2) | Neq (t1, t2) ->
                  if unsafe_term t1 || unsafe_term t2 then bad := true)
            body)
    clauses;
  !bad

(* edges (head, body predicate, negated) *)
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

let unstratifiable edges =
  let reachable src dst =
    let seen = Hashtbl.create 16 in
    let rec go = function
      | [] -> false
      | x :: rest ->
          if x = dst then true
          else if Hashtbl.mem seen x then go rest
          else begin
            Hashtbl.add seen x ();
            let next =
              List.filter_map
                (fun (h, q, _) -> if h = x then Some q else None)
                edges
            in
            go (next @ rest)
          end
    in
    go [ src ]
  in
  List.exists (fun (h, q, neg) -> neg && reachable q h) edges

(* minimal stratification: s(h) >= s(q), or s(h) >= s(q) + 1 for negative *)
let stratify edges =
  let s = Hashtbl.create 16 in
  let get p = try Hashtbl.find s p with Not_found -> 0 in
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
  s

(* ---------- Relations ---------- *)

module SMap = Map.Make (String)

type rel = {
  set : (value list, unit) Hashtbl.t;
  mutable all : value list list;
  idx : (int * value, value list list) Hashtbl.t;
}

let rels : (string, rel) Hashtbl.t = Hashtbl.create 16

let get_rel p =
  match Hashtbl.find_opt rels p with
  | Some r -> r
  | None ->
      let r = { set = Hashtbl.create 16; all = []; idx = Hashtbl.create 16 } in
      Hashtbl.add rels p r;
      r

(* true when the tuple is new *)
let insert r t =
  if Hashtbl.mem r.set t then false
  else begin
    Hashtbl.add r.set t ();
    r.all <- t :: r.all;
    List.iteri
      (fun i v ->
        let old =
          match Hashtbl.find_opt r.idx (i, v) with Some l -> l | None -> []
        in
        Hashtbl.replace r.idx (i, v) (t :: old))
      t;
    true
  end

let matches pat t =
  List.for_all2 (fun p v -> match p with None -> true | Some x -> x = v) pat t

(* tuples of [r] agreeing with the bound positions of [pat] *)
let candidates r pat =
  let rec first i = function
    | [] -> None
    | Some v :: _ -> Some (i, v)
    | None :: rest -> first (i + 1) rest
  in
  match first 0 pat with
  | None -> r.all
  | Some (i, v) ->
      let l =
        match Hashtbl.find_opt r.idx (i, v) with Some l -> l | None -> []
      in
      List.filter (matches pat) l

let pattern_of env args =
  List.map
    (function
      | Const v -> Some v
      | Var x -> SMap.find_opt x env
      | Anon -> None)
    args

let eval env = function
  | Const v -> v
  | Var x -> SMap.find x env
  | Anon -> failwith "anonymous variable in an evaluated term"

let rec unify args tup env =
  match (args, tup) with
  | [], [] -> Some env
  | a :: ar, t :: tr -> (
      match a with
      | Const v -> if v = t then unify ar tr env else None
      | Anon -> unify ar tr env
      | Var x -> (
          match SMap.find_opt x env with
          | Some w -> if w = t then unify ar tr env else None
          | None -> unify ar tr (SMap.add x t env)))
  | _ -> None

(* ---------- Rules and evaluation ---------- *)

type rule = { head : atom; pos : atom list; others : literal list }

let make_rule h body =
  {
    head = h;
    pos = List.filter_map (function Pos a -> Some a | _ -> None) body;
    others = List.filter (function Pos _ -> false | _ -> true) body;
  }

(* Calls [emit] on each head tuple derived by [r] from the relations.
   The positive atom with ordinal [dj] (if any) ranges over [delta]. *)
let fire (r : rule) ~(dj : int) ~(delta : string -> value list list)
    (emit : value list -> unit) =
  let rec enum j atoms env =
    match atoms with
    | [] -> if List.for_all (check env) r.others then emit (List.map (eval env) r.head.args)
    | a :: rest ->
        let pat = pattern_of env a.args in
        let cands =
          if j = dj then List.filter (matches pat) (delta a.pred)
          else candidates (get_rel a.pred) pat
        in
        List.iter
          (fun t ->
            match unify a.args t env with
            | Some env' -> enum (j + 1) rest env'
            | None -> ())
          cands
  and check env = function
    | Eq (t1, t2) -> eval env t1 = eval env t2
    | Neq (t1, t2) -> eval env t1 <> eval env t2
    | Neg a -> candidates (get_rel a.pred) (pattern_of env a.args) = []
    | Pos _ -> true
  in
  enum 0 r.pos SMap.empty

(* Fires each (rule, delta position, delta) once, inserts the new facts,
   and returns them grouped by predicate. *)
let step firings =
  let out = ref [] in
  List.iter
    (fun (r, dj, delta) ->
      fire r ~dj ~delta (fun t -> out := (r.head.pred, t) :: !out))
    firings;
  let newd : (string, value list list) Hashtbl.t = Hashtbl.create 16 in
  List.iter
    (fun (p, t) ->
      if insert (get_rel p) t then
        let old =
          match Hashtbl.find_opt newd p with Some l -> l | None -> []
        in
        Hashtbl.replace newd p (t :: old))
    !out;
  newd

let evaluate rules strata k =
  let stratum p = match Hashtbl.find_opt strata p with Some s -> s | None -> 0 in
  let no_delta _ = [] in
  for i = 0 to k do
    let rules_i = List.filter (fun r -> stratum r.head.pred = i) rules in
    let delta = ref (step (List.map (fun r -> (r, -1, no_delta)) rules_i)) in
    while Hashtbl.length !delta > 0 do
      let d = !delta in
      let dfun p = match Hashtbl.find_opt d p with Some l -> l | None -> [] in
      let firings =
        List.concat_map
          (fun r ->
            List.concat
              (List.mapi
                 (fun j a ->
                   if stratum a.pred = i then [ (r, j, dfun) ] else [])
                 r.pos))
          rules_i
      in
      delta := step firings
    done
  done

(* ---------- Output ---------- *)

let fmt_value = function Id s -> s | Int n -> string_of_int n

let fmt_term = function Const v -> fmt_value v | Var x -> x | Anon -> "_"

let fmt_header a =
  if a.args = [] then "?- " ^ a.pred ^ "."
  else
    "?- " ^ a.pred ^ "(" ^ String.concat ", " (List.map fmt_term a.args) ^ ")."

let cmp_value a b =
  match (a, b) with
  | Int x, Int y -> compare x y
  | Int _, Id _ -> -1
  | Id _, Int _ -> 1
  | Id x, Id y -> compare x y

let rec cmp_tuple a b =
  match (a, b) with
  | x :: xs, y :: ys ->
      let c = cmp_value x y in
      if c <> 0 then c else cmp_tuple xs ys
  | _ -> 0

let rec uniq seen = function
  | [] -> []
  | x :: xs -> if List.mem x seen then uniq seen xs else x :: uniq (x :: seen) xs

let answer a =
  let header = fmt_header a in
  let r = get_rel a.pred in
  let cands = candidates r (pattern_of SMap.empty a.args) in
  let vars = uniq [] (List.filter_map (function Var x -> Some x | _ -> None) a.args) in
  if vars = [] then [ header; (if cands <> [] then "yes" else "no") ]
  else begin
    let tuples =
      List.filter_map
        (fun t ->
          match unify a.args t SMap.empty with
          | Some env -> Some (List.map (fun x -> SMap.find x env) vars)
          | None -> None)
        cands
    in
    match List.sort_uniq cmp_tuple tuples with
    | [] -> [ header; "no" ]
    | sorted ->
        header
        :: List.map
             (fun tup ->
               String.concat ", "
                 (List.map2 (fun x v -> x ^ " = " ^ fmt_value v) vars tup))
             sorted
  end

let read_all () =
  let buf = Buffer.create 65536 in
  let chunk = Bytes.create 65536 in
  let rec loop () =
    let k = input stdin chunk 0 (Bytes.length chunk) in
    if k > 0 then begin
      Buffer.add_subbytes buf chunk 0 k;
      loop ()
    end
  in
  loop ();
  Buffer.contents buf

let () =
  let input_text = read_all () in
  let fail_with category =
    print_string ("error: " ^ category ^ "\n");
    exit 1
  in
  let clauses =
    try parse_program input_text with Parse_error -> fail_with "parse"
  in
  if has_arity_error clauses then fail_with "arity";
  if has_unsafe clauses then fail_with "unsafe";
  let edges = edges_of clauses in
  if unstratifiable edges then fail_with "unstratifiable";
  let strata = stratify edges in
  let k = Hashtbl.fold (fun _ s m -> max s m) strata 0 in
  List.iter
    (function
      | Fact a ->
          let tup = List.map (function Const v -> v | _ -> assert false) a.args in
          ignore (insert (get_rel a.pred) tup)
      | _ -> ())
    clauses;
  let rules =
    List.filter_map
      (function Rule (h, b) -> Some (make_rule h b) | _ -> None)
      clauses
  in
  evaluate rules strata k;
  let out = Buffer.create 256 in
  List.iter
    (function
      | Query a ->
          List.iter
            (fun line ->
              Buffer.add_string out line;
              Buffer.add_char out '\n')
            (answer a)
      | _ -> ())
    clauses;
  print_string (Buffer.contents out);
  exit 0
