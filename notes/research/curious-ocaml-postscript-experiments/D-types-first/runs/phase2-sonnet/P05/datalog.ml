exception Parse_error

type tok = LOWER of string | NOT | UPPER of string | ANON | INT of int
         | LP | RP | COMMA | DOT | IMPL | QUERY | EQ | NEQ | LT | LE | STR of string | COUNT

type term = Var of string | Anon | Id of string | Num of int | Str of string
type atom = { pred : string; args : term list }
type lit = Pos of atom | Neg of atom | Cmp of term * term | Ncmp of term * term | Lt of term * term | Le of term * term
type clause = Fact of atom | Rule of atom * lit list | Query of atom * bool

let is_lower c = c >= 'a' && c <= 'z'
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'
let is_alnum c = is_lower c || is_upper c || is_digit c || c = '_'

let lex s =
  let n = String.length s in
  let toks = ref [] in
  let i = ref 0 in
  let add t = toks := t :: !toks in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end else if is_lower c || is_upper c || is_digit c || c = '_' then begin
      let j = ref (!i + 1) in
      if is_digit c then begin
        while !j < n && is_digit s.[!j] do incr j done;
        if !j - !i > 18 then raise Parse_error;
        add (INT (int_of_string (String.sub s !i (!j - !i))))
      end else if c = '_' then begin
        if !j < n && is_alnum s.[!j] then raise Parse_error;
        add ANON
      end else begin
        while !j < n && is_alnum s.[!j] do incr j done;
        let w = String.sub s !i (!j - !i) in
        add (if is_upper c then UPPER w else if w = "not" then NOT else if w = "count" then COUNT else LOWER w)
      end;
      i := !j
    end else begin
      (match c with
       | '(' -> add LP | ')' -> add RP | ',' -> add COMMA | '.' -> add DOT
       | '=' -> add EQ
       | '<' -> if !i + 1 < n && s.[!i+1] = '=' then (add LE; incr i) else add LT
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
             let e = s.[!j+1] in
             if e = '"' || e = '\\' then (Buffer.add_char b e; j := !j + 2)
             else raise Parse_error
           end else (Buffer.add_char b d; incr j)
         done;
         add (STR (Buffer.contents b));
         i := !j - 1
       | ':' when !i + 1 < n && s.[!i+1] = '-' -> add IMPL; incr i
       | '?' when !i + 1 < n && s.[!i+1] = '-' -> add QUERY; incr i
       | '!' when !i + 1 < n && s.[!i+1] = '=' -> add NEQ; incr i
       | _ -> raise Parse_error);
      incr i
    end
  done;
  List.rev !toks

let parse toks =
  let ts = ref toks in
  let peek () = match !ts with [] -> None | t :: _ -> Some t in
  let adv () = match !ts with [] -> raise Parse_error | _ :: r -> ts := r in
  let expect t = if peek () = Some t then adv () else raise Parse_error in
  let term () = match peek () with
    | Some (LOWER s) -> adv (); Id s
    | Some (INT k) -> adv (); Num k
    | Some (UPPER s) -> adv (); Var s
    | Some (STR s) -> adv (); Str s
    | Some ANON -> adv (); Anon
    | _ -> raise Parse_error in
  let atom () = match peek () with
    | Some (LOWER p) ->
      adv ();
      if peek () = Some LP then begin
        adv ();
        let a = ref [term ()] in
        while peek () = Some COMMA do adv (); a := term () :: !a done;
        expect RP;
        { pred = p; args = List.rev !a }
      end else { pred = p; args = [] }
    | _ -> raise Parse_error in
  let cmp t1 =
    match peek () with
    | Some EQ -> adv (); Cmp (t1, term ())
    | Some NEQ -> adv (); Ncmp (t1, term ())
    | Some LT -> adv (); Lt (t1, term ())
    | Some LE -> adv (); Le (t1, term ())
    | _ -> raise Parse_error in
  let literal () = match peek () with
    | Some NOT -> adv (); Neg (atom ())
    | Some (LOWER s) ->
      (match !ts with
       | _ :: (EQ | NEQ | LT | LE) :: _ -> adv (); cmp (Id s)
       | _ -> Pos (atom ()))
    | _ -> let t = term () in cmp t in
  let clauses = ref [] in
  while !ts <> [] do
    (match peek () with
     | Some QUERY -> adv ();
       let cnt = (peek () = Some COUNT) in
       if cnt then adv ();
       let a = atom () in expect DOT; clauses := Query (a, cnt) :: !clauses
     | _ ->
       let h = atom () in
       (match peek () with
        | Some DOT -> adv (); clauses := Fact h :: !clauses
        | Some IMPL ->
          adv ();
          let l = ref [literal ()] in
          while peek () = Some COMMA do adv (); l := literal () :: !l done;
          expect DOT;
          clauses := Rule (h, List.rev !l) :: !clauses
        | _ -> raise Parse_error))
  done;
  List.rev !clauses

(* values *)
type value = I of int | S of string | T of string
let cmpv a b = match a, b with
  | I x, I y -> compare x y
  | I _, _ -> -1
  | _, I _ -> 1
  | S _, T _ -> -1
  | T _, S _ -> 1
  | S x, S y -> compare x y
  | T x, T y -> compare x y
let esc s =
  let b = Buffer.create 16 in
  Buffer.add_char b '"';
  String.iter (fun c -> if c = '"' || c = '\\' then Buffer.add_char b '\\'; Buffer.add_char b c) s;
  Buffer.add_char b '"'; Buffer.contents b
let show_v = function I k -> string_of_int k | S s -> s | T s -> esc s
let show_t = function Var s -> s | Anon -> "_" | Id s -> s | Num k -> string_of_int k | Str s -> esc s
let show_atom a =
  if a.args = [] then a.pred
  else a.pred ^ "(" ^ String.concat ", " (List.map show_t a.args) ^ ")"

let fail cat = print_string ("error: " ^ cat ^ "\n"); exit 1

let () =
  let s = In_channel.input_all stdin in
  let clauses = try parse (lex s) with Parse_error -> fail "parse" in
  let all_atoms = List.concat_map (function
      | Fact a | Query (a, _) -> [a]
      | Rule (h, b) -> h :: List.filter_map (function Pos a | Neg a -> Some a | _ -> None) b) clauses in
  let ar = Hashtbl.create 16 in
  List.iter (fun a ->
      let n = List.length a.args in
      match Hashtbl.find_opt ar a.pred with
      | None -> Hashtbl.add ar a.pred n
      | Some m -> if m <> n then fail "arity") all_atoms;
  let defined = Hashtbl.create 16 in
  List.iter (function
      | Fact a | Rule (a, _) -> Hashtbl.replace defined a.pred ()
      | _ -> ()) clauses;
  let undef a = not (Hashtbl.mem defined a.pred) in
  if List.exists (function
      | Query (a, _) -> undef a
      | Rule (_, b) -> List.exists (function Pos a | Neg a -> undef a | _ -> false) b
      | _ -> false) clauses then fail "undefined";
  let vars_of ts = List.filter_map (function Var v -> Some v | _ -> None) ts in
  let has_anon ts = List.mem Anon ts in
  let unsafe = List.exists (function
      | Fact a -> vars_of a.args <> [] || has_anon a.args
      | Query _ -> false
      | Rule (h, b) ->
        let posv = List.concat_map (function Pos a -> vars_of a.args | _ -> []) b in
        let need = vars_of h.args @ List.concat_map (function
            | Neg a -> vars_of a.args
            | Cmp (x, y) | Ncmp (x, y) | Lt (x, y) | Le (x, y) -> vars_of [x; y]
            | Pos _ -> []) b in
        has_anon h.args
        || List.exists (function Cmp (x, y) | Ncmp (x, y) | Lt (x, y) | Le (x, y) -> has_anon [x; y] | _ -> false) b
        || List.exists (fun v -> not (List.mem v posv)) need) clauses in
  if unsafe then fail "unsafe";
  (* dependency graph *)
  let edges = ref [] in
  List.iter (function
      | Rule (h, b) -> List.iter (function
          | Pos a -> edges := (h.pred, a.pred, false) :: !edges
          | Neg a -> edges := (h.pred, a.pred, true) :: !edges
          | _ -> ()) b
      | _ -> ()) clauses;
  let reach = Hashtbl.create 16 in
  let rec dfs src p =
    if not (Hashtbl.mem reach (src, p)) then begin
      Hashtbl.add reach (src, p) ();
      List.iter (fun (h, q, _) -> if h = p then dfs src q) !edges
    end in
  List.iter (fun (h, q, _) -> dfs h h; dfs q q) !edges;
  List.iter (fun (h, q, neg) ->
      if neg && Hashtbl.mem reach (q, h) then fail "unstratifiable") !edges;
  (* strata *)
  let strat = Hashtbl.create 16 in
  let st p = try Hashtbl.find strat p with Not_found -> 0 in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun (h, q, neg) ->
        let need = st q + (if neg then 1 else 0) in
        if st h < need then (Hashtbl.replace strat h need; changed := true)) !edges
  done;
  let maxs = Hashtbl.fold (fun _ v m -> max v m) strat 0 in
  (* facts *)
  let tbl : (string, (value list, unit) Hashtbl.t) Hashtbl.t = Hashtbl.create 16 in
  let lst : (string, value list list ref) Hashtbl.t = Hashtbl.create 16 in
  let get p =
    match Hashtbl.find_opt tbl p with
    | Some t -> t, Hashtbl.find lst p
    | None ->
      let t = Hashtbl.create 16 and l = ref [] in
      Hashtbl.add tbl p t; Hashtbl.add lst p l; t, l in
  let add p tup =
    let t, l = get p in
    if Hashtbl.mem t tup then false
    else (Hashtbl.add t tup (); l := tup :: !l; true) in
  let cv = function Id s -> S s | Num k -> I k | Str s -> T s | _ -> assert false in
  List.iter (function Fact a -> ignore (add a.pred (List.map cv a.args)) | _ -> ()) clauses;
  let rules = List.filter_map (function Rule (h, b) -> Some (h, b) | _ -> None) clauses in
  (* match args against tuple extending env; None if fail *)
  let rec unify args tup env = match args, tup with
    | [], [] -> Some env
    | Anon :: ar, _ :: tr -> unify ar tr env
    | (Id _ | Num _ | Str _ as c) :: ar, v :: tr ->
      if cmpv (cv c) v = 0 then unify ar tr env else None
    | Var x :: ar, v :: tr ->
      (match List.assoc_opt x env with
       | Some w -> if cmpv w v = 0 then unify ar tr env else None
       | None -> unify ar tr ((x, v) :: env))
    | _ -> None in
  let tv env = function
    | Var x -> List.assoc x env | t -> cv t in
  for i = 0 to maxs do
    let rs = List.filter (fun (h, _) -> st h.pred = i) rules in
    let progress = ref true in
    while !progress do
      progress := false;
      List.iter (fun (h, body) ->
          let pos = List.filter (function Pos _ -> true | _ -> false) body in
          let rest = List.filter (function Pos _ -> false | _ -> true) body in
          let rec go lits env k = match lits with
            | Pos a :: more ->
              let _, l = get a.pred in
              List.iter (fun tup ->
                  match unify a.args tup env with
                  | Some env' -> go more env' k
                  | None -> ()) !l
            | Neg a :: more ->
              let _, l = get a.pred in
              if not (List.exists (fun tup -> unify a.args tup env <> None) !l)
              then go more env k
            | Cmp (x, y) :: more -> if cmpv (tv env x) (tv env y) = 0 then go more env k
            | Ncmp (x, y) :: more -> if cmpv (tv env x) (tv env y) <> 0 then go more env k
            | Lt (x, y) :: more -> if cmpv (tv env x) (tv env y) < 0 then go more env k
            | Le (x, y) :: more -> if cmpv (tv env x) (tv env y) <= 0 then go more env k
            | [] -> k env in
          go (pos @ rest) [] (fun env ->
              if add h.pred (List.map (tv env) h.args) then progress := true)) rs
    done
  done;
  let buf = Buffer.create 1024 in
  List.iter (function
      | Query (q, cnt) ->
        Buffer.add_string buf ("?- " ^ (if cnt then "count " else "") ^ show_atom q ^ ".\n");
        let _, l = get q.pred in
        let vs = ref [] in
        List.iter (function Var x when not (List.mem x !vs) -> vs := !vs @ [x] | _ -> ()) q.args;
        let res = List.filter_map (fun tup ->
            match unify q.args tup [] with
            | Some env -> Some (List.map (fun x -> List.assoc x env) !vs)
            | None -> None) !l in
        if cnt then begin
          let n = if !vs = [] then (if res <> [] then 1 else 0)
            else List.length (List.sort_uniq compare res) in
          Buffer.add_string buf (Printf.sprintf "count = %d\n" n)
        end else
        if !vs = [] then
          Buffer.add_string buf (if res <> [] then "yes\n" else "no\n")
        else begin
          let rec cl a b = match a, b with
            | [], [] -> 0 | x :: xs, y :: ys -> let c = cmpv x y in if c <> 0 then c else cl xs ys
            | _ -> 0 in
          let res = List.sort_uniq cl res in
          if res = [] then Buffer.add_string buf "no\n"
          else List.iter (fun t ->
              Buffer.add_string buf
                (String.concat ", " (List.map2 (fun x v -> x ^ " = " ^ show_v v) !vs t) ^ "\n")) res
        end
      | _ -> ()) clauses;
  print_string (Buffer.contents buf)
