type v = I of int | Id of string | Str of string
type term = C of v | V of string | Anon
type atom = { p : string; args : term list }
type lit = Pos of atom | Neg of atom | Eq of term * term | Neq of term * term
         | Lt of term * term | Le of term * term
type clause = Fact of atom | Rule of atom * lit list | Query of atom * bool
type tok = LOWER of string | NOT | COUNT | UPPER of string | ANON | INT of int | STR of string
         | LP | RP | COMMA | DOT | IMPL | QRY | EQT | NEQT | LT | LE

exception Parse
exception Err of string

(* Order of values: integers, then identifiers, then strings. *)
let vcmp a b = match a, b with
  | I x, I y -> compare x y
  | I _, _ -> -1
  | _, I _ -> 1
  | Id x, Id y -> compare x y
  | Id _, Str _ -> -1
  | Str _, Id _ -> 1
  | Str x, Str y -> compare x y

let lex s =
  let n = String.length s in
  let toks = ref [] in
  let add t = toks := t :: !toks in
  let is_al c = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c = '_' in
  let i = ref 0 in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end else if c >= 'a' && c <= 'z' then begin
      let j = ref !i in
      while !j < n && is_al s.[!j] do incr j done;
      let w = String.sub s !i (!j - !i) in
      add (if w = "not" then NOT else if w = "count" then COUNT else LOWER w); i := !j
    end else if c >= 'A' && c <= 'Z' then begin
      let j = ref !i in
      while !j < n && is_al s.[!j] do incr j done;
      add (UPPER (String.sub s !i (!j - !i))); i := !j
    end else if c = '_' then begin
      if !i + 1 < n && is_al s.[!i + 1] then raise Parse;
      add ANON; incr i
    end else if c >= '0' && c <= '9' then begin
      let j = ref !i in
      while !j < n && s.[!j] >= '0' && s.[!j] <= '9' do incr j done;
      if !j - !i > 18 then raise Parse;
      add (INT (int_of_string (String.sub s !i (!j - !i)))); i := !j
    end else if c = '"' then begin
      let b = Buffer.create 16 in
      let j = ref (!i + 1) in
      let fin = ref false in
      while not !fin do
        if !j >= n then raise Parse;
        let d = s.[!j] in
        if d = '"' then begin fin := true; incr j end
        else if d = '\n' then raise Parse
        else if d = '\\' then begin
          if !j + 1 >= n then raise Parse;
          let e = s.[!j + 1] in
          if e = '"' || e = '\\' then begin Buffer.add_char b e; j := !j + 2 end
          else raise Parse
        end else begin Buffer.add_char b d; incr j end
      done;
      add (STR (Buffer.contents b)); i := !j
    end else begin
      let nx = if !i + 1 < n then s.[!i + 1] else ' ' in
      (match c with
       | '(' -> add LP; incr i
       | ')' -> add RP; incr i
       | ',' -> add COMMA; incr i
       | '.' -> add DOT; incr i
       | '=' -> add EQT; incr i
       | '<' -> if nx = '=' then begin add LE; i := !i + 2 end
                else begin add LT; incr i end
       | ':' when nx = '-' -> add IMPL; i := !i + 2
       | '?' when nx = '-' -> add QRY; i := !i + 2
       | '!' when nx = '=' -> add NEQT; i := !i + 2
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
  let term () = match peek () with
    | Some (LOWER w) -> adv (); C (Id w)
    | Some (INT k) -> adv (); C (I k)
    | Some (STR s) -> adv (); C (Str s)
    | Some (UPPER x) -> adv (); V x
    | Some ANON -> adv (); Anon
    | _ -> raise Parse in
  let atom () = match peek () with
    | Some (LOWER p) ->
      adv ();
      if peek () = Some LP then begin
        adv ();
        let a = ref [term ()] in
        while peek () = Some COMMA do adv (); a := term () :: !a done;
        expect RP;
        { p; args = List.rev !a }
      end else { p; args = [] }
    | _ -> raise Parse in
  let lit () = match peek () with
    | Some NOT -> adv (); Neg (atom ())
    | Some (LOWER _) when not (List.mem (peek2 ()) [Some EQT; Some NEQT; Some LT; Some LE]) ->
      Pos (atom ())
    | _ ->
      let t1 = term () in
      (match peek () with
       | Some EQT -> adv (); Eq (t1, term ())
       | Some NEQT -> adv (); Neq (t1, term ())
       | Some LT -> adv (); Lt (t1, term ())
       | Some LE -> adv (); Le (t1, term ())
       | _ -> raise Parse) in
  let cls = ref [] in
  while !pos < n do
    if peek () = Some QRY then begin
      adv ();
      let cnt = (peek () = Some COUNT) in
      if cnt then adv ();
      let a = atom () in
      expect DOT;
      cls := Query (a, cnt) :: !cls
    end else begin
      let h = atom () in
      match peek () with
      | Some DOT -> adv (); cls := Fact h :: !cls
      | Some IMPL ->
        adv ();
        let l = ref [lit ()] in
        while peek () = Some COMMA do adv (); l := lit () :: !l done;
        expect DOT;
        cls := Rule (h, List.rev !l) :: !cls
      | _ -> raise Parse
    end
  done;
  List.rev !cls

let atoms_of = function
  | Fact a | Query (a, _) -> [a]
  | Rule (h, b) -> h :: List.filter_map (function Pos a | Neg a -> Some a | _ -> None) b

let check cls =
  (* arity *)
  let ar = Hashtbl.create 16 in
  List.iter (fun c -> List.iter (fun a ->
    let k = List.length a.args in
    match Hashtbl.find_opt ar a.p with
    | Some k' when k' <> k -> raise (Err "arity")
    | _ -> Hashtbl.replace ar a.p k) (atoms_of c)) cls;
  (* undefined *)
  let defined = Hashtbl.create 16 in
  List.iter (function
    | Fact a -> Hashtbl.replace defined a.p ()
    | Rule (h, _) -> Hashtbl.replace defined h.p ()
    | Query _ -> ()) cls;
  let undef p = not (Hashtbl.mem defined p) in
  List.iter (function
    | Rule (_, b) ->
      List.iter (function
        | Pos a | Neg a -> if undef a.p then raise (Err "undefined")
        | _ -> ()) b
    | Query (a, _) -> if undef a.p then raise (Err "undefined")
    | Fact _ -> ()) cls;
  (* unsafe *)
  let has_anon a = List.mem Anon a.args in
  let vars_of args = List.filter_map (function V x -> Some x | _ -> None) args in
  let unsafe = List.exists (function
    | Query _ -> false
    | Fact a -> List.exists (function C _ -> false | _ -> true) a.args
    | Rule (h, b) ->
      has_anon h ||
      List.exists (function
        | Eq (x, y) | Neq (x, y) | Lt (x, y) | Le (x, y) -> x = Anon || y = Anon
        | _ -> false) b ||
      (let posv = List.concat_map (function Pos a -> vars_of a.args | _ -> []) b in
       let need = vars_of h.args
                  @ List.concat_map (function
                      | Neg a -> vars_of a.args
                      | Eq (x, y) | Neq (x, y) | Lt (x, y) | Le (x, y) -> vars_of [x; y]
                      | _ -> []) b in
       List.exists (fun x -> not (List.mem x posv)) need)) cls in
  if unsafe then raise (Err "unsafe");
  (* stratification *)
  let names = Hashtbl.create 16 in
  let cnt = ref 0 in
  let id p = match Hashtbl.find_opt names p with
    | Some i -> i | None -> let i = !cnt in incr cnt; Hashtbl.replace names p i; i in
  let edges = ref [] in
  List.iter (function
    | Rule (h, b) ->
      let hi = id h.p in
      List.iter (function
        | Pos a -> edges := (hi, id a.p, false) :: !edges
        | Neg a -> edges := (hi, id a.p, true) :: !edges
        | _ -> ()) b
    | c -> List.iter (fun a -> ignore (id a.p)) (atoms_of c)) cls;
  let m = !cnt in
  let r = Array.make_matrix m m false in
  for i = 0 to m - 1 do r.(i).(i) <- true done;
  List.iter (fun (h, q, _) -> r.(h).(q) <- true) !edges;
  for k = 0 to m - 1 do for i = 0 to m - 1 do if r.(i).(k) then
    for j = 0 to m - 1 do if r.(k).(j) then r.(i).(j) <- true done done done;
  if List.exists (fun (h, q, neg) -> neg && r.(q).(h)) !edges then raise (Err "unstratifiable");
  let s = Array.make m 0 in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun (h, q, neg) ->
      let need = s.(q) + (if neg then 1 else 0) in
      if s.(h) < need then (s.(h) <- need; changed := true)) !edges
  done;
  (fun p -> s.(id p)), Array.fold_left max 0 s

let escape s =
  let b = Buffer.create (String.length s + 4) in
  String.iter (fun c -> match c with
    | '\\' -> Buffer.add_string b "\\\\"
    | '"' -> Buffer.add_string b "\\\""
    | c -> Buffer.add_char b c) s;
  Buffer.contents b

let () =
  let buf = Buffer.create 4096 in
  (try while true do Buffer.add_channel buf stdin 1 done with End_of_file -> ());
  let src = Buffer.contents buf in
  let fail c = print_string ("error: " ^ c ^ "\n"); exit 1 in
  let cls = try parse (lex src) with Parse -> fail "parse" in
  let strat, k = try check cls with Err c -> fail c in
  let tbl : (string, (v list, unit) Hashtbl.t) Hashtbl.t = Hashtbl.create 16 in
  let lst : (string, v list list ref) Hashtbl.t = Hashtbl.create 16 in
  let get p =
    match Hashtbl.find_opt tbl p with
    | Some t -> t, Hashtbl.find lst p
    | None -> let t = Hashtbl.create 16 and l = ref [] in
      Hashtbl.replace tbl p t; Hashtbl.replace lst p l; t, l in
  let add p tup =
    let t, l = get p in
    if Hashtbl.mem t tup then false else (Hashtbl.replace t tup (); l := tup :: !l; true) in
  let rules = ref [] in
  List.iter (function
    | Fact a -> ignore (add a.p (List.map (function C v -> v | _ -> assert false) a.args))
    | Rule (h, b) -> rules := (h, b) :: !rules
    | Query _ -> ()) cls;
  let rules = List.rev !rules in
  (* match args against tuple, extending env *)
  let rec mat args tup env = match args, tup with
    | [], [] -> Some env
    | t :: ta, v :: tv ->
      (match t with
       | Anon -> mat ta tv env
       | C c -> if vcmp c v = 0 then mat ta tv env else None
       | V x -> (match List.assoc_opt x env with
           | Some w -> if vcmp w v = 0 then mat ta tv env else None
           | None -> mat ta tv ((x, v) :: env)))
    | _ -> None in
  let value env = function
    | C c -> c | V x -> List.assoc x env | Anon -> assert false in
  for i = 0 to k do
    let rs = List.filter (fun (h, _) -> strat h.p = i) rules in
    let rs = List.map (fun (h, b) ->
      let pos = List.filter (function Pos _ -> true | _ -> false) b in
      let rest = List.filter (function Pos _ -> false | _ -> true) b in
      (h, pos @ rest)) rs in
    let changed = ref true in
    while !changed do
      changed := false;
      List.iter (fun (h, body) ->
        let news = ref [] in
        let rec go body env = match body with
          | [] -> news := List.map (value env) h.args :: !news
          | Pos a :: tl ->
            let _, l = get a.p in
            List.iter (fun tup -> match mat a.args tup env with
              | Some e -> go tl e | None -> ()) !l
          | Neg a :: tl ->
            let _, l = get a.p in
            if not (List.exists (fun tup -> mat a.args tup env <> None) !l) then go tl env
          | Eq (x, y) :: tl -> if vcmp (value env x) (value env y) = 0 then go tl env
          | Neq (x, y) :: tl -> if vcmp (value env x) (value env y) <> 0 then go tl env
          | Lt (x, y) :: tl -> if vcmp (value env x) (value env y) < 0 then go tl env
          | Le (x, y) :: tl -> if vcmp (value env x) (value env y) <= 0 then go tl env in
        go body [];
        List.iter (fun t -> if add h.p t then changed := true) !news) rs
    done
  done;
  let out = Buffer.create 4096 in
  let pv = function I n -> string_of_int n | Id s -> s | Str s -> "\"" ^ escape s ^ "\"" in
  let pt = function C c -> pv c | V x -> x | Anon -> "_" in
  List.iter (function
    | Query (a, cnt) ->
      let hd = a.p ^ (if a.args = [] then "" else "(" ^ String.concat ", " (List.map pt a.args) ^ ")") in
      Buffer.add_string out ((if cnt then "?- count " else "?- ") ^ hd ^ ".\n");
      let vars = List.fold_left (fun acc t -> match t with
        | V x when not (List.mem x acc) -> acc @ [x] | _ -> acc) [] a.args in
      let _, l = get a.p in
      let res = List.filter_map (fun tup -> match mat a.args tup [] with
        | Some e -> Some (List.map (fun x -> List.assoc x e) vars) | None -> None) !l in
      let cmp = List.compare vcmp in
      if cnt then begin
        let n =
          if vars = [] then (if res <> [] then 1 else 0)
          else List.length (List.sort_uniq cmp res) in
        Buffer.add_string out ("count = " ^ string_of_int n ^ "\n")
      end else if vars = [] then Buffer.add_string out (if res <> [] then "yes\n" else "no\n")
      else begin
        let res = List.sort_uniq cmp res in
        if res = [] then Buffer.add_string out "no\n"
        else List.iter (fun tup ->
          Buffer.add_string out
            (String.concat ", " (List.map2 (fun x v -> x ^ " = " ^ pv v) vars tup) ^ "\n")) res
      end
    | _ -> ()) cls;
  print_string (Buffer.contents out)
