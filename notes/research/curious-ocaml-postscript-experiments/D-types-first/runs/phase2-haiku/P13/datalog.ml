exception Parse

type value = I of int | S of string | Str of string
type term = Const of value | Var of string | Anon
type atom = { p : string; args : term list }
type cop = Eq | Neq | Lt | Le
type lit = Pos of atom | Neg of atom | Cmp of cop * term * term
type clause = Fact of atom | Rule of atom * lit list | Query of atom | CQuery of atom

type tok = TLower of string | TNot | TCount | TUpper of string | TAnon | TInt of int
         | TStr of string | LP | RP | COMMA | DOT | IMPL | QRY | EQ | NEQ | LT | LE

let read_all () =
  let b = Buffer.create 4096 in
  (try while true do Buffer.add_channel b stdin 1 done with End_of_file -> ());
  Buffer.contents b

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_alnum c = is_lower c || is_upper c || is_digit c || c = '_'

let lex s =
  let n = String.length s in
  let toks = ref [] in
  let add t = toks := t :: !toks in
  let i = ref 0 in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end else if is_lower c || is_upper c then begin
      let j = ref !i in
      while !j < n && is_alnum s.[!j] do incr j done;
      let w = String.sub s !i (!j - !i) in
      i := !j;
      if is_upper c then add (TUpper w)
      else if w = "not" then add TNot
      else if w = "count" then add TCount
      else add (TLower w)
    end else if c = '_' then begin
      if !i + 1 < n && is_alnum s.[!i + 1] then raise Parse;
      add TAnon; incr i
    end else if is_digit c then begin
      let j = ref !i in
      while !j < n && is_digit s.[!j] do incr j done;
      if !j - !i > 18 then raise Parse;
      add (TInt (int_of_string (String.sub s !i (!j - !i))));
      i := !j
    end else if c = '"' then begin
      let b = Buffer.create 16 in
      let j = ref (!i + 1) in
      let closed = ref false in
      while not !closed do
        if !j >= n then raise Parse;
        let d = s.[!j] in
        if d = '"' then begin closed := true; incr j end
        else if d = '\n' then raise Parse
        else if d = '\\' then begin
          if !j + 1 < n && (s.[!j + 1] = '"' || s.[!j + 1] = '\\') then begin
            Buffer.add_char b s.[!j + 1]; j := !j + 2
          end else raise Parse
        end else begin
          Buffer.add_char b d; incr j
        end
      done;
      add (TStr (Buffer.contents b));
      i := !j
    end else begin
      let nx = if !i + 1 < n then s.[!i + 1] else ' ' in
      (match c with
       | '(' -> add LP; incr i
       | ')' -> add RP; incr i
       | ',' -> add COMMA; incr i
       | '.' -> add DOT; incr i
       | '=' -> add EQ; incr i
       | ':' when nx = '-' -> add IMPL; i := !i + 2
       | '?' when nx = '-' -> add QRY; i := !i + 2
       | '!' when nx = '=' -> add NEQ; i := !i + 2
       | '<' when nx = '=' -> add LE; i := !i + 2
       | '<' -> add LT; incr i
       | _ -> raise Parse)
    end
  done;
  Array.of_list (List.rev !toks)

let parse toks =
  let n = Array.length toks in
  let pos = ref 0 in
  let peek () = if !pos < n then Some toks.(!pos) else None in
  let peek2 () = if !pos + 1 < n then Some toks.(!pos + 1) else None in
  let adv () = incr pos in
  let expect t = if peek () = Some t then adv () else raise Parse in
  let term () =
    match peek () with
    | Some (TLower w) -> adv (); Const (S w)
    | Some (TInt k) -> adv (); Const (I k)
    | Some (TStr s) -> adv (); Const (Str s)
    | Some (TUpper w) -> adv (); Var w
    | Some TAnon -> adv (); Anon
    | _ -> raise Parse in
  let atom () =
    match peek () with
    | Some (TLower w) ->
      adv ();
      if peek () = Some LP then begin
        adv ();
        let first = term () in
        let l = ref [first] in
        while peek () = Some COMMA do adv (); l := term () :: !l done;
        expect RP;
        { p = w; args = List.rev !l }
      end else { p = w; args = [] }
    | _ -> raise Parse in
  let cmp_rest l =
    match peek () with
    | Some EQ -> adv (); let r = term () in Cmp (Eq, l, r)
    | Some NEQ -> adv (); let r = term () in Cmp (Neq, l, r)
    | Some LT -> adv (); let r = term () in Cmp (Lt, l, r)
    | Some LE -> adv (); let r = term () in Cmp (Le, l, r)
    | _ -> raise Parse in
  let literal () =
    match peek () with
    | Some TNot -> adv (); Neg (atom ())
    | Some (TLower w) ->
      (match peek2 () with
       | Some (EQ | NEQ | LT | LE) -> adv (); cmp_rest (Const (S w))
       | _ -> Pos (atom ()))
    | _ -> let l = term () in cmp_rest l in
  let clauses = ref [] in
  while !pos < n do
    if peek () = Some QRY then begin
      adv ();
      let counting = peek () = Some TCount in
      if counting then adv ();
      let a = atom () in
      expect DOT;
      clauses := (if counting then CQuery a else Query a) :: !clauses
    end else begin
      let h = atom () in
      match peek () with
      | Some DOT -> adv (); clauses := Fact h :: !clauses
      | Some IMPL ->
        adv ();
        let l = ref [literal ()] in
        while peek () = Some COMMA do adv (); l := literal () :: !l done;
        expect DOT;
        clauses := Rule (h, List.rev !l) :: !clauses
      | _ -> raise Parse
    end
  done;
  List.rev !clauses

let err cat = print_string ("error: " ^ cat ^ "\n"); exit 1

let vcmp a b = match a, b with
  | I x, I y -> compare x y
  | I _, _ -> -1
  | _, I _ -> 1
  | S x, S y | Str x, Str y -> compare x y
  | S _, Str _ -> -1
  | Str _, S _ -> 1

(* printing of a string value: quoted, with backslashes and quotes escaped *)
let quote s =
  let b = Buffer.create (String.length s + 2) in
  Buffer.add_char b '"';
  String.iter (fun c ->
      if c = '"' then Buffer.add_string b "\\\""
      else if c = '\\' then Buffer.add_string b "\\\\"
      else Buffer.add_char b c) s;
  Buffer.add_char b '"';
  Buffer.contents b

(* evaluation structures *)
type cterm = K of value | V of int | W
type catom = { cp : string; cargs : cterm array }
type clit = CNeg of catom | CCmp of cop * cterm * cterm
type crule = { head : catom; pos : catom list; rest : clit list; nvars : int }

type rel = { mutable all : value array list;
             set : (value array, unit) Hashtbl.t;
             idx : (value, value array list ref) Hashtbl.t array }

let new_rel ar = { all = []; set = Hashtbl.create 16;
                   idx = Array.init ar (fun _ -> Hashtbl.create 16) }

let add_tuple r t =
  if Hashtbl.mem r.set t then false
  else begin
    Hashtbl.add r.set t ();
    r.all <- t :: r.all;
    Array.iteri (fun k h ->
        match Hashtbl.find_opt h t.(k) with
        | Some l -> l := t :: !l
        | None -> Hashtbl.add h t.(k) (ref [t])) r.idx;
    true
  end

let unb = S "\000unbound"

let iter_matches rel (args : cterm array) env f =
  let n = Array.length args in
  let cands = ref rel.all in
  (try
     for k = 0 to n - 1 do
       let v = match args.(k) with
         | K v -> Some v
         | V i -> if env.(i) != unb then Some env.(i) else None
         | W -> None in
       match v with
       | Some v ->
         cands := (match Hashtbl.find_opt rel.idx.(k) v with Some l -> !l | None -> []);
         raise Exit
       | None -> ()
     done
   with Exit -> ());
  List.iter (fun t ->
      let bound = ref [] in
      let ok = ref true in
      let j = ref 0 in
      while !ok && !j < n do
        (match args.(!j) with
         | K v -> if t.(!j) <> v then ok := false
         | W -> ()
         | V i ->
           if env.(i) == unb then (env.(i) <- t.(!j); bound := i :: !bound)
           else if env.(i) <> t.(!j) then ok := false);
        incr j
      done;
      if !ok then f ();
      List.iter (fun i -> env.(i) <- unb) !bound) !cands

exception Found
let exists rel args env =
  try iter_matches rel args env (fun () -> raise Found); false
  with Found -> true

let () =
  let input = read_all () in
  let clauses = try parse (lex input) with Parse -> err "parse" in
  (* arity *)
  let ar = Hashtbl.create 16 in
  let bad_arity = ref false in
  let chk a =
    let k = List.length a.args in
    match Hashtbl.find_opt ar a.p with
    | Some k' -> if k <> k' then bad_arity := true
    | None -> Hashtbl.add ar a.p k in
  List.iter (function
      | Fact a | Query a | CQuery a -> chk a
      | Rule (h, b) ->
        chk h;
        List.iter (function Pos a | Neg a -> chk a | Cmp _ -> ()) b) clauses;
  if !bad_arity then err "arity";
  (* undefined: a predicate with a fact or a rule head is defined *)
  let defined = Hashtbl.create 16 in
  List.iter (function
      | Fact a | Rule (a, _) -> Hashtbl.replace defined a.p ()
      | Query _ | CQuery _ -> ()) clauses;
  let undef = ref false in
  let chkd a = if not (Hashtbl.mem defined a.p) then undef := true in
  List.iter (function
      | Fact _ -> ()
      | Query a | CQuery a -> chkd a
      | Rule (_, b) -> List.iter (function Pos a | Neg a -> chkd a | Cmp _ -> ()) b) clauses;
  if !undef then err "undefined";
  (* safety *)
  let unsafe = ref false in
  let named ts = List.filter_map (function Var v -> Some v | _ -> None) ts in
  let has_anon ts = List.exists (fun t -> t = Anon) ts in
  List.iter (function
      | Fact a -> if List.exists (fun t -> match t with Const _ -> false | _ -> true) a.args then unsafe := true
      | Query _ | CQuery _ -> ()
      | Rule (h, b) ->
        if has_anon h.args then unsafe := true;
        let posv = List.concat_map (function Pos a -> named a.args | _ -> []) b in
        let need = ref (named h.args) in
        List.iter (function
            | Neg a -> need := named a.args @ !need
            | Cmp (_, x, y) ->
              if has_anon [x; y] then unsafe := true;
              need := named [x; y] @ !need
            | Pos _ -> ()) b;
        if List.exists (fun v -> not (List.mem v posv)) !need then unsafe := true) clauses;
  if !unsafe then err "unsafe";
  (* stratification *)
  let edges = ref [] in
  List.iter (function
      | Rule (h, b) ->
        List.iter (function
            | Pos a -> edges := (h.p, a.p, false) :: !edges
            | Neg a -> edges := (h.p, a.p, true) :: !edges
            | Cmp _ -> ()) b
      | _ -> ()) clauses;
  let adj = Hashtbl.create 16 in
  List.iter (fun (h, q, _) ->
      Hashtbl.replace adj h (q :: (try Hashtbl.find adj h with Not_found -> []))) !edges;
  let reach src dst =
    let seen = Hashtbl.create 16 in
    let rec dfs x =
      if x = dst then true
      else if Hashtbl.mem seen x then false
      else begin
        Hashtbl.add seen x ();
        List.exists dfs (try Hashtbl.find adj x with Not_found -> [])
      end in
    dfs src in
  List.iter (fun (h, q, neg) -> if neg && reach q h then err "unstratifiable") !edges;
  let strat = Hashtbl.create 16 in
  let sget p = try Hashtbl.find strat p with Not_found -> 0 in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun (h, q, neg) ->
        let need = sget q + (if neg then 1 else 0) in
        if sget h < need then (Hashtbl.replace strat h need; changed := true)) !edges
  done;
  let maxs = Hashtbl.fold (fun _ v m -> max v m) strat 0 in
  (* relations *)
  let rels = Hashtbl.create 16 in
  let get_rel p k =
    match Hashtbl.find_opt rels p with
    | Some r -> r
    | None -> let r = new_rel k in Hashtbl.add rels p r; r in
  List.iter (function
      | Fact a ->
        let t = Array.of_list (List.map (function Const v -> v | _ -> assert false) a.args) in
        ignore (add_tuple (get_rel a.p (Array.length t)) t)
      | _ -> ()) clauses;
  (* compile rules *)
  let compile (h, b) =
    let vars = Hashtbl.create 8 in
    let vid v = match Hashtbl.find_opt vars v with
      | Some i -> i
      | None -> let i = Hashtbl.length vars in Hashtbl.add vars v i; i in
    let ct = function Const v -> K v | Var v -> V (vid v) | Anon -> W in
    let ca a = { cp = a.p; cargs = Array.of_list (List.map ct a.args) } in
    let pos = List.filter_map (function Pos a -> Some (ca a) | _ -> None) b in
    let rest = List.filter_map (function
        | Neg a -> Some (CNeg (ca a))
        | Cmp (op, x, y) -> Some (CCmp (op, ct x, ct y))
        | Pos _ -> None) b in
    let head = ca h in
    { head; pos; rest; nvars = Hashtbl.length vars } in
  let rules = List.filter_map (function Rule (h, b) -> Some (compile (h, b)) | _ -> None) clauses in
  let eval_rule r di (delta : (string, rel) Hashtbl.t) emit =
    let env = Array.make (max r.nvars 1) unb in
    let value = function K v -> v | V i -> env.(i) | W -> assert false in
    let check = function
      | CNeg a ->
        (match Hashtbl.find_opt rels a.cp with
         | None -> true
         | Some rl -> not (exists rl a.cargs env))
      | CCmp (op, x, y) ->
        let a = value x and b = value y in
        (match op with
         | Eq -> a = b
         | Neq -> a <> b
         | Lt -> vcmp a b < 0
         | Le -> vcmp a b <= 0) in
    let rec go atoms k =
      match atoms with
      | [] ->
        if List.for_all check r.rest then
          emit (Array.map value r.head.cargs)
      | a :: tl ->
        let rl = if k = di then Hashtbl.find_opt delta a.cp else Hashtbl.find_opt rels a.cp in
        (match rl with
         | None -> ()
         | Some rl -> iter_matches rl a.cargs env (fun () -> go tl (k + 1))) in
    go r.pos 0 in
  for i = 0 to maxs do
    let rs = List.filter (fun r -> sget r.head.cp = i) rules in
    if rs <> [] then begin
      let empty : (string, rel) Hashtbl.t = Hashtbl.create 1 in
      let delta = ref (Hashtbl.create 16) in
      let add_derived nd r t =
        let p = r.head.cp in
        let full = get_rel p (Array.length t) in
        if add_tuple full t then begin
          let d = match Hashtbl.find_opt nd p with
            | Some d -> d
            | None -> let d = new_rel (Array.length t) in Hashtbl.add nd p d; d in
          ignore (add_tuple d t)
        end in
      List.iter (fun r ->
          let buf = ref [] in
          eval_rule r (-1) empty (fun t -> buf := t :: !buf);
          List.iter (add_derived !delta r) !buf) rs;
      while Hashtbl.length !delta > 0 do
        let nd = Hashtbl.create 16 in
        List.iter (fun r ->
            List.iteri (fun j a ->
                if sget a.cp = i && Hashtbl.mem !delta a.cp then begin
                  let buf = ref [] in
                  eval_rule r j !delta (fun t -> buf := t :: !buf);
                  List.iter (add_derived nd r) !buf
                end) r.pos) rs;
        delta := nd
      done
    end
  done;
  (* queries *)
  let pv = function I k -> string_of_int k | S s -> s | Str s -> quote s in
  let out = Buffer.create 4096 in
  let pt = function Const v -> pv v | Var v -> v | Anon -> "_" in
  let answer a counting =
    Buffer.add_string out ("?- " ^ (if counting then "count " else "") ^ a.p);
    if a.args <> [] then
      Buffer.add_string out ("(" ^ String.concat ", " (List.map pt a.args) ^ ")");
    Buffer.add_string out ".\n";
    let vars = ref [] in
    List.iter (function Var v when not (List.mem v !vars) -> vars := !vars @ [v] | _ -> ()) a.args;
    let vars = !vars in
    let vidx = List.mapi (fun i v -> (v, i)) vars in
    let m = List.length vars in
    let args = Array.of_list (List.map (function
        | Const v -> K v | Anon -> W | Var v -> V (List.assoc v vidx)) a.args) in
    let env = Array.make (max m 1) unb in
    let res = ref [] in
    (match Hashtbl.find_opt rels a.p with
     | None -> ()
     | Some rl ->
       iter_matches rl args env (fun () -> res := Array.sub env 0 m :: !res));
    if m = 0 then begin
      let hit = !res <> [] in
      if counting then Buffer.add_string out (if hit then "count = 1\n" else "count = 0\n")
      else Buffer.add_string out (if hit then "yes\n" else "no\n")
    end else begin
      let cmp x y =
        let rec go i = if i >= m then 0 else
            let c = vcmp x.(i) y.(i) in if c <> 0 then c else go (i + 1) in
        go 0 in
      let l = List.sort_uniq cmp !res in
      if counting then
        Buffer.add_string out ("count = " ^ string_of_int (List.length l) ^ "\n")
      else if l = [] then Buffer.add_string out "no\n"
      else List.iter (fun t ->
          Buffer.add_string out
            (String.concat ", " (List.mapi (fun i v -> v ^ " = " ^ pv t.(i)) vars));
          Buffer.add_char out '\n') l
    end in
  List.iter (function
      | Query a -> answer a false
      | CQuery a -> answer a true
      | _ -> ()) clauses;
  print_string (Buffer.contents out)
