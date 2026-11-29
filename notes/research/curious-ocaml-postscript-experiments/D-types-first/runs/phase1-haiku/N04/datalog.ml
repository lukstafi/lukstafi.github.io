(* A Datalog interpreter. Reads a program on stdin, answers its queries on stdout.
   See SPEC.md. *)

exception Parse_error
exception Static of string

(* ---------- values and their order ---------- *)

type value = Int of int | Id of string

let cmp_value a b =
  match (a, b) with
  | Int x, Int y -> compare (x : int) y
  | Int _, Id _ -> -1
  | Id _, Int _ -> 1
  | Id x, Id y -> String.compare x y

let value_to_string = function Int n -> string_of_int n | Id s -> s

let compare_tuple (a : value array) (b : value array) =
  let n = Array.length a in
  let rec go i =
    if i >= n then 0
    else
      let c = cmp_value a.(i) b.(i) in
      if c <> 0 then c else go (i + 1)
  in
  go 0

(* ---------- lexer ---------- *)

type tok =
  | LOWER of string
  | NOT
  | UPPER of string
  | ANON
  | INT of int
  | LPAREN
  | RPAREN
  | COMMA
  | DOT
  | IF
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
  let peek k = if !i + k < n then s.[!i + k] else '\000' in
  let scan pred =
    let start = !i in
    while !i < n && pred s.[!i] do
      incr i
    done;
    String.sub s start (!i - start)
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
      let w = scan is_ident in
      push (if w = "not" then NOT else LOWER w)
    end
    else if is_upper c then push (UPPER (scan is_ident))
    else if c = '_' then begin
      if is_ident (peek 1) then raise Parse_error;
      incr i;
      push ANON
    end
    else if is_digit c then begin
      let d = scan is_digit in
      if String.length d > 18 then raise Parse_error;
      let v = ref 0 in
      String.iter (fun ch -> v := (!v * 10) + (Char.code ch - 48)) d;
      push (INT !v)
    end
    else begin
      match c with
      | '(' -> incr i; push LPAREN
      | ')' -> incr i; push RPAREN
      | ',' -> incr i; push COMMA
      | '.' -> incr i; push DOT
      | ':' when peek 1 = '-' -> i := !i + 2; push IF
      | '?' when peek 1 = '-' -> i := !i + 2; push QUERY
      | '=' -> incr i; push EQ
      | '!' when peek 1 = '=' -> i := !i + 2; push NEQ
      | _ -> raise Parse_error
    end
  done;
  push EOF;
  Array.of_list (List.rev !toks)

(* ---------- syntax tree and parser ---------- *)

type term = TConst of value | TVar of string | TAnon
type atom = { pred : string; args : term array }
type lit = Pos of atom | Neg of atom | Cmp of term * term * bool (* true: "=" *)
type clause = Fact of atom | Rule of atom * lit list | Query of atom

let parse_program (toks : tok array) : clause list =
  let pos = ref 0 in
  let cur () = toks.(!pos) in
  let next_is t = !pos + 1 < Array.length toks && toks.(!pos + 1) = t in
  let adv () = incr pos in
  let expect t = if cur () = t then adv () else raise Parse_error in
  let parse_term () =
    match cur () with
    | LOWER s -> adv (); TConst (Id s)
    | INT n -> adv (); TConst (Int n)
    | UPPER s -> adv (); TVar s
    | ANON -> adv (); TAnon
    | _ -> raise Parse_error
  in
  let parse_atom () =
    match cur () with
    | LOWER name ->
      adv ();
      if cur () = LPAREN then begin
        adv ();
        let args = ref [ parse_term () ] in
        while cur () = COMMA do
          adv ();
          args := parse_term () :: !args
        done;
        expect RPAREN;
        { pred = name; args = Array.of_list (List.rev !args) }
      end
      else { pred = name; args = [||] }
    | _ -> raise Parse_error
  in
  let parse_cmp () =
    let t1 = parse_term () in
    let eq =
      match cur () with
      | EQ -> adv (); true
      | NEQ -> adv (); false
      | _ -> raise Parse_error
    in
    let t2 = parse_term () in
    Cmp (t1, t2, eq)
  in
  let parse_literal () =
    match cur () with
    | NOT -> adv (); Neg (parse_atom ())
    | LOWER _ when next_is EQ || next_is NEQ -> parse_cmp ()
    | LOWER _ -> Pos (parse_atom ())
    | UPPER _ | ANON | INT _ -> parse_cmp ()
    | _ -> raise Parse_error
  in
  let parse_clause () =
    match cur () with
    | QUERY ->
      adv ();
      let a = parse_atom () in
      expect DOT;
      Query a
    | LOWER _ -> (
      let h = parse_atom () in
      match cur () with
      | DOT -> adv (); Fact h
      | IF ->
        adv ();
        let lits = ref [ parse_literal () ] in
        while cur () = COMMA do
          adv ();
          lits := parse_literal () :: !lits
        done;
        expect DOT;
        Rule (h, List.rev !lits)
      | _ -> raise Parse_error)
    | _ -> raise Parse_error
  in
  let clauses = ref [] in
  while cur () <> EOF do
    clauses := parse_clause () :: !clauses
  done;
  List.rev !clauses

(* ---------- static checks ---------- *)

(* Returns the arity of every predicate name. *)
let check_arity (clauses : clause list) : (string, int) Hashtbl.t =
  let ar = Hashtbl.create 16 in
  let see a =
    let k = Array.length a.args in
    match Hashtbl.find_opt ar a.pred with
    | None -> Hashtbl.add ar a.pred k
    | Some k' -> if k <> k' then raise (Static "arity")
  in
  List.iter
    (function
      | Fact a | Query a -> see a
      | Rule (h, lits) ->
        see h;
        List.iter (function Pos a | Neg a -> see a | Cmp _ -> ()) lits)
    clauses;
  ar

let check_safety (clauses : clause list) =
  let unsafe () = raise (Static "unsafe") in
  List.iter
    (function
      | Fact a ->
        if Array.exists (function TConst _ -> false | _ -> true) a.args then unsafe ()
      | Query _ -> ()
      | Rule (h, lits) ->
        if Array.exists (fun t -> t = TAnon) h.args then unsafe ();
        let positive = Hashtbl.create 8 in
        List.iter
          (function
            | Pos a ->
              Array.iter (function TVar s -> Hashtbl.replace positive s () | _ -> ()) a.args
            | _ -> ())
          lits;
        let check_var s = if not (Hashtbl.mem positive s) then unsafe () in
        Array.iter (function TVar s -> check_var s | _ -> ()) h.args;
        List.iter
          (function
            | Pos _ -> ()
            | Neg a -> Array.iter (function TVar s -> check_var s | _ -> ()) a.args
            | Cmp (t1, t2, _) ->
              List.iter
                (function
                  | TAnon -> unsafe ()
                  | TVar s -> check_var s
                  | TConst _ -> ())
                [ t1; t2 ])
          lits)
    clauses

(* Minimal stratification: level of each predicate name. *)
let stratify (clauses : clause list) (ar : (string, int) Hashtbl.t) =
  let nP = Hashtbl.length ar in
  let edges = ref [] in
  List.iter
    (function
      | Rule (h, lits) ->
        List.iter
          (function
            | Pos a -> edges := (h.pred, a.pred, false) :: !edges
            | Neg a -> edges := (h.pred, a.pred, true) :: !edges
            | Cmp _ -> ())
          lits
      | _ -> ())
    clauses;
  let lvl = Hashtbl.create 16 in
  Hashtbl.iter (fun p _ -> Hashtbl.replace lvl p 0) ar;
  let get p = Hashtbl.find lvl p in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter
      (fun (h, q, neg) ->
        let need = get q + if neg then 1 else 0 in
        if get h < need then begin
          if need > nP then raise (Static "unstratifiable");
          Hashtbl.replace lvl h need;
          changed := true
        end)
      !edges
  done;
  lvl

(* ---------- compiled rules ---------- *)

type src = SConst of value | SSlot of int

type cpos = {
  ppred : string;
  key_pos : int list;
  key_src : src list;
  binds : (int * int) list; (* (tuple position, slot) for first occurrences *)
  eqs : (int * int) list; (* tuple positions that must be equal *)
}

type cneg = { npred : string; nkey_pos : int list; nkey_src : src list }
type clit = CPos of cpos | CNeg of cneg | CCmp of src * src * bool

type crule = {
  head_pred : string;
  head_src : src array;
  nslots : int;
  body : clit array; (* positive atoms first, then negations and comparisons *)
  same : int list; (* body indices of positive atoms in the head's stratum *)
}

let compile_rule (level : string -> int) (h : atom) (lits : lit list) : crule =
  let slots = Hashtbl.create 8 in
  let slot name =
    match Hashtbl.find_opt slots name with
    | Some s -> s
    | None ->
      let s = Hashtbl.length slots in
      Hashtbl.add slots name s;
      s
  in
  let note = function TVar s -> ignore (slot s) | _ -> () in
  Array.iter note h.args;
  List.iter
    (function
      | Pos a | Neg a -> Array.iter note a.args
      | Cmp (t1, t2, _) -> note t1; note t2)
    lits;
  let nslots = Hashtbl.length slots in
  let bound = Array.make nslots false in
  let src_of = function
    | TConst v -> SConst v
    | TVar s -> SSlot (slot s)
    | TAnon -> raise (Static "unsafe")
  in
  let compile_pos (a : atom) =
    let key_pos = ref [] and key_src = ref [] in
    let binds = ref [] and eqs = ref [] in
    let first = Hashtbl.create 4 in
    Array.iteri
      (fun p t ->
        match t with
        | TAnon -> ()
        | TConst v ->
          key_pos := p :: !key_pos;
          key_src := SConst v :: !key_src
        | TVar name ->
          let s = slot name in
          if bound.(s) then begin
            key_pos := p :: !key_pos;
            key_src := SSlot s :: !key_src
          end
          else begin
            match Hashtbl.find_opt first s with
            | Some q -> eqs := (p, q) :: !eqs
            | None ->
              Hashtbl.add first s p;
              binds := (p, s) :: !binds
          end)
      a.args;
    List.iter (fun (_, s) -> bound.(s) <- true) !binds;
    CPos
      {
        ppred = a.pred;
        key_pos = List.rev !key_pos;
        key_src = List.rev !key_src;
        binds = List.rev !binds;
        eqs = List.rev !eqs;
      }
  in
  let compile_neg (a : atom) =
    let kp = ref [] and ks = ref [] in
    Array.iteri
      (fun p t ->
        match t with
        | TAnon -> ()
        | _ ->
          kp := p :: !kp;
          ks := src_of t :: !ks)
      a.args;
    CNeg { npred = a.pred; nkey_pos = List.rev !kp; nkey_src = List.rev !ks }
  in
  let positives = List.filter_map (function Pos a -> Some a | _ -> None) lits in
  let pos_c = List.rev (List.fold_left (fun acc a -> compile_pos a :: acc) [] positives) in
  let other_c =
    List.filter_map
      (function
        | Pos _ -> None
        | Neg a -> Some (compile_neg a)
        | Cmp (t1, t2, eq) -> Some (CCmp (src_of t1, src_of t2, eq)))
      lits
  in
  let body = Array.of_list (pos_c @ other_c) in
  let same = ref [] in
  Array.iteri
    (fun k c ->
      match c with
      | CPos p when level p.ppred = level h.pred -> same := k :: !same
      | _ -> ())
    body;
  {
    head_pred = h.pred;
    head_src = Array.map src_of h.args;
    nslots;
    body;
    same = !same;
  }

(* ---------- relations with lazily built, incrementally maintained indexes ---------- *)

type rel = {
  arity : int;
  set : (value array, unit) Hashtbl.t;
  mutable rows : value array list;
  mutable idx : (int list * (value list, value array) Hashtbl.t) list;
}

let new_rel arity = { arity; set = Hashtbl.create 64; rows = []; idx = [] }
let key_of pos (t : value array) = List.map (fun p -> t.(p)) pos

let get_index r pos =
  match List.assoc_opt pos r.idx with
  | Some tbl -> tbl
  | None ->
    let tbl = Hashtbl.create 64 in
    List.iter (fun t -> Hashtbl.add tbl (key_of pos t) t) r.rows;
    r.idx <- (pos, tbl) :: r.idx;
    tbl

(* Caller ensures t is not yet in r. *)
let rel_add r t =
  Hashtbl.replace r.set t ();
  r.rows <- t :: r.rows;
  List.iter (fun (pos, tbl) -> Hashtbl.add tbl (key_of pos t) t) r.idx

(* Tuples whose columns [pos] equal [keyvals]; all tuples when [pos] is empty. *)
let lookup r pos keyvals =
  if pos = [] then r.rows else Hashtbl.find_all (get_index r pos) keyvals

(* ---------- evaluation ---------- *)

(* Fire rule [cr] over the relations [rels]. If [dpos] is given, the positive
   atom at that body index reads from [delta] instead. Each derived head tuple
   goes to [emit]. *)
let eval_rule (rels : (string, rel) Hashtbl.t) (delta : (string, rel) Hashtbl.t)
    (cr : crule) (dpos : int option) (emit : value array -> unit) =
  let env = Array.make cr.nslots (Int 0) in
  let n = Array.length cr.body in
  let value_of = function SConst v -> v | SSlot s -> env.(s) in
  let rec go k =
    if k = n then emit (Array.map value_of cr.head_src)
    else
      match cr.body.(k) with
      | CPos p -> (
        let src_rel =
          if dpos = Some k then Hashtbl.find_opt delta p.ppred
          else Hashtbl.find_opt rels p.ppred
        in
        match src_rel with
        | None -> ()
        | Some r ->
          let cands = lookup r p.key_pos (List.map value_of p.key_src) in
          List.iter
            (fun t ->
              if List.for_all (fun (a, b) -> t.(a) = t.(b)) p.eqs then begin
                List.iter (fun (pos, s) -> env.(s) <- t.(pos)) p.binds;
                go (k + 1)
              end)
            cands)
      | CNeg q ->
        let r = Hashtbl.find rels q.npred in
        let found =
          match lookup r q.nkey_pos (List.map value_of q.nkey_src) with
          | [] -> false
          | _ -> true
        in
        if not found then go (k + 1)
      | CCmp (a, b, eq) -> if (value_of a = value_of b) = eq then go (k + 1)
  in
  go 0

(* Semi-naive evaluation of one stratum, starting from the current model. *)
let run_stratum (rels : (string, rel) Hashtbl.t) (rules : crule list) =
  let add_cand cand pred t =
    let tbl =
      match Hashtbl.find_opt cand pred with
      | Some x -> x
      | None ->
        let x = Hashtbl.create 64 in
        Hashtbl.add cand pred x;
        x
    in
    Hashtbl.replace tbl t ()
  in
  (* Insert the candidates that are new; return them as the next delta. *)
  let commit cand =
    let newd = Hashtbl.create 16 in
    Hashtbl.iter
      (fun pred tbl ->
        let r = Hashtbl.find rels pred in
        Hashtbl.iter
          (fun t () ->
            if not (Hashtbl.mem r.set t) then begin
              rel_add r t;
              let d =
                match Hashtbl.find_opt newd pred with
                | Some d -> d
                | None ->
                  let d = new_rel r.arity in
                  Hashtbl.add newd pred d;
                  d
              in
              rel_add d t
            end)
          tbl)
      cand;
    newd
  in
  let empty = Hashtbl.create 1 in
  let cand = Hashtbl.create 16 in
  List.iter (fun cr -> eval_rule rels empty cr None (add_cand cand cr.head_pred)) rules;
  let rec loop delta =
    if Hashtbl.length delta > 0 then begin
      let cand = Hashtbl.create 16 in
      List.iter
        (fun cr ->
          List.iter
            (fun k ->
              match cr.body.(k) with
              | CPos p when Hashtbl.mem delta p.ppred ->
                eval_rule rels delta cr (Some k) (add_cand cand cr.head_pred)
              | _ -> ())
            cr.same)
        rules;
      loop (commit cand)
    end
  in
  loop (commit cand)

(* ---------- answering queries ---------- *)

let term_str = function TConst v -> value_to_string v | TVar s -> s | TAnon -> "_"

let answer buf (rels : (string, rel) Hashtbl.t) (a : atom) =
  let n = Array.length a.args in
  let args = String.concat ", " (Array.to_list (Array.map term_str a.args)) in
  Buffer.add_string buf
    ("?- " ^ a.pred ^ (if n > 0 then "(" ^ args ^ ")" else "") ^ ".\n");
  (* distinct named variables in order of first occurrence *)
  let names = ref [] in
  Array.iter
    (function
      | TVar s -> if not (List.mem s !names) then names := s :: !names
      | _ -> ())
    a.args;
  let names = Array.of_list (List.rev !names) in
  let m = Array.length names in
  let index_of s =
    let r = ref (-1) in
    Array.iteri (fun i x -> if x = s then r := i) names;
    !r
  in
  let r = Hashtbl.find rels a.pred in
  let results = ref [] in
  List.iter
    (fun t ->
      let vals = Array.make m (Int 0) in
      let set = Array.make m false in
      let ok = ref true in
      Array.iteri
        (fun p term ->
          if !ok then
            match term with
            | TAnon -> ()
            | TConst v -> if t.(p) <> v then ok := false
            | TVar s ->
              let i = index_of s in
              if set.(i) then begin
                if vals.(i) <> t.(p) then ok := false
              end
              else begin
                set.(i) <- true;
                vals.(i) <- t.(p)
              end)
        a.args;
      if !ok then results := vals :: !results)
    r.rows;
  if m = 0 then Buffer.add_string buf (if !results <> [] then "yes\n" else "no\n")
  else begin
    let rs = List.sort_uniq compare_tuple !results in
    if rs = [] then Buffer.add_string buf "no\n"
    else
      List.iter
        (fun vals ->
          let parts =
            Array.to_list
              (Array.mapi (fun i v -> names.(i) ^ " = " ^ value_to_string v) vals)
          in
          Buffer.add_string buf (String.concat ", " parts);
          Buffer.add_char buf '\n')
        rs
  end

(* ---------- main ---------- *)

let read_all ic =
  let buf = Buffer.create 65536 in
  let chunk = Bytes.create 65536 in
  let rec loop () =
    let k = input ic chunk 0 65536 in
    if k > 0 then begin
      Buffer.add_subbytes buf chunk 0 k;
      loop ()
    end
  in
  loop ();
  Buffer.contents buf

let () =
  set_binary_mode_in stdin true;
  let input = read_all stdin in
  let fail cat =
    print_string ("error: " ^ cat ^ "\n");
    exit 1
  in
  let clauses =
    try parse_program (tokenize input) with Parse_error -> fail "parse"
  in
  let ar = try check_arity clauses with Static c -> fail c in
  (try check_safety clauses with Static c -> fail c);
  let lvl = try stratify clauses ar with Static c -> fail c in
  let level p = Hashtbl.find lvl p in
  let rels = Hashtbl.create 16 in
  Hashtbl.iter (fun p k -> Hashtbl.add rels p (new_rel k)) ar;
  let kmax = Hashtbl.fold (fun _ v acc -> max v acc) lvl 0 in
  let by_level = Array.make (kmax + 1) [] in
  List.iter
    (function
      | Fact a ->
        let r = Hashtbl.find rels a.pred in
        let t = Array.map (function TConst v -> v | _ -> assert false) a.args in
        if not (Hashtbl.mem r.set t) then rel_add r t
      | _ -> ())
    clauses;
  List.iter
    (function
      | Rule (h, lits) ->
        let cr = compile_rule level h lits in
        let i = level h.pred in
        by_level.(i) <- cr :: by_level.(i)
      | _ -> ())
    clauses;
  for i = 0 to kmax do
    run_stratum rels by_level.(i)
  done;
  let buf = Buffer.create 1024 in
  List.iter (function Query a -> answer buf rels a | _ -> ()) clauses;
  print_string (Buffer.contents buf);
  exit 0
