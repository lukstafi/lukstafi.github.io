exception Parse_error

type value = I of int | S of string | T of string
type term = C of value | V of string | W
type atom = { pred : string; args : term list }
type lit = Pos of atom | Neg of atom | Eq of term * term | Ne of term * term
         | Lt of term * term | Le of term * term
type clause = Fact of atom | Rule of atom * lit list | Query of atom | CQuery of atom

type tok = LOWER of string | NOT | UPPER of string | ANON | INT of int
         | LP | RP | COMMA | DOT | IMPL | QRY | EQ | NEQ | LT | LE | COUNT | STR of string

let cmp_val a b = match a, b with
  | I x, I y -> compare x y
  | I _, _ -> -1
  | _, I _ -> 1
  | S _, T _ -> -1
  | T _, S _ -> 1
  | S x, S y -> compare x y
  | T x, T y -> compare x y

let show_val = function I n -> string_of_int n | S s -> s
  | T s ->
    let b = Buffer.create 16 in
    Buffer.add_char b '"';
    String.iter (fun c -> if c = '"' || c = '\\' then Buffer.add_char b '\\'; Buffer.add_char b c) s;
    Buffer.add_char b '"';
    Buffer.contents b

let lex (s : string) : tok array =
  let n = String.length s in
  let toks = ref [] in
  let add t = toks := t :: !toks in
  let is_low c = c >= 'a' && c <= 'z' in
  let is_up c = c >= 'A' && c <= 'Z' in
  let is_dig c = c >= '0' && c <= '9' in
  let is_al c = is_low c || is_up c || is_dig c || c = '_' in
  let i = ref 0 in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end else if is_low c || is_up c then begin
      let j = ref !i in
      while !j < n && (let d = s.[!j] in is_low d || is_up d || is_dig d || d = '_') do incr j done;
      let w = String.sub s !i (!j - !i) in
      if is_low c then add (if w = "not" then NOT else if w = "count" then COUNT else LOWER w) else add (UPPER w);
      i := !j
    end else if c = '_' then begin
      if !i + 1 < n && is_al s.[!i + 1] then raise Parse_error;
      add ANON; incr i
    end else if is_dig c then begin
      let j = ref !i in
      while !j < n && is_dig s.[!j] do incr j done;
      if !j - !i > 18 then raise Parse_error;
      add (INT (int_of_string (String.sub s !i (!j - !i))));
      i := !j
    end else begin
      (match c with
       | '(' -> add LP; incr i
       | ')' -> add RP; incr i
       | ',' -> add COMMA; incr i
       | '.' -> add DOT; incr i
       | '=' -> add EQ; incr i
       | '<' -> if !i + 1 < n && s.[!i + 1] = '=' then (add LE; i := !i + 2) else (add LT; incr i)
       | '"' ->
         let b = Buffer.create 16 in
         let j = ref (!i + 1) in
         let fin = ref false in
         while not !fin do
           if !j >= n then raise Parse_error;
           let d = s.[!j] in
           if d = '"' then (fin := true; incr j)
           else if d = '\n' then raise Parse_error
           else if d = '\\' then begin
             if !j + 1 >= n then raise Parse_error;
             let e = s.[!j + 1] in
             if e = '"' || e = '\\' then (Buffer.add_char b e; j := !j + 2) else raise Parse_error
           end else (Buffer.add_char b d; incr j)
         done;
         add (STR (Buffer.contents b)); i := !j
       | ':' -> if !i + 1 < n && s.[!i + 1] = '-' then (add IMPL; i := !i + 2) else raise Parse_error
       | '?' -> if !i + 1 < n && s.[!i + 1] = '-' then (add QRY; i := !i + 2) else raise Parse_error
       | '!' -> if !i + 1 < n && s.[!i + 1] = '=' then (add NEQ; i := !i + 2) else raise Parse_error
       | _ -> raise Parse_error)
    end
  done;
  Array.of_list (List.rev !toks)

let parse (toks : tok array) : clause list =
  let n = Array.length toks in
  let p = ref 0 in
  let peek () = if !p < n then Some toks.(!p) else None in
  let adv () = incr p in
  let expect t = if peek () = Some t then adv () else raise Parse_error in
  let term () = match peek () with
    | Some (LOWER s) -> adv (); C (S s)
    | Some (INT k) -> adv (); C (I k)
    | Some (STR k) -> adv (); C (T k)
    | Some (UPPER s) -> adv (); V s
    | Some ANON -> adv (); W
    | _ -> raise Parse_error in
  let atom () = match peek () with
    | Some (LOWER name) ->
      adv ();
      if peek () = Some LP then begin
        adv ();
        let first = term () in
        let rec more acc = if peek () = Some COMMA then (adv (); more (term () :: acc)) else List.rev acc in
        let args = more [first] in
        expect RP;
        { pred = name; args }
      end else { pred = name; args = [] }
    | _ -> raise Parse_error in
  let cmp t1 = match peek () with
    | Some EQ -> adv (); let t2 = term () in Eq (t1, t2)
    | Some NEQ -> adv (); let t2 = term () in Ne (t1, t2)
    | Some LT -> adv (); let t2 = term () in Lt (t1, t2)
    | Some LE -> adv (); let t2 = term () in Le (t1, t2)
    | _ -> raise Parse_error in
  let literal () = match peek () with
    | Some NOT -> adv (); Neg (atom ())
    | Some (LOWER s) ->
      if !p + 1 < n && (match toks.(!p + 1) with EQ | NEQ | LT | LE -> true | _ -> false) then (adv (); cmp (C (S s)))
      else Pos (atom ())
    | Some (INT _ | STR _ | UPPER _ | ANON) -> let t1 = term () in cmp t1
    | _ -> raise Parse_error in
  let clause () = match peek () with
    | Some QRY -> adv ();
      if peek () = Some COUNT then (adv (); let a = atom () in expect DOT; CQuery a)
      else (let a = atom () in expect DOT; Query a)
    | Some (LOWER _) ->
      let h = atom () in
      (match peek () with
       | Some DOT -> adv (); Fact h
       | Some IMPL ->
         adv ();
         let first = literal () in
         let rec more acc = if peek () = Some COMMA then (adv (); more (literal () :: acc)) else List.rev acc in
         let body = more [first] in
         expect DOT; Rule (h, body)
       | _ -> raise Parse_error)
    | _ -> raise Parse_error in
  let rec loop acc = if !p >= n then List.rev acc else loop (clause () :: acc) in
  loop []

let fail cat = print_string ("error: " ^ cat ^ "\n"); exit 1

(* ---------- relations ---------- *)
type rel = {
  mutable all : value array list;
  set : (value array, unit) Hashtbl.t;
  idx : (int * value, value array list ref) Hashtbl.t;
}
let rels : (string, rel) Hashtbl.t = Hashtbl.create 64
let get_rel p = match Hashtbl.find_opt rels p with
  | Some r -> r
  | None -> let r = { all = []; set = Hashtbl.create 64; idx = Hashtbl.create 64 } in
    Hashtbl.add rels p r; r
let add_fact r t =
  if Hashtbl.mem r.set t then false else begin
    Hashtbl.add r.set t ();
    r.all <- t :: r.all;
    Array.iteri (fun i v ->
        match Hashtbl.find_opt r.idx (i, v) with
        | Some l -> l := t :: !l
        | None -> Hashtbl.add r.idx (i, v) (ref [t])) t;
    true
  end

(* ---------- compiled rules ---------- *)
type arg = AC of value | AV of int | AW
type catom = { cp : string; cargs : arg array }
type clit = CEq of arg * arg | CNe of arg * arg | CLt of arg * arg | CLe of arg * arg
type crule = {
  head : catom; pos : catom array; negs : catom list; cmps : clit list; nvars : int;
}

let () =
  let input = In_channel.input_all stdin in
  let clauses = try parse (lex input) with Parse_error -> fail "parse" in
  (* arity *)
  let arity = Hashtbl.create 64 in
  let bad_arity = ref false in
  let note (a : atom) =
    let k = List.length a.args in
    match Hashtbl.find_opt arity a.pred with
    | Some k' -> if k <> k' then bad_arity := true
    | None -> Hashtbl.add arity a.pred k in
  List.iter (function
      | Fact a | Query a | CQuery a -> note a
      | Rule (h, body) ->
        note h;
        List.iter (function Pos a | Neg a -> note a | _ -> ()) body) clauses;
  if !bad_arity then fail "arity";
  let defined = Hashtbl.create 64 in
  List.iter (function
      | Fact a -> Hashtbl.replace defined a.pred ()
      | Rule (h, _) -> Hashtbl.replace defined h.pred ()
      | _ -> ()) clauses;
  let chk (a : atom) = if not (Hashtbl.mem defined a.pred) then fail "undefined" in
  List.iter (function
      | Query a | CQuery a -> chk a
      | Rule (_, body) -> List.iter (function Pos a | Neg a -> chk a | _ -> ()) body
      | Fact _ -> ()) clauses;
  (* safety *)
  let unsafe = ref false in
  let vars_of ts = List.filter_map (function V s -> Some s | _ -> None) ts in
  let has_w ts = List.exists (fun t -> t = W) ts in
  List.iter (function
      | Fact a -> if List.exists (fun t -> t <> W && (match t with C _ -> false | _ -> true)) a.args
                  || has_w a.args then unsafe := true
      | Query _ | CQuery _ -> ()
      | Rule (h, body) ->
        if has_w h.args then unsafe := true;
        let posv = List.concat_map (function Pos a -> vars_of a.args | _ -> []) body in
        let need = ref (vars_of h.args) in
        List.iter (function
            | Neg a -> need := vars_of a.args @ !need
            | Eq (a, b) | Ne (a, b) | Lt (a, b) | Le (a, b) ->
              if has_w [a; b] then unsafe := true;
              need := vars_of [a; b] @ !need
            | Pos _ -> ()) body;
        if List.exists (fun v -> not (List.mem v posv)) !need then unsafe := true) clauses;
  if !unsafe then fail "unsafe";
  (* stratification *)
  let pid = Hashtbl.create 64 in
  let names = ref [] in
  let cnt = ref 0 in
  let id p = match Hashtbl.find_opt pid p with
    | Some i -> i
    | None -> let i = !cnt in incr cnt; Hashtbl.add pid p i; names := p :: !names; i in
  let edges = ref [] in
  List.iter (function
      | Fact a | Query a | CQuery a -> ignore (id a.pred)
      | Rule (h, body) ->
        let hi = id h.pred in
        List.iter (function
            | Pos a -> edges := (hi, id a.pred, false) :: !edges
            | Neg a -> edges := (hi, id a.pred, true) :: !edges
            | _ -> ()) body) clauses;
  let np = !cnt in
  let adj = Array.make np [] in
  List.iter (fun (h, q, _) -> adj.(h) <- q :: adj.(h)) !edges;
  let reach_from = Array.make np [||] in
  for s = 0 to np - 1 do
    let seen = Array.make np false in
    let stack = ref [s] in
    seen.(s) <- true;
    while !stack <> [] do
      match !stack with
      | [] -> ()
      | x :: rest ->
        stack := rest;
        List.iter (fun y -> if not seen.(y) then (seen.(y) <- true; stack := y :: !stack)) adj.(x)
    done;
    reach_from.(s) <- seen
  done;
  List.iter (fun (h, q, neg) -> if neg && reach_from.(q).(h) then fail "unstratifiable") !edges;
  let strat = Array.make np 0 in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun (h, q, neg) ->
        let need = strat.(q) + (if neg then 1 else 0) in
        if strat.(h) < need then (strat.(h) <- need; changed := true)) !edges
  done;
  let stratum p = strat.(id p) in
  let maxs = Array.fold_left max 0 strat in
  (* compile *)
  let to_val a = Array.of_list (List.map (function C v -> v | _ -> assert false) a) in
  List.iter (function
      | Fact a -> ignore (add_fact (get_rel a.pred) (to_val a.args))
      | _ -> ()) clauses;
  let compile (h : atom) body =
    let vt = Hashtbl.create 8 in
    let vid s = match Hashtbl.find_opt vt s with
      | Some i -> i | None -> let i = Hashtbl.length vt in Hashtbl.add vt s i; i in
    let ca (a : atom) = { cp = a.pred; cargs = Array.of_list (List.map (function
        | C v -> AC v | V s -> AV (vid s) | W -> AW) a.args) } in
    let carg = function C v -> AC v | V s -> AV (vid s) | W -> AW in
    let head = ca h in
    let pos = List.filter_map (function Pos a -> Some (ca a) | _ -> None) body in
    let negs = List.filter_map (function Neg a -> Some (ca a) | _ -> None) body in
    let cmps = List.filter_map (function
        | Eq (a, b) -> Some (CEq (carg a, carg b))
        | Ne (a, b) -> Some (CNe (carg a, carg b))
        | Lt (a, b) -> Some (CLt (carg a, carg b))
        | Le (a, b) -> Some (CLe (carg a, carg b)) | _ -> None) body in
    { head; pos = Array.of_list pos; negs; cmps; nvars = Hashtbl.length vt } in
  let rules = List.filter_map (function Rule (h, b) -> Some (compile h b) | _ -> None) clauses in
  (* matching *)
  let try_match (args : arg array) (t : value array) env bound trail =
    let ok = ref true in
    let i = ref 0 in
    let n = Array.length args in
    while !ok && !i < n do
      (match args.(!i) with
       | AW -> ()
       | AC v -> if cmp_val v t.(!i) <> 0 then ok := false
       | AV x ->
         if bound.(x) then (if cmp_val env.(x) t.(!i) <> 0 then ok := false)
         else (env.(x) <- t.(!i); bound.(x) <- true; trail := x :: !trail));
      incr i
    done;
    !ok in
  let undo bound trail = List.iter (fun x -> bound.(x) <- false) !trail; trail := [] in
  let candidates (r : rel) (args : arg array) env bound =
    let best = ref None in
    Array.iteri (fun i a ->
        if !best = None then
          match a with
          | AC v -> best := Some (i, v)
          | AV x when bound.(x) -> best := Some (i, env.(x))
          | _ -> ()) args;
    match !best with
    | None -> r.all
    | Some (i, v) -> (match Hashtbl.find_opt r.idx (i, v) with Some l -> !l | None -> []) in
  let argval env = function AC v -> v | AV x -> env.(x) | AW -> assert false in
  let delta : (string, value array list) Hashtbl.t = Hashtbl.create 64 in
  let run_rule (rl : crule) (dpos : int) (emit : string -> value array -> unit) =
    (* dpos: index of positive atom using delta, or -1 *)
    let env = Array.make (max 1 rl.nvars) (I 0) in
    let bound = Array.make (max 1 rl.nvars) false in
    let npos = Array.length rl.pos in
    let order =
      if dpos < 0 then List.init npos (fun i -> i)
      else dpos :: List.filter (fun i -> i <> dpos) (List.init npos (fun i -> i)) in
    let final () =
      let ok_neg = List.for_all (fun (a : catom) ->
          let r = get_rel a.cp in
          let found = List.exists (fun t ->
              let trail = ref [] in
              let m = try_match a.cargs t env bound trail in
              undo bound trail; m) (candidates r a.cargs env bound) in
          not found) rl.negs in
      if ok_neg && List.for_all (function
          | CEq (a, b) -> cmp_val (argval env a) (argval env b) = 0
          | CNe (a, b) -> cmp_val (argval env a) (argval env b) <> 0
          | CLt (a, b) -> cmp_val (argval env a) (argval env b) < 0
          | CLe (a, b) -> cmp_val (argval env a) (argval env b) <= 0) rl.cmps
      then emit rl.head.cp (Array.map (argval env) rl.head.cargs) in
    let rec go = function
      | [] -> final ()
      | i :: rest ->
        let a = rl.pos.(i) in
        let cands =
          if i = dpos then (match Hashtbl.find_opt delta a.cp with Some l -> l | None -> [])
          else candidates (get_rel a.cp) a.cargs env bound in
        List.iter (fun t ->
            let trail = ref [] in
            if try_match a.cargs t env bound trail then go rest;
            undo bound trail) cands in
    go order in
  for k = 0 to maxs do
    let in_stratum p = Hashtbl.mem pid p && stratum p = k in
    let srules = List.filter (fun r -> stratum r.head.cp = k) rules in
    Hashtbl.reset delta;
    Hashtbl.iter (fun p r -> if in_stratum p then Hashtbl.replace delta p r.all) rels;
    let pending = Hashtbl.create 64 in
    let plist = ref [] in
    let emit p t =
      let r = get_rel p in
      if not (Hashtbl.mem r.set t) && not (Hashtbl.mem pending (p, t)) then begin
        Hashtbl.add pending (p, t) (); plist := (p, t) :: !plist end in
    let flush () =
      Hashtbl.reset delta;
      let l = !plist in
      plist := []; Hashtbl.reset pending;
      List.iter (fun (p, t) ->
          if add_fact (get_rel p) t then
            Hashtbl.replace delta p (t :: (match Hashtbl.find_opt delta p with Some l -> l | None -> []))) l;
      Hashtbl.length delta > 0 in
    (* rules without in-stratum positive atoms: run once *)
    List.iter (fun r ->
        if not (Array.exists (fun (a : catom) -> in_stratum a.cp) r.pos) then run_rule r (-1) emit) srules;
    let saved = Hashtbl.copy delta in
    let more = ref (flush ()) in
    (* the first flush replaced delta; restore initial delta merged with new *)
    Hashtbl.iter (fun p l ->
        Hashtbl.replace delta p (l @ (match Hashtbl.find_opt delta p with Some l' -> l' | None -> []))) saved;
    ignore !more;
    let continue = ref true in
    while !continue do
      List.iter (fun r ->
          Array.iteri (fun i (a : catom) ->
              if in_stratum a.cp && Hashtbl.mem delta a.cp then run_rule r i emit) r.pos) srules;
      continue := flush ()
    done
  done;
  (* queries *)
  let buf = Buffer.create 4096 in
  let show_term = function C v -> show_val v | V s -> s | W -> "_" in
  List.iter (function
      | (Query a | CQuery a) as cl ->
        let counting = (match cl with CQuery _ -> true | _ -> false) in
        Buffer.add_string buf (if counting then "?- count " ^ a.pred else "?- " ^ a.pred);
        if a.args <> [] then
          Buffer.add_string buf ("(" ^ String.concat ", " (List.map show_term a.args) ^ ")");
        Buffer.add_string buf ".\n";
        let vars = ref [] in
        List.iter (function V s -> if not (List.mem s !vars) then vars := !vars @ [s] | _ -> ()) a.args;
        let vars = !vars in
        let args = Array.of_list a.args in
        let r = get_rel a.pred in
        let res = ref [] in
        List.iter (fun t ->
            let env = Hashtbl.create 4 in
            let ok = ref true in
            Array.iteri (fun i ta ->
                match ta with
                | W -> ()
                | C v -> if cmp_val v t.(i) <> 0 then ok := false
                | V s -> (match Hashtbl.find_opt env s with
                    | Some v -> if cmp_val v t.(i) <> 0 then ok := false
                    | None -> Hashtbl.add env s t.(i))) args;
            if !ok then res := List.map (fun s -> Hashtbl.find env s) vars :: !res) r.all;
        if counting then begin
          let rec cmp_l a b = match a, b with
            | [], [] -> 0 | [], _ -> -1 | _, [] -> 1
            | x :: xs, y :: ys -> let c = cmp_val x y in if c <> 0 then c else cmp_l xs ys in
          let k = if vars = [] then (if !res <> [] then 1 else 0)
            else List.length (List.sort_uniq cmp_l !res) in
          Buffer.add_string buf (Printf.sprintf "count = %d\n" k)
        end else
        if vars = [] then
          Buffer.add_string buf (if !res <> [] then "yes\n" else "no\n")
        else begin
          let rec cmp_l a b = match a, b with
            | [], [] -> 0 | [], _ -> -1 | _, [] -> 1
            | x :: xs, y :: ys -> let c = cmp_val x y in if c <> 0 then c else cmp_l xs ys in
          let sorted = List.sort_uniq cmp_l !res in
          if sorted = [] then Buffer.add_string buf "no\n"
          else List.iter (fun tup ->
              Buffer.add_string buf
                (String.concat ", " (List.map2 (fun s v -> s ^ " = " ^ show_val v) vars tup) ^ "\n")) sorted
        end
      | _ -> ()) clauses;
  print_string (Buffer.contents buf)
