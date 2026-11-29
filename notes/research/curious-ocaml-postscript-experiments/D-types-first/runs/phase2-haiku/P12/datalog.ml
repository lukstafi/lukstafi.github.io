type value = I of int | S of string | Str of string
let rank = function I _ -> 0 | S _ -> 1 | Str _ -> 2
let vcmp a b = match a, b with
  | I x, I y -> compare x y
  | S x, S y | Str x, Str y -> compare x y
  | _ -> compare (rank a) (rank b)
let vstr = function
  | I n -> string_of_int n
  | S s -> s
  | Str s ->
    let b = Buffer.create (String.length s + 2) in
    Buffer.add_char b '"';
    String.iter (fun c ->
      if c = '"' || c = '\\' then Buffer.add_char b '\\';
      Buffer.add_char b c) s;
    Buffer.add_char b '"';
    Buffer.contents b

type tok = LOWER of string | NOT | UPPER of string | ANON | INT of int
  | LP | RP | COMMA | DOT | IMPL | QUERY | EQ | NEQ
  | STRING of string | COUNT | LT | LE

exception Parse
exception Static of string

type term = TC of value | TV of string | TA
type atom = { pred : string; args : term list }
type cop = Eq | Ne | Lt | Le
let cmp_holds op c = match op with
  | Eq -> c = 0 | Ne -> c <> 0 | Lt -> c < 0 | Le -> c <= 0
type lit = Pos of atom | Neg of atom | Cmp of cop * term * term
type clause = Fact of atom | Rule of atom * lit list | Q of bool * atom (* true: counting *)

let read_all () =
  let b = Buffer.create 4096 in
  let chunk = Bytes.create 65536 in
  let rec loop () =
    let k = input stdin chunk 0 (Bytes.length chunk) in
    if k > 0 then (Buffer.add_subbytes b chunk 0 k; loop ()) in
  loop ();
  Buffer.contents b

let lex s =
  let n = String.length s in
  let toks = ref [] in
  let add t = toks := t :: !toks in
  let is_l c = c >= 'a' && c <= 'z' and is_u c = c >= 'A' && c <= 'Z'
  and is_d c = c >= '0' && c <= '9' in
  let is_w c = is_l c || is_u c || is_d c || c = '_' in
  let i = ref 0 in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end else if is_l c || is_u c then begin
      let j = ref !i in
      while !j < n && (is_l s.[!j] || is_u s.[!j] || is_d s.[!j] || s.[!j] = '_') do incr j done;
      let w = String.sub s !i (!j - !i) in
      add (if is_u c then UPPER w else if w = "not" then NOT
           else if w = "count" then COUNT else LOWER w);
      i := !j
    end else if c = '_' then begin
      if !i + 1 < n && is_w s.[!i+1] then raise Parse;
      add ANON; incr i
    end else if is_d c then begin
      let j = ref !i in
      while !j < n && is_d s.[!j] do incr j done;
      if !j - !i > 18 then raise Parse;
      add (INT (int_of_string (String.sub s !i (!j - !i))));
      i := !j
    end else if c = '"' then begin
      let b = Buffer.create 16 in
      let j = ref (!i + 1) in
      let fin = ref false in
      while not !fin do
        if !j >= n then raise Parse;
        let d = s.[!j] in
        if d = '\n' then raise Parse
        else if d = '"' then (fin := true; incr j)
        else if d = '\\' then begin
          if !j + 1 >= n then raise Parse;
          let e = s.[!j+1] in
          if e = '"' || e = '\\' then (Buffer.add_char b e; j := !j + 2)
          else raise Parse
        end else (Buffer.add_char b d; incr j)
      done;
      add (STRING (Buffer.contents b));
      i := !j
    end else begin
      let nx = if !i + 1 < n then s.[!i+1] else ' ' in
      (match c with
       | '(' -> add LP; incr i
       | ')' -> add RP; incr i
       | ',' -> add COMMA; incr i
       | '.' -> add DOT; incr i
       | '=' -> add EQ; incr i
       | ':' when nx = '-' -> add IMPL; i := !i + 2
       | '?' when nx = '-' -> add QUERY; i := !i + 2
       | '!' when nx = '=' -> add NEQ; i := !i + 2
       | '<' when nx = '=' -> add LE; i := !i + 2
       | '<' -> add LT; incr i
       | _ -> raise Parse)
    end
  done;
  Array.of_list (List.rev !toks)

let parse toks =
  let n = Array.length toks in
  let p = ref 0 in
  let peek () = if !p < n then Some toks.(!p) else None in
  let peek2 () = if !p + 1 < n then Some toks.(!p+1) else None in
  let next () = if !p < n then (let t = toks.(!p) in incr p; t) else raise Parse in
  let expect t = if next () <> t then raise Parse in
  let term () = match next () with
    | LOWER s -> TC (S s) | INT k -> TC (I k) | STRING s -> TC (Str s)
    | UPPER s -> TV s | ANON -> TA
    | _ -> raise Parse in
  let atom () = match next () with
    | LOWER name ->
      if peek () = Some LP then begin
        incr p;
        let first = term () in
        let rec more acc = match next () with
          | COMMA -> more (term () :: acc)
          | RP -> List.rev acc
          | _ -> raise Parse in
        { pred = name; args = more [first] }
      end else { pred = name; args = [] }
    | _ -> raise Parse in
  let lit () = match peek (), peek2 () with
    | Some NOT, _ -> incr p; Neg (atom ())
    | Some (LOWER _), Some (EQ | NEQ | LT | LE) | Some (INT _ | STRING _ | UPPER _ | ANON), _ ->
      let a = term () in
      let op = (match next () with
          | EQ -> Eq | NEQ -> Ne | LT -> Lt | LE -> Le | _ -> raise Parse) in
      let b = term () in Cmp (op, a, b)
    | _ -> Pos (atom ()) in
  let clauses = ref [] in
  while !p < n do
    (match peek () with
     | Some QUERY ->
       incr p;
       let counting = (peek () = Some COUNT) in
       if counting then incr p;
       let a = atom () in
       expect DOT;
       clauses := Q (counting, a) :: !clauses
     | _ ->
       let h = atom () in
       (match next () with
        | DOT -> clauses := Fact h :: !clauses
        | IMPL ->
          let first = lit () in
          let rec more acc = match next () with
            | COMMA -> more (lit () :: acc)
            | DOT -> List.rev acc
            | _ -> raise Parse in
          clauses := Rule (h, more [first]) :: !clauses
        | _ -> raise Parse))
  done;
  List.rev !clauses

let vars_of_terms ts = List.filter_map (function TV v -> Some v | _ -> None) ts
let has_anon ts = List.exists (fun t -> t = TA) ts

let check clauses =
  let ar = Hashtbl.create 16 in
  let arity_bad = ref false in
  let see a =
    let k = List.length a.args in
    match Hashtbl.find_opt ar a.pred with
    | None -> Hashtbl.add ar a.pred k
    | Some k' -> if k <> k' then arity_bad := true in
  List.iter (function
    | Fact a -> see a
    | Q (_, a) -> see a
    | Rule (h, body) -> see h;
      List.iter (function Pos a | Neg a -> see a | Cmp _ -> ()) body) clauses;
  if !arity_bad then raise (Static "arity");
  let defined = Hashtbl.create 16 in
  List.iter (function
    | Fact a -> Hashtbl.replace defined a.pred ()
    | Rule (h, _) -> Hashtbl.replace defined h.pred ()
    | Q _ -> ()) clauses;
  let undef = ref false in
  let need_def a = if not (Hashtbl.mem defined a.pred) then undef := true in
  List.iter (function
    | Fact _ -> ()
    | Q (_, a) -> need_def a
    | Rule (_, body) ->
      List.iter (function Pos a | Neg a -> need_def a | Cmp _ -> ()) body) clauses;
  if !undef then raise (Static "undefined");
  let unsafe = ref false in
  List.iter (function
    | Fact a -> if a.args <> [] && List.exists (fun t -> t <> TA && (match t with TC _ -> false | _ -> true)) a.args
                   || has_anon a.args then unsafe := true
    | Q _ -> ()
    | Rule (h, body) ->
      if has_anon h.args then unsafe := true;
      let posv = List.concat_map (function Pos a -> vars_of_terms a.args | _ -> []) body in
      let need = ref (vars_of_terms h.args) in
      List.iter (function
        | Neg a -> need := vars_of_terms a.args @ !need
        | Cmp (_, a, b) ->
          if has_anon [a; b] then unsafe := true;
          need := vars_of_terms [a; b] @ !need
        | Pos _ -> ()) body;
      if List.exists (fun v -> not (List.mem v posv)) !need then unsafe := true) clauses;
  if !unsafe then raise (Static "unsafe");
  (* stratification *)
  let names = Hashtbl.create 16 in
  Hashtbl.iter (fun k _ -> Hashtbl.replace names k (Hashtbl.length names)) ar;
  let m = Hashtbl.length names in
  let reach = Array.make_matrix m m false in
  let edges = ref [] in
  List.iter (function
    | Rule (h, body) ->
      let hi = Hashtbl.find names h.pred in
      List.iter (function
        | Pos a -> let q = Hashtbl.find names a.pred in
          reach.(hi).(q) <- true; edges := (hi, q, false) :: !edges
        | Neg a -> let q = Hashtbl.find names a.pred in
          reach.(hi).(q) <- true; edges := (hi, q, true) :: !edges
        | Cmp _ -> ()) body
    | _ -> ()) clauses;
  for i = 0 to m-1 do reach.(i).(i) <- true done;
  for k = 0 to m-1 do for i = 0 to m-1 do if reach.(i).(k) then
    for j = 0 to m-1 do if reach.(k).(j) then reach.(i).(j) <- true done done done;
  List.iter (fun (h, q, neg) -> if neg && reach.(q).(h) then raise (Static "unstratifiable")) !edges;
  let s = Array.make m 0 in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun (h, q, neg) ->
      let need = s.(q) + (if neg then 1 else 0) in
      if s.(h) < need then (s.(h) <- need; changed := true)) !edges
  done;
  (names, s)

(* evaluation *)
type rel = {
  mutable all : value array list;
  set : (value array, unit) Hashtbl.t;
  idx : (int * value, value array list ref) Hashtbl.t;
}
let rels : (string, rel) Hashtbl.t = Hashtbl.create 16
let get_rel p = match Hashtbl.find_opt rels p with
  | Some r -> r
  | None -> let r = { all = []; set = Hashtbl.create 64; idx = Hashtbl.create 64 } in
    Hashtbl.add rels p r; r
let add_fact r t =
  if Hashtbl.mem r.set t then false
  else begin
    Hashtbl.add r.set t ();
    r.all <- t :: r.all;
    Array.iteri (fun i v ->
      match Hashtbl.find_opt r.idx (i, v) with
      | Some l -> l := t :: !l
      | None -> Hashtbl.add r.idx (i, v) (ref [t])) t;
    true
  end

type cterm = C of value | V of int | A
type catom = { cp : string; ca : cterm array }
type crule = { head : catom; pos : catom list; neg : catom list;
               cmps : (cop * cterm * cterm) list; nvars : int }

let compile_rule (h, body) =
  let tbl = Hashtbl.create 8 in
  let ct = function
    | TC v -> C v | TA -> A
    | TV x -> (match Hashtbl.find_opt tbl x with
        | Some i -> V i
        | None -> let i = Hashtbl.length tbl in Hashtbl.add tbl x i; V i) in
  let ca a = { cp = a.pred; ca = Array.of_list (List.map ct a.args) } in
  let pos = ref [] and neg = ref [] and cmps = ref [] in
  List.iter (function
    | Pos a -> pos := ca a :: !pos
    | Neg a -> neg := ca a :: !neg
    | Cmp (b, x, y) -> let x = ct x in let y = ct y in cmps := (b, x, y) :: !cmps) body;
  let head = ca h in
  { head; pos = List.rev !pos; neg = List.rev !neg; cmps = List.rev !cmps; nvars = Hashtbl.length tbl }

let candidates env a r =
  let n = Array.length a.ca in
  let rec find i =
    if i >= n then r.all
    else match a.ca.(i) with
      | C v -> (match Hashtbl.find_opt r.idx (i, v) with Some l -> !l | None -> [])
      | V k -> (match env.(k) with
          | Some v -> (match Hashtbl.find_opt r.idx (i, v) with Some l -> !l | None -> [])
          | None -> find (i+1))
      | A -> find (i+1) in
  find 0

(* try to unify tuple with atom, binding vars; returns list of bound idxs or None *)
let unify env a t =
  let n = Array.length t in
  let bound = ref [] in
  let ok = ref true in
  let i = ref 0 in
  while !ok && !i < n do
    (match a.ca.(!i) with
     | A -> ()
     | C v -> if vcmp v t.(!i) <> 0 then ok := false
     | V k -> (match env.(k) with
         | Some v -> if vcmp v t.(!i) <> 0 then ok := false
         | None -> env.(k) <- Some t.(!i); bound := k :: !bound));
    incr i
  done;
  if !ok then Some !bound else (List.iter (fun k -> env.(k) <- None) !bound; None)

let eval_ct env = function
  | C v -> v | V k -> (match env.(k) with Some v -> v | None -> assert false) | A -> assert false

(* run rule; delta_pos: index of the positive atom reading from delta list *)
let run_rule r delta_pos delta emit =
  let env = Array.make (max 1 r.nvars) None in
  let finish () =
    let okn = List.for_all (fun a ->
      let rel = get_rel a.cp in
      not (List.exists (fun t -> match unify env a t with
          | Some b -> List.iter (fun k -> env.(k) <- None) b; true
          | None -> false) (candidates env a rel))) r.neg in
    if okn && List.for_all (fun (op, x, y) ->
        cmp_holds op (vcmp (eval_ct env x) (eval_ct env y))) r.cmps then
      emit r.head.cp (Array.map (eval_ct env) r.head.ca) in
  let rec go i atoms = match atoms with
    | [] -> finish ()
    | a :: rest ->
      let cands = if i = delta_pos then delta else candidates env a (get_rel a.cp) in
      List.iter (fun t -> match unify env a t with
        | Some b -> go (i+1) rest; List.iter (fun k -> env.(k) <- None) b
        | None -> ()) cands in
  go 0 r.pos

let () =
  set_binary_mode_in stdin true;
  let src = read_all () in
  let clauses =
    try parse (lex src) with Parse -> print_string "error: parse\n"; exit 1 in
  let (names, strata) =
    try check clauses with Static c -> Printf.printf "error: %s\n" c; exit 1 in
  let stratum p = strata.(Hashtbl.find names p) in
  List.iter (function
    | Fact a ->
      let t = Array.of_list (List.map (function TC v -> v | _ -> assert false) a.args) in
      ignore (add_fact (get_rel a.pred) t)
    | _ -> ()) clauses;
  let rules = List.filter_map (function
    | Rule (h, b) -> Some (stratum h.pred, compile_rule (h, b)) | _ -> None) clauses in
  let k = Array.fold_left max 0 strata in
  for i = 0 to k do
    let rs = List.filter_map (fun (s, r) -> if s = i then Some r else None) rules in
    let in_str p = stratum p = i in
    (* initial delta: all facts of stratum preds *)
    let delta : (string, value array list) Hashtbl.t = Hashtbl.create 8 in
    Hashtbl.iter (fun p r -> if in_str p then Hashtbl.replace delta p r.all) rels;
    let first = ref true in
    let continue = ref true in
    while !continue do
      let newd : (string, value array list) Hashtbl.t = Hashtbl.create 8 in
      let pending = ref [] in
      let emit p t = pending := (p, t) :: !pending in
      List.iter (fun r ->
        let rec_positions = List.mapi (fun j a -> (j, a)) r.pos
                            |> List.filter (fun (_, a) -> in_str a.cp) in
        if rec_positions = [] then (if !first then run_rule r (-1) [] emit)
        else List.iter (fun (j, a) ->
          let d = try Hashtbl.find delta a.cp with Not_found -> [] in
          if d <> [] then run_rule r j d emit) rec_positions) rs;
      first := false;
      List.iter (fun (p, t) ->
        if add_fact (get_rel p) t then
          Hashtbl.replace newd p (t :: (try Hashtbl.find newd p with Not_found -> []))) !pending;
      Hashtbl.reset delta;
      Hashtbl.iter (fun p l -> Hashtbl.replace delta p l) newd;
      continue := Hashtbl.length newd > 0
    done
  done;
  let out = Buffer.create 4096 in
  let tstr = function TC v -> vstr v | TV s -> s | TA -> "_" in
  let rec lc a b = match a, b with
    | [], [] -> 0 | x :: xs, y :: ys -> let c = vcmp x y in if c <> 0 then c else lc xs ys
    | _ -> 0 in
  List.iter (function
    | Q (counting, a) ->
      Buffer.add_string out ("?- " ^ (if counting then "count " else "") ^ a.pred);
      if a.args <> [] then
        Buffer.add_string out ("(" ^ String.concat ", " (List.map tstr a.args) ^ ")");
      Buffer.add_string out ".\n";
      let vars = ref [] in
      List.iter (function TV v -> if not (List.mem v !vars) then vars := !vars @ [v] | _ -> ()) a.args;
      let vars = !vars in
      let args = Array.of_list a.args in
      let results = ref [] in
      (match Hashtbl.find_opt rels a.pred with
       | None -> ()
       | Some r ->
         List.iter (fun t ->
           let b = Hashtbl.create 4 in
           let ok = ref true in
           Array.iteri (fun i term -> match term with
             | TA -> ()
             | TC v -> if vcmp v t.(i) <> 0 then ok := false
             | TV x -> (match Hashtbl.find_opt b x with
                 | Some v -> if vcmp v t.(i) <> 0 then ok := false
                 | None -> Hashtbl.add b x t.(i))) args;
           if !ok then results := List.map (fun x -> Hashtbl.find b x) vars :: !results) r.all);
      if counting then begin
        let n = if vars = [] then (if !results <> [] then 1 else 0)
          else List.length (List.sort_uniq lc !results) in
        Buffer.add_string out (Printf.sprintf "count = %d\n" n)
      end
      else if vars = [] then
        Buffer.add_string out (if !results <> [] then "yes\n" else "no\n")
      else if !results = [] then Buffer.add_string out "no\n"
      else begin
        let sorted = List.sort_uniq lc !results in
        List.iter (fun tup ->
          Buffer.add_string out
            (String.concat ", " (List.map2 (fun x v -> x ^ " = " ^ vstr v) vars tup));
          Buffer.add_char out '\n') sorted
      end
    | _ -> ()) clauses;
  print_string (Buffer.contents out)
