type value = I of int | S of string | Q of string
type term = C of value | V of string | A
type atom = { p : string; args : term list }
type lit = Pos of atom | Neg of atom | Eq of term * term | Neq of term * term
         | Lt of term * term | Le of term * term
type clause = Fact of atom | Rule of atom * lit list | Query of atom * bool
type tok = LOWER of string | NOT | UPPER of string | ANON | INT of int
         | LP | RP | COMMA | DOT | IF | QRY | EQ | NEQ
         | STR of string | LT | LE | COUNT

exception Parse
exception Static of string

let cmp_val a b = match a, b with
  | I x, I y -> compare x y
  | I _, _ -> -1
  | _, I _ -> 1
  | S _, Q _ -> -1
  | Q _, S _ -> 1
  | S x, S y -> compare x y
  | Q x, Q y -> compare x y

let lex (s : string) : tok array =
  let n = String.length s in
  let out = ref [] in
  let isl c = c >= 'a' && c <= 'z' and isu c = c >= 'A' && c <= 'Z'
  and isd c = c >= '0' && c <= '9' in
  let isw c = isl c || isu c || isd c || c = '_' in
  let i = ref 0 in
  let push t = out := t :: !out in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end else if isl c || isu c then begin
      let j = ref !i in
      while !j < n && isw s.[!j] do incr j done;
      let w = String.sub s !i (!j - !i) in
      push (if isu c then UPPER w else if w = "not" then NOT else if w = "count" then COUNT else LOWER w);
      i := !j
    end else if c = '_' then begin
      if !i + 1 < n && isw s.[!i + 1] then raise Parse;
      push ANON; incr i
    end else if isd c then begin
      let j = ref !i in
      while !j < n && isd s.[!j] do incr j done;
      if !j - !i > 18 then raise Parse;
      push (INT (int_of_string (String.sub s !i (!j - !i))));
      i := !j
    end else if c = '"' then begin
      let b = Buffer.create 16 in
      let j = ref (!i + 1) in
      let fin = ref false in
      while not !fin do
        if !j >= n then raise Parse;
        let d = s.[!j] in
        if d = '"' then (fin := true; incr j)
        else if d = '\n' then raise Parse
        else if d = '\\' then begin
          if !j + 1 >= n then raise Parse;
          (match s.[!j + 1] with
           | '"' -> Buffer.add_char b '"' | '\\' -> Buffer.add_char b '\\'
           | _ -> raise Parse);
          j := !j + 2
        end else (Buffer.add_char b d; incr j)
      done;
      push (STR (Buffer.contents b));
      i := !j
    end else begin
      let nx = if !i + 1 < n then s.[!i + 1] else ' ' in
      (match c with
       | '(' -> push LP | ')' -> push RP | ',' -> push COMMA | '.' -> push DOT
       | '=' -> push EQ
       | '<' when nx = '=' -> push LE; incr i
       | '<' -> push LT
       | ':' when nx = '-' -> push IF; incr i
       | '?' when nx = '-' -> push QRY; incr i
       | '!' when nx = '=' -> push NEQ; incr i
       | _ -> raise Parse);
      incr i
    end
  done;
  Array.of_list (List.rev !out)

let parse (toks : tok array) : clause list =
  let n = Array.length toks in
  let pos = ref 0 in
  let peek () = if !pos < n then Some toks.(!pos) else None in
  let peek2 () = if !pos + 1 < n then Some toks.(!pos + 1) else None in
  let adv () = incr pos in
  let expect t = if peek () = Some t then adv () else raise Parse in
  let term () = match peek () with
    | Some (LOWER s) -> adv (); C (S s)
    | Some (INT k) -> adv (); C (I k)
    | Some (STR s) -> adv (); C (Q s)
    | Some (UPPER s) -> adv (); V s
    | Some ANON -> adv (); A
    | _ -> raise Parse in
  let atom () = match peek () with
    | Some (LOWER p) ->
      adv ();
      if peek () = Some LP then begin
        adv ();
        let first = term () in
        let args = ref [first] in
        while peek () = Some COMMA do adv (); args := term () :: !args done;
        expect RP;
        { p; args = List.rev !args }
      end else { p; args = [] }
    | _ -> raise Parse in
  let lit () = match peek () with
    | Some NOT -> adv (); Neg (atom ())
    | Some (LOWER _) when (peek2 () <> Some EQ && peek2 () <> Some NEQ && peek2 () <> Some LT && peek2 () <> Some LE) -> Pos (atom ())
    | _ ->
      let a = term () in
      (match peek () with
       | Some EQ -> adv (); Eq (a, term ())
       | Some NEQ -> adv (); Neq (a, term ())
       | Some LT -> adv (); Lt (a, term ())
       | Some LE -> adv (); Le (a, term ())
       | _ -> raise Parse) in
  let clauses = ref [] in
  while !pos < n do
    if peek () = Some QRY then begin
      adv ();
      let c = (peek () = Some COUNT) in
      if c then adv ();
      let a = atom () in expect DOT; clauses := Query (a, c) :: !clauses
    end else begin
      let h = atom () in
      match peek () with
      | Some DOT -> adv (); clauses := Fact h :: !clauses
      | Some IF ->
        adv ();
        let l = ref [lit ()] in
        while peek () = Some COMMA do adv (); l := lit () :: !l done;
        expect DOT;
        clauses := Rule (h, List.rev !l) :: !clauses
      | _ -> raise Parse
    end
  done;
  List.rev !clauses

(* static checks *)
let vars_of_terms ts = List.filter_map (function V s -> Some s | _ -> None) ts
let has_anon ts = List.exists (fun t -> t = A) ts

let check clauses =
  let ar = Hashtbl.create 16 in
  let arity_bad = ref false in
  let note (a : atom) =
    let k = List.length a.args in
    match Hashtbl.find_opt ar a.p with
    | None -> Hashtbl.add ar a.p k
    | Some k' -> if k <> k' then arity_bad := true in
  List.iter (function
    | Fact a | Query (a, _) -> note a
    | Rule (h, b) -> note h;
      List.iter (function Pos a | Neg a -> note a | _ -> ()) b) clauses;
  if !arity_bad then raise (Static "arity");
  let defd = Hashtbl.create 16 in
  List.iter (function
    | Fact a | Rule (a, _) -> Hashtbl.replace defd a.p ()
    | _ -> ()) clauses;
  let undef = ref false in
  let chk (a : atom) = if not (Hashtbl.mem defd a.p) then undef := true in
  List.iter (function
    | Query (a, _) -> chk a
    | Rule (_, b) -> List.iter (function Pos a | Neg a -> chk a | _ -> ()) b
    | _ -> ()) clauses;
  if !undef then raise (Static "undefined");
  let unsafe = ref false in
  List.iter (function
    | Fact a -> if List.exists (fun t -> match t with V _ | A -> true | _ -> false) a.args then unsafe := true
    | Query _ -> ()
    | Rule (h, b) ->
      if has_anon h.args then unsafe := true;
      let posv = List.concat_map (function Pos a -> vars_of_terms a.args | _ -> []) b in
      let need = ref (vars_of_terms h.args) in
      List.iter (function
        | Neg a -> need := vars_of_terms a.args @ !need
        | Eq (x, y) | Neq (x, y) | Lt (x, y) | Le (x, y) ->
          if has_anon [x; y] then unsafe := true;
          need := vars_of_terms [x; y] @ !need
        | Pos _ -> ()) b;
      if List.exists (fun v -> not (List.mem v posv)) !need then unsafe := true) clauses;
  if !unsafe then raise (Static "unsafe");
  (* stratification *)
  let edges = ref [] in
  List.iter (function
    | Rule (h, b) -> List.iter (function
        | Pos a -> edges := (h.p, a.p, false) :: !edges
        | Neg a -> edges := (h.p, a.p, true) :: !edges
        | _ -> ()) b
    | _ -> ()) clauses;
  let adj = Hashtbl.create 16 in
  List.iter (fun (h, q, _) -> Hashtbl.add adj h q) !edges;
  let reach src dst =
    let seen = Hashtbl.create 16 in
    let rec go x =
      if x = dst then true
      else if Hashtbl.mem seen x then false
      else (Hashtbl.add seen x (); List.exists go (Hashtbl.find_all adj x)) in
    go src in
  if List.exists (fun (h, q, neg) -> neg && reach q h) !edges then raise (Static "unstratifiable");
  let st = Hashtbl.create 16 in
  let get p = try Hashtbl.find st p with Not_found -> 0 in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun (h, q, neg) ->
      let r = get q + (if neg then 1 else 0) in
      if get h < r then (Hashtbl.replace st h r; changed := true)) !edges
  done;
  get

(* evaluation *)
type rel = {
  tbl : (value array, unit) Hashtbl.t;
  mutable all : value array list;
  idx : (int * value, value array list) Hashtbl.t;
}
let rels : (string, rel) Hashtbl.t = Hashtbl.create 16
let get_rel p = match Hashtbl.find_opt rels p with
  | Some r -> r
  | None ->
    let r = { tbl = Hashtbl.create 64; all = []; idx = Hashtbl.create 64 } in
    Hashtbl.add rels p r; r
let add_fact r (t : value array) =
  if Hashtbl.mem r.tbl t then false
  else begin
    Hashtbl.add r.tbl t ();
    r.all <- t :: r.all;
    Array.iteri (fun i v ->
      let k = (i, v) in
      let l = try Hashtbl.find r.idx k with Not_found -> [] in
      Hashtbl.replace r.idx k (t :: l)) t;
    true
  end

type cterm = CC of value | VV of int | AA
type clit = CPos of string * cterm array | CNeg of string * cterm array
          | CEq of cterm * cterm | CNeq of cterm * cterm
          | CLt of cterm * cterm | CLe of cterm * cterm
type crule = { head : string; hargs : cterm array; body : clit array; nv : int }

let compile_rule (h : atom) (b : lit list) : crule =
  let tbl = Hashtbl.create 8 in
  let ct = function
    | C v -> CC v | A -> AA
    | V s -> (match Hashtbl.find_opt tbl s with
        | Some i -> VV i
        | None -> let i = Hashtbl.length tbl in Hashtbl.add tbl s i; VV i) in
  let cargs a = Array.of_list (List.map ct a) in
  let pos = List.filter_map (function Pos a -> Some (CPos (a.p, cargs a.args)) | _ -> None) b in
  let rest = List.filter_map (function
    | Pos _ -> None
    | Neg a -> Some (CNeg (a.p, cargs a.args))
    | Eq (x, y) -> let x = ct x in Some (CEq (x, ct y))
    | Neq (x, y) -> let x = ct x in Some (CNeq (x, ct y))
    | Lt (x, y) -> let x = ct x in Some (CLt (x, ct y))
    | Le (x, y) -> let x = ct x in Some (CLe (x, ct y))) b in
  let ha = cargs h.args in
  { head = h.p; hargs = ha; body = Array.of_list (pos @ rest); nv = Hashtbl.length tbl }

let candidates r (args : cterm array) (env : value option array) =
  let n = Array.length args in
  let rec find i =
    if i >= n then r.all
    else match args.(i) with
      | CC v -> (try Hashtbl.find r.idx (i, v) with Not_found -> [])
      | VV k -> (match env.(k) with
          | Some v -> (try Hashtbl.find r.idx (i, v) with Not_found -> [])
          | None -> find (i + 1))
      | AA -> find (i + 1) in
  find 0

(* try to match tuple against args; extends env; returns bound list or None *)
let unify args env (t : value array) =
  let n = Array.length args in
  let bound = ref [] in
  let ok = ref true in
  let i = ref 0 in
  while !ok && !i < n do
    (match args.(!i) with
     | AA -> ()
     | CC v -> if cmp_val v t.(!i) <> 0 then ok := false
     | VV k -> (match env.(k) with
         | Some v -> if cmp_val v t.(!i) <> 0 then ok := false
         | None -> env.(k) <- Some t.(!i); bound := k :: !bound));
    incr i
  done;
  if !ok then Some !bound
  else (List.iter (fun k -> env.(k) <- None) !bound; None)

let value_of env = function
  | CC v -> v
  | VV k -> (match env.(k) with Some v -> v | None -> failwith "unbound")
  | AA -> failwith "anon"

let solve (r : crule) (dpos : int) (delta : value array list) (emit : value array -> unit) =
  let env = Array.make (max r.nv 1) None in
  let nb = Array.length r.body in
  let rec go i =
    if i >= nb then emit (Array.map (value_of env) r.hargs)
    else match r.body.(i) with
      | CPos (p, args) ->
        let cands = if i = dpos then delta else candidates (get_rel p) args env in
        List.iter (fun t ->
          match unify args env t with
          | Some bound -> go (i + 1); List.iter (fun k -> env.(k) <- None) bound
          | None -> ()) cands
      | CNeg (p, args) ->
        let cands = candidates (get_rel p) args env in
        let found = List.exists (fun t ->
          match unify args env t with
          | Some bound -> List.iter (fun k -> env.(k) <- None) bound; true
          | None -> false) cands in
        if not found then go (i + 1)
      | CEq (a, b) -> if cmp_val (value_of env a) (value_of env b) = 0 then go (i + 1)
      | CNeq (a, b) -> if cmp_val (value_of env a) (value_of env b) <> 0 then go (i + 1)
      | CLt (a, b) -> if cmp_val (value_of env a) (value_of env b) < 0 then go (i + 1)
      | CLe (a, b) -> if cmp_val (value_of env a) (value_of env b) <= 0 then go (i + 1) in
  go 0

let string_of_value = function I n -> string_of_int n | S s -> s
  | Q s ->
    let b = Buffer.create 16 in
    Buffer.add_char b '"';
    String.iter (fun c -> if c = '"' || c = '\\' then Buffer.add_char b '\\'; Buffer.add_char b c) s;
    Buffer.add_char b '"'; Buffer.contents b
let string_of_term = function C v -> string_of_value v | V s -> s | A -> "_"

let () =
  set_binary_mode_in stdin true;
  let input = In_channel.input_all stdin in
  let fail cat = print_string ("error: " ^ cat ^ "\n"); exit 1 in
  let clauses = try parse (lex input) with Parse -> fail "parse" in
  let strat = try check clauses with Static c -> fail c in
  let rules = ref [] in
  List.iter (function
    | Fact a ->
      let t = Array.of_list (List.map (function C v -> v | _ -> assert false) a.args) in
      ignore (add_fact (get_rel a.p) t)
    | Rule (h, b) -> rules := compile_rule h b :: !rules
    | Query _ -> ()) clauses;
  let rules = List.rev !rules in
  let k = List.fold_left (fun m r -> max m (strat r.head)) 0 rules in
  for i = 0 to k do
    let rs = List.filter (fun r -> strat r.head = i) rules in
    let in_stratum p = strat p = i in
    let newd = Hashtbl.create 16 in
    let emit_to tbl r t =
      if add_fact (get_rel r.head) t then begin
        let l = try Hashtbl.find tbl r.head with Not_found -> [] in
        Hashtbl.replace tbl r.head (t :: l)
      end in
    List.iter (fun r -> solve r (-1) [] (emit_to newd r)) rs;
    let delta = ref newd in
    while Hashtbl.length !delta > 0 do
      let nd = Hashtbl.create 16 in
      List.iter (fun r ->
        Array.iteri (fun j l ->
          match l with
          | CPos (p, _) when in_stratum p ->
            (match Hashtbl.find_opt !delta p with
             | Some d -> solve r j d (emit_to nd r)
             | None -> ())
          | _ -> ()) r.body) rs;
      delta := nd
    done
  done;
  let buf = Buffer.create 1024 in
  List.iter (function
    | Query (a, cnt) ->
      Buffer.add_string buf (if cnt then "?- count " ^ a.p else "?- " ^ a.p);
      if a.args <> [] then
        Buffer.add_string buf ("(" ^ String.concat ", " (List.map string_of_term a.args) ^ ")");
      Buffer.add_string buf ".\n";
      let vars = ref [] in
      List.iter (function V s when not (List.mem s !vars) -> vars := !vars @ [s] | _ -> ()) a.args;
      let vars = !vars in
      let idx s = let rec f i = function [] -> -1 | x :: r -> if x = s then i else f (i + 1) r in f 0 vars in
      let nv = List.length vars in
      let args = Array.of_list (List.map (function C v -> CC v | V s -> VV (idx s) | A -> AA) a.args) in
      let env = Array.make (max nv 1) None in
      let res = ref [] in
      List.iter (fun t ->
        match unify args env t with
        | Some bound ->
          res := List.map (fun i -> match env.(i) with Some v -> v | None -> assert false)
              (List.init nv (fun i -> i)) :: !res;
          List.iter (fun k -> env.(k) <- None) bound
        | None -> ()) (get_rel a.p).all;
      if cnt then begin
        let k = if nv = 0 then (if !res <> [] then 1 else 0)
          else List.length (List.sort_uniq compare !res) in
        Buffer.add_string buf (Printf.sprintf "count = %d\n" k)
      end else if nv = 0 then
        Buffer.add_string buf (if !res <> [] then "yes\n" else "no\n")
      else begin
        let rec cmpl x y = match x, y with
          | [], [] -> 0 | [], _ -> -1 | _, [] -> 1
          | a :: xs, b :: ys -> let c = cmp_val a b in if c <> 0 then c else cmpl xs ys in
        let l = List.sort_uniq cmpl !res in
        if l = [] then Buffer.add_string buf "no\n"
        else List.iter (fun tup ->
            Buffer.add_string buf
              (String.concat ", " (List.map2 (fun n v -> n ^ " = " ^ string_of_value v) vars tup));
            Buffer.add_char buf '\n') l
      end
    | _ -> ()) clauses;
  print_string (Buffer.contents buf)
