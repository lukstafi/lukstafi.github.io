(* Reference implementation of kit/SPEC.md extended by kit2/SPEC-EXT.md
   (strings, < and <=, the error undefined, counting queries).
   Written for correctness, not speed.
   Build: opam exec --switch=5.5.1 -- ocamlfind ocamlopt datalog.ml -o datalog *)

type value = Int of int | Sym of string | Str of string

(* SPEC-EXT 4: integers, then identifiers, then strings; integers numerically,
   identifiers and string contents byte-wise (String.compare is byte-wise). *)
let compare_value a b =
  let rank = function Int _ -> 0 | Sym _ -> 1 | Str _ -> 2 in
  match a, b with
  | Int x, Int y -> Int.compare x y
  | Sym x, Sym y | Str x, Str y -> String.compare x y
  | _ -> Int.compare (rank a) (rank b)

let equal_value a b = compare_value a b = 0

type term = Const of value | Var of string | Anon
type atom = { pred : string; args : term list }
type literal =
  | Pos of atom | Neg of atom
  | Eq of term * term | Neq of term * term | Lt of term * term | Le of term * term
type clause = Fact of atom | Rule of atom * literal list | Query of bool * atom
(* Query (true, a) is the counting query ?- count a. *)

type category = Parse | Arity | Undefined | Unsafe | Unstratifiable

exception Static_error of category

let category_name = function
  | Parse -> "parse" | Arity -> "arity" | Undefined -> "undefined" | Unsafe -> "unsafe"
  | Unstratifiable -> "unstratifiable"

(* ---------- Lexer (section 2) ---------- *)

type token =
  | TLower of string | TNot | TCount | TUpper of string | TAnon | TInt of int | TStr of string
  | TLParen | TRParen | TComma | TDot | TIf | TQuery | TEq | TNeq | TLt | TLe | TEOF

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_idchar c = is_lower c || is_upper c || is_digit c || c = '_'

let tokenize (s : string) : token list =
  let n = String.length s in
  let perr () = raise (Static_error Parse) in
  let rec go i acc =
    if i >= n then List.rev (TEOF :: acc)
    else
      let c = s.[i] in
      if c = ' ' || c = '\t' || c = '\n' || c = '\r' then go (i + 1) acc
      else if c = '%' then begin
        let j = ref i in
        while !j < n && s.[!j] <> '\n' do incr j done;
        go !j acc
      end
      else if is_lower c || is_upper c then begin
        let j = ref (i + 1) in
        while !j < n && is_idchar s.[!j] do incr j done;
        let w = String.sub s i (!j - i) in
        let tok =
          if is_upper c then TUpper w
          else if w = "not" then TNot
          else if w = "count" then TCount
          else TLower w
        in
        go !j (tok :: acc)
      end
      else if c = '_' then begin
        if i + 1 < n && is_idchar s.[i + 1] then perr ();
        go (i + 1) (TAnon :: acc)
      end
      else if is_digit c then begin
        let j = ref i in
        while !j < n && is_digit s.[!j] do incr j done;
        if !j - i > 18 then perr ();
        let w = String.sub s i (!j - i) in
        (* int_of_string accepts leading zeros for plain decimal digits *)
        go !j (TInt (int_of_string w) :: acc)
      end
      else if c = '"' then begin
        (* SPEC-EXT 1: the only escapes are backslash-quote and backslash-backslash;
           no line feed; the string must close *)
        let b = Buffer.create 16 in
        let rec str j =
          if j >= n then perr ()
          else
            match s.[j] with
            | '"' -> j + 1
            | '\n' -> perr ()
            | '\\' ->
              if j + 1 < n && (s.[j + 1] = '"' || s.[j + 1] = '\\') then
                (Buffer.add_char b s.[j + 1]; str (j + 2))
              else perr ()
            | ch -> Buffer.add_char b ch; str (j + 1)
        in
        let j = str (i + 1) in
        go j (TStr (Buffer.contents b) :: acc)
      end
      else
        let next = if i + 1 < n then Some s.[i + 1] else None in
        match c, next with
        | '(', _ -> go (i + 1) (TLParen :: acc)
        | ')', _ -> go (i + 1) (TRParen :: acc)
        | ',', _ -> go (i + 1) (TComma :: acc)
        | '.', _ -> go (i + 1) (TDot :: acc)
        | '=', _ -> go (i + 1) (TEq :: acc)
        | ':', Some '-' -> go (i + 2) (TIf :: acc)
        | '?', Some '-' -> go (i + 2) (TQuery :: acc)
        | '!', Some '=' -> go (i + 2) (TNeq :: acc)
        | '<', Some '=' -> go (i + 2) (TLe :: acc)
        | '<', _ -> go (i + 1) (TLt :: acc)
        | _ -> perr ()
  in
  go 0 []

(* ---------- Parser (section 3) ---------- *)

let parse (toks : token list) : clause list =
  let toks = Array.of_list toks in
  let len = Array.length toks in
  let pos = ref 0 in
  let perr () = raise (Static_error Parse) in
  let peek () = toks.(!pos) in
  let peek2 () = if !pos + 1 < len then toks.(!pos + 1) else TEOF in
  let advance () = if !pos < len - 1 then incr pos in
  let expect t = if peek () = t then advance () else perr () in
  let term () =
    let t =
      match peek () with
      | TLower w -> Const (Sym w)
      | TInt k -> Const (Int k)
      | TStr x -> Const (Str x)
      | TUpper v -> Var v
      | TAnon -> Anon
      | _ -> perr ()
    in
    advance (); t
  in
  let atom () =
    match peek () with
    | TLower p ->
      advance ();
      if peek () = TLParen then begin
        advance ();
        let first = term () in
        let rec more acc =
          if peek () = TComma then (advance (); more (term () :: acc))
          else List.rev acc
        in
        let args = more [ first ] in
        expect TRParen;
        { pred = p; args }
      end
      else { pred = p; args = [] }
    | _ -> perr ()
  in
  let comparison () =
    let t1 = term () in
    match peek () with
    | TEq -> advance (); Eq (t1, term ())
    | TNeq -> advance (); Neq (t1, term ())
    | TLt -> advance (); Lt (t1, term ())
    | TLe -> advance (); Le (t1, term ())
    | _ -> perr ()
  in
  let literal () =
    match peek () with
    | TNot -> advance (); Neg (atom ())
    | TLower _ when List.mem (peek2 ()) [ TEq; TNeq; TLt; TLe ] -> comparison ()
    | TLower _ -> Pos (atom ())
    | TUpper _ | TAnon | TInt _ | TStr _ -> comparison ()
    | _ -> perr ()
  in
  let clause () =
    match peek () with
    | TQuery ->
      advance ();
      let counting = peek () = TCount in
      if counting then advance ();
      let a = atom () in
      expect TDot;
      Query (counting, a)
    | TLower _ ->
      let head = atom () in
      (match peek () with
       | TDot -> advance (); Fact head
       | TIf ->
         advance ();
         let first = literal () in
         let rec more acc =
           if peek () = TComma then (advance (); more (literal () :: acc))
           else List.rev acc
         in
         let body = more [ first ] in
         expect TDot;
         Rule (head, body)
       | _ -> perr ())
    | _ -> perr ()
  in
  let rec clauses acc =
    if peek () = TEOF then List.rev acc else clauses (clause () :: acc)
  in
  clauses []

(* ---------- Static checks (section 4) ---------- *)

let atoms_of_clause = function
  | Fact a | Query (_, a) -> [ a ]
  | Rule (h, body) ->
    h :: List.filter_map (function Pos a | Neg a -> Some a | _ -> None) body

let check_arity clauses =
  let tbl = Hashtbl.create 16 in
  List.iter
    (fun c ->
       List.iter
         (fun a ->
            let n = List.length a.args in
            match Hashtbl.find_opt tbl a.pred with
            | None -> Hashtbl.replace tbl a.pred n
            | Some m -> if m <> n then raise (Static_error Arity))
         (atoms_of_clause c))
    clauses

(* SPEC-EXT 3: every body atom and every query atom must have a predicate that
   is the predicate of some fact or rule head. *)
let check_defined clauses =
  let defined = Hashtbl.create 16 in
  List.iter (function Fact a | Rule (a, _) -> Hashtbl.replace defined a.pred () | Query _ -> ())
    clauses;
  let use a = if not (Hashtbl.mem defined a.pred) then raise (Static_error Undefined) in
  List.iter
    (function
      | Fact _ -> ()
      | Query (_, a) -> use a
      | Rule (_, body) -> List.iter (function Pos a | Neg a -> use a | _ -> ()) body)
    clauses

let vars_of_terms ts = List.filter_map (function Var v -> Some v | _ -> None) ts
let has_anon ts = List.exists (fun t -> t = Anon) ts

let check_safety clauses =
  let unsafe () = raise (Static_error Unsafe) in
  List.iter
    (function
      | Query _ -> ()
      | Fact a ->
        if List.exists (function Var _ | Anon -> true | Const _ -> false) a.args
        then unsafe ()
      | Rule (h, body) ->
        if has_anon h.args then unsafe ();
        let bound =
          List.concat_map (function Pos a -> vars_of_terms a.args | _ -> []) body
        in
        let need_bound ts =
          List.iter (fun v -> if not (List.mem v bound) then unsafe ()) (vars_of_terms ts)
        in
        need_bound h.args;
        List.iter
          (function
            | Pos _ -> ()
            | Neg a -> need_bound a.args
            | Eq (t1, t2) | Neq (t1, t2) | Lt (t1, t2) | Le (t1, t2) ->
              if has_anon [ t1; t2 ] then unsafe ();
              need_bound [ t1; t2 ])
          body)
    clauses

(* Stratum numbers by relaxation; a negative cycle makes some number exceed
   the number of predicates, which cannot happen in a stratified program. *)
let stratify clauses : (string, int) Hashtbl.t =
  let s = Hashtbl.create 16 in
  let preds = ref [] in
  let note p = if not (Hashtbl.mem s p) then (Hashtbl.replace s p 0; preds := p :: !preds) in
  List.iter (fun c -> List.iter (fun a -> note a.pred) (atoms_of_clause c)) clauses;
  let npreds = List.length !preds in
  let edges =
    List.concat_map
      (function
        | Rule (h, body) ->
          List.filter_map
            (function
              | Pos a -> Some (h.pred, a.pred, 0)
              | Neg a -> Some (h.pred, a.pred, 1)
              | _ -> None)
            body
        | _ -> [])
      clauses
  in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter
      (fun (h, q, w) ->
         let need = Hashtbl.find s q + w in
         if Hashtbl.find s h < need then begin
           if need > npreds then raise (Static_error Unstratifiable);
           Hashtbl.replace s h need;
           changed := true
         end)
      edges
  done;
  s

(* ---------- Evaluation (section 5) ---------- *)

module Tuple = struct
  type t = value list
  let compare = List.compare compare_value
end

module TS = Set.Make (Tuple)

let db : (string, TS.t) Hashtbl.t = Hashtbl.create 64
let get p = Option.value (Hashtbl.find_opt db p) ~default:TS.empty

let add p t =
  let cur = get p in
  if TS.mem t cur then false else (Hashtbl.replace db p (TS.add t cur); true)

type env = (string * value) list

let rec match_args (env : env) args tuple : env option =
  match args, tuple with
  | [], [] -> Some env
  | Anon :: ar, _ :: tr -> match_args env ar tr
  | Const c :: ar, v :: tr -> if equal_value c v then match_args env ar tr else None
  | Var x :: ar, v :: tr -> (
      match List.assoc_opt x env with
      | Some v' -> if equal_value v v' then match_args env ar tr else None
      | None -> match_args ((x, v) :: env) ar tr)
  | _ -> failwith "arity mismatch after arity check"

let value_of env = function
  | Const c -> c
  | Var x -> List.assoc x env
  | Anon -> failwith "anonymous variable where a value is needed"

let filter_holds env = function
  | Pos _ -> true
  | Neg a ->
    (* instantiate named variables; Anon stays a wildcard *)
    let pattern = List.map (function Var x -> Const (List.assoc x env) | t -> t) a.args in
    not (TS.exists (fun t -> match_args [] pattern t <> None) (get a.pred))
  | Eq (t1, t2) -> equal_value (value_of env t1) (value_of env t2)
  | Neq (t1, t2) -> not (equal_value (value_of env t1) (value_of env t2))
  | Lt (t1, t2) -> compare_value (value_of env t1) (value_of env t2) < 0
  | Le (t1, t2) -> compare_value (value_of env t1) (value_of env t2) <= 0

let fire (h, body) : value list list =
  let positives = List.filter_map (function Pos a -> Some a | _ -> None) body in
  let results = ref [] in
  let rec solve env = function
    | [] ->
      if List.for_all (filter_holds env) body then
        results := List.map (value_of env) h.args :: !results
    | a :: rest ->
      TS.iter
        (fun t -> match match_args env a.args t with
           | Some env' -> solve env' rest
           | None -> ())
        (get a.pred)
  in
  solve [] positives;
  !results

let evaluate clauses strata =
  List.iter (function Fact a -> ignore (add a.pred (List.map (value_of []) a.args)) | _ -> ()) clauses;
  let rules = List.filter_map (function Rule (h, b) -> Some (h, b) | _ -> None) clauses in
  let maxs = Hashtbl.fold (fun _ v m -> max v m) strata 0 in
  for i = 0 to maxs do
    let mine = List.filter (fun (h, _) -> Hashtbl.find strata h.pred = i) rules in
    let changed = ref true in
    while !changed do
      changed := false;
      List.iter
        (fun ((h, _) as r) ->
           let derived = fire r in
           List.iter (fun t -> if add h.pred t then changed := true) derived)
        mine
    done
  done

(* ---------- Output (section 6) ---------- *)

let show_value = function
  | Int k -> string_of_int k
  | Sym s -> s
  | Str s ->
    let b = Buffer.create (String.length s + 2) in
    Buffer.add_char b '"';
    String.iter (fun c -> if c = '"' || c = '\\' then Buffer.add_char b '\\'; Buffer.add_char b c) s;
    Buffer.add_char b '"';
    Buffer.contents b
let show_term = function Const c -> show_value c | Var v -> v | Anon -> "_"

let show_atom a =
  if a.args = [] then a.pred
  else a.pred ^ "(" ^ String.concat ", " (List.map show_term a.args) ^ ")"

let answer buf (counting, a) =
  Buffer.add_string buf ((if counting then "?- count " else "?- ") ^ show_atom a ^ ".\n");
  let vars =
    List.fold_left (fun acc v -> if List.mem v acc then acc else acc @ [ v ]) [] (vars_of_terms a.args)
  in
  let answers =
    TS.fold
      (fun t acc -> match match_args [] a.args t with
         | Some env -> TS.add (List.map (fun v -> List.assoc v env) vars) acc
         | None -> acc)
      (get a.pred) TS.empty
  in
  if counting then
    Buffer.add_string buf (Printf.sprintf "count = %d\n" (TS.cardinal answers))
  else if vars = [] then Buffer.add_string buf (if TS.is_empty answers then "no\n" else "yes\n")
  else if TS.is_empty answers then Buffer.add_string buf "no\n"
  else
    TS.iter
      (fun tuple ->
         let parts = List.map2 (fun v x -> v ^ " = " ^ show_value x) vars tuple in
         Buffer.add_string buf (String.concat ", " parts ^ "\n"))
      answers

let () =
  let input = In_channel.input_all stdin in
  match
    let clauses = parse (tokenize input) in
    check_arity clauses;
    check_defined clauses;
    check_safety clauses;
    let strata = stratify clauses in
    (clauses, strata)
  with
  | exception Static_error c ->
    print_string ("error: " ^ category_name c ^ "\n");
    exit 1
  | clauses, strata ->
    evaluate clauses strata;
    let buf = Buffer.create 1024 in
    List.iter (function Query (c, a) -> answer buf (c, a) | _ -> ()) clauses;
    print_string (Buffer.contents buf);
    exit 0
