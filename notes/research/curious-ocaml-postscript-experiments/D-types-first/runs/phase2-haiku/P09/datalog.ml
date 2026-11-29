exception Parse_error

type tok = LOWER of string | NOT | COUNT | UPPER of string | ANON | INT of int
  | STRING of string
  | LP | RP | COMMA | DOT | IMPL | QUERY | EQ | NEQ | LT | LE

type value = I of int | Id of string | Str of string
type term = C of value | V of string | A
type atom = { pred : string; args : term list }
type cmpop = Eq | Ne | Lt | Le
type lit = Pos of atom | Neg of atom | Cmp of cmpop * term * term
(* Query (counting, atom) *)
type clause = Fact of atom | Rule of atom * lit list | Query of bool * atom

let lex (s : string) : tok array =
  let n = String.length s in
  let out = ref [] in
  let is_lower c = c >= 'a' && c <= 'z' in
  let is_upper c = c >= 'A' && c <= 'Z' in
  let is_digit c = c >= '0' && c <= '9' in
  let is_id c = is_lower c || is_upper c || is_digit c || c = '_' in
  let i = ref 0 in
  while !i < n do
    let c = s.[!i] in
    if c = ' ' || c = '\t' || c = '\n' || c = '\r' then incr i
    else if c = '%' then begin
      while !i < n && s.[!i] <> '\n' do incr i done
    end else if is_lower c || is_upper c then begin
      let j = ref !i in
      while !j < n && is_id s.[!j] do incr j done;
      let w = String.sub s !i (!j - !i) in
      out := (if is_upper c then UPPER w
              else if w = "not" then NOT
              else if w = "count" then COUNT
              else LOWER w) :: !out;
      i := !j
    end else if c = '_' then begin
      if !i + 1 < n && is_id s.[!i + 1] then raise Parse_error;
      out := ANON :: !out; incr i
    end else if is_digit c then begin
      let j = ref !i in
      while !j < n && is_digit s.[!j] do incr j done;
      if !j - !i > 18 then raise Parse_error;
      out := INT (int_of_string (String.sub s !i (!j - !i))) :: !out;
      i := !j
    end else if c = '"' then begin
      let buf = Buffer.create 16 in
      let j = ref (!i + 1) in
      let fin = ref false in
      while not !fin do
        if !j >= n then raise Parse_error;
        let d = s.[!j] in
        if d = '"' then begin fin := true; incr j end
        else if d = '\n' then raise Parse_error
        else if d = '\\' then begin
          if !j + 1 < n && (s.[!j + 1] = '"' || s.[!j + 1] = '\\') then begin
            Buffer.add_char buf s.[!j + 1]; j := !j + 2
          end else raise Parse_error
        end else begin Buffer.add_char buf d; incr j end
      done;
      out := STRING (Buffer.contents buf) :: !out;
      i := !j
    end else begin
      let nx = if !i + 1 < n then s.[!i + 1] else '\000' in
      match c with
      | '(' -> out := LP :: !out; incr i
      | ')' -> out := RP :: !out; incr i
      | ',' -> out := COMMA :: !out; incr i
      | '.' -> out := DOT :: !out; incr i
      | '=' -> out := EQ :: !out; incr i
      | '<' when nx = '=' -> out := LE :: !out; i := !i + 2
      | '<' -> out := LT :: !out; incr i
      | ':' when nx = '-' -> out := IMPL :: !out; i := !i + 2
      | '?' when nx = '-' -> out := QUERY :: !out; i := !i + 2
      | '!' when nx = '=' -> out := NEQ :: !out; i := !i + 2
      | _ -> raise Parse_error
    end
  done;
  Array.of_list (List.rev !out)

let parse (toks : tok array) : clause list =
  let n = Array.length toks in
  let p = ref 0 in
  let peek k = if !p + k < n then Some toks.(!p + k) else None in
  let next () = match peek 0 with Some t -> incr p; t | None -> raise Parse_error in
  let expect t = if next () <> t then raise Parse_error in
  let term () = match next () with
    | LOWER s -> C (Id s) | INT k -> C (I k) | STRING s -> C (Str s)
    | UPPER s -> V s | ANON -> A
    | _ -> raise Parse_error in
  let atom () = match next () with
    | LOWER name ->
      if peek 0 = Some LP then begin
        incr p;
        let first = term () in
        let rec more acc = match next () with
          | COMMA -> more (term () :: acc)
          | RP -> List.rev acc
          | _ -> raise Parse_error in
        { pred = name; args = more [first] }
      end else { pred = name; args = [] }
    | _ -> raise Parse_error in
  let comparison () =
    let t1 = term () in
    let op = match next () with
      | EQ -> Eq | NEQ -> Ne | LT -> Lt | LE -> Le
      | _ -> raise Parse_error in
    Cmp (op, t1, term ()) in
  let literal () =
    match peek 0, peek 1 with
    | Some NOT, _ -> incr p; Neg (atom ())
    | Some (LOWER _), Some (EQ | NEQ | LT | LE) -> comparison ()
    | Some (INT _ | STRING _ | UPPER _ | ANON), _ -> comparison ()
    | _ -> Pos (atom ()) in
  let res = ref [] in
  while !p < n do
    if peek 0 = Some QUERY then begin
      incr p;
      let counting = if peek 0 = Some COUNT then (incr p; true) else false in
      let a = atom () in
      expect DOT;
      res := Query (counting, a) :: !res
    end else begin
      let h = atom () in
      match next () with
      | DOT -> res := Fact h :: !res
      | IMPL ->
        let first = literal () in
        let rec more acc = match next () with
          | COMMA -> more (literal () :: acc)
          | DOT -> List.rev acc
          | _ -> raise Parse_error in
        res := Rule (h, more [first]) :: !res
      | _ -> raise Parse_error
    end
  done;
  List.rev !res

let fail cat = print_string ("error: " ^ cat ^ "\n"); exit 1

let vars_of_terms ts = List.filter_map (function V x -> Some x | _ -> None) ts
let has_anon ts = List.exists (fun t -> t = A) ts

let check_arity cls =
  let h = Hashtbl.create 16 in
  let bad = ref false in
  let see a =
    let k = List.length a.args in
    match Hashtbl.find_opt h a.pred with
    | Some k' -> if k <> k' then bad := true
    | None -> Hashtbl.add h a.pred k in
  List.iter (function
    | Fact a | Query (_, a) -> see a
    | Rule (hd, body) ->
      see hd;
      List.iter (function Pos a | Neg a -> see a | Cmp _ -> ()) body) cls;
  not !bad

let check_defined cls =
  let d = Hashtbl.create 16 in
  List.iter (function
    | Fact a -> Hashtbl.replace d a.pred ()
    | Rule (hd, _) -> Hashtbl.replace d hd.pred ()
    | Query _ -> ()) cls;
  List.for_all (function
    | Fact _ -> true
    | Rule (_, body) ->
      List.for_all (function
        | Pos a | Neg a -> Hashtbl.mem d a.pred
        | Cmp _ -> true) body
    | Query (_, a) -> Hashtbl.mem d a.pred) cls

let check_safe cls =
  List.for_all (function
    | Query _ -> true
    | Fact a -> a.args |> List.for_all (function C _ -> true | _ -> false)
    | Rule (hd, body) ->
      let pos = List.concat_map (function Pos a -> vars_of_terms a.args | _ -> []) body in
      let need = ref (vars_of_terms hd.args) in
      let ok = ref (not (has_anon hd.args)) in
      List.iter (function
        | Neg a -> need := vars_of_terms a.args @ !need
        | Cmp (_, a, b) ->
          if has_anon [a; b] then ok := false;
          need := vars_of_terms [a; b] @ !need
        | Pos _ -> ()) body;
      !ok && List.for_all (fun x -> List.mem x pos) !need) cls

(* edges: (h, q, negative) *)
let edges cls =
  List.concat_map (function
    | Rule (hd, body) ->
      List.filter_map (function
        | Pos a -> Some (hd.pred, a.pred, false)
        | Neg a -> Some (hd.pred, a.pred, true)
        | Cmp _ -> None) body
    | _ -> []) cls

let reachable es src dst =
  let seen = Hashtbl.create 16 in
  let rec go x =
    x = dst ||
    (not (Hashtbl.mem seen x) &&
     (Hashtbl.add seen x (); List.exists (fun (h, q, _) -> h = x && go q) es)) in
  go src

let stratify es preds =
  let s = Hashtbl.create 16 in
  List.iter (fun p -> Hashtbl.replace s p 0) preds;
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun (h, q, neg) ->
      let need = Hashtbl.find s q + (if neg then 1 else 0) in
      if Hashtbl.find s h < need then (Hashtbl.replace s h need; changed := true)) es
  done;
  s

(* The order of values: integers, then identifiers, then strings. *)
let cmp_val a b = match a, b with
  | I x, I y -> compare x y
  | I _, _ -> -1
  | _, I _ -> 1
  | Id x, Id y -> String.compare x y
  | Id _, Str _ -> -1
  | Str _, Id _ -> 1
  | Str x, Str y -> String.compare x y

let rec lcmp a b = match a, b with
  | [], [] -> 0 | [], _ -> -1 | _, [] -> 1
  | x :: xs, y :: ys -> let c = cmp_val x y in if c <> 0 then c else lcmp xs ys

let show_str s =
  let b = Buffer.create (String.length s + 2) in
  Buffer.add_char b '"';
  String.iter (function
    | '\\' -> Buffer.add_string b "\\\\"
    | '"' -> Buffer.add_string b "\\\""
    | c -> Buffer.add_char b c) s;
  Buffer.add_char b '"';
  Buffer.contents b

let show = function I n -> string_of_int n | Id s -> s | Str s -> show_str s

module SM = Map.Make (String)

let () =
  let buf = Buffer.create 4096 in
  (try while true do Buffer.add_channel buf stdin 1 done with End_of_file -> ());
  let src = Buffer.contents buf in
  let cls = try parse (lex src) with Parse_error -> fail "parse" in
  if not (check_arity cls) then fail "arity";
  if not (check_defined cls) then fail "undefined";
  if not (check_safe cls) then fail "unsafe";
  let es = edges cls in
  if List.exists (fun (h, q, neg) -> neg && reachable es q h) es then fail "unstratifiable";
  let preds = Hashtbl.create 16 in
  let addp a = Hashtbl.replace preds a.pred () in
  List.iter (function
    | Fact a | Query (_, a) -> addp a
    | Rule (h, b) -> addp h; List.iter (function Pos a | Neg a -> addp a | Cmp _ -> ()) b) cls;
  let plist = Hashtbl.fold (fun k () acc -> k :: acc) preds [] in
  let strata = stratify es plist in
  (* store *)
  let sets : (string, (value list, unit) Hashtbl.t) Hashtbl.t = Hashtbl.create 16 in
  let lists : (string, value list list ref) Hashtbl.t = Hashtbl.create 16 in
  List.iter (fun p -> Hashtbl.replace sets p (Hashtbl.create 16);
              Hashtbl.replace lists p (ref [])) plist;
  let add p t =
    let h = Hashtbl.find sets p in
    if Hashtbl.mem h t then false
    else (Hashtbl.add h t (); let l = Hashtbl.find lists p in l := t :: !l; true) in
  let cv = function C v -> v | _ -> assert false in
  List.iter (function Fact a -> ignore (add a.pred (List.map cv a.args)) | _ -> ()) cls;
  let rules = List.filter_map (function Rule (h, b) -> Some (h, b) | _ -> None) cls in
  (* match atom args against tuple, extending env *)
  let rec unify args vals env = match args, vals with
    | [], [] -> Some env
    | A :: ta, _ :: tv -> unify ta tv env
    | C c :: ta, v :: tv -> if c = v then unify ta tv env else None
    | V x :: ta, v :: tv ->
      (match SM.find_opt x env with
       | Some w -> if w = v then unify ta tv env else None
       | None -> unify ta tv (SM.add x v env))
    | _ -> None in
  let tv env = function C c -> c | V x -> SM.find x env | A -> assert false in
  let k = Hashtbl.fold (fun _ v m -> max v m) strata 0 in
  for i = 0 to k do
    let rs = List.filter (fun (h, _) -> Hashtbl.find strata h.pred = i) rules in
    let changed = ref true in
    while !changed do
      changed := false;
      let newf = ref [] in
      List.iter (fun (h, body) ->
        let poss = List.filter_map (function Pos a -> Some a | _ -> None) body in
        let rest = List.filter (function Pos _ -> false | _ -> true) body in
        let rec go atoms env = match atoms with
          | a :: more ->
            List.iter (fun t ->
              match unify a.args t env with
              | Some e -> go more e
              | None -> ()) !(Hashtbl.find lists a.pred)
          | [] ->
            let ok = List.for_all (function
              | Cmp (op, a, b) ->
                let x = tv env a and y = tv env b in
                (match op with
                 | Eq -> x = y
                 | Ne -> x <> y
                 | Lt -> cmp_val x y < 0
                 | Le -> cmp_val x y <= 0)
              | Neg a ->
                if has_anon a.args then
                  not (List.exists (fun t -> unify a.args t env <> None)
                         !(Hashtbl.find lists a.pred))
                else not (Hashtbl.mem (Hashtbl.find sets a.pred)
                            (List.map (tv env) a.args))
              | Pos _ -> true) rest in
            if ok then newf := (h.pred, List.map (tv env) h.args) :: !newf in
        go poss SM.empty) rs;
      List.iter (fun (p, t) -> if add p t then changed := true) !newf
    done
  done;
  let out = Buffer.create 4096 in
  let showt = function C v -> show v | V x -> x | A -> "_" in
  (* the distinct answer tuples of a query, with the named variables in order *)
  let answers a =
    let vs = List.fold_left (fun acc t -> match t with
      | V x when not (List.mem x acc) -> acc @ [x] | _ -> acc) [] a.args in
    let tuples = List.filter_map (fun t ->
      match unify a.args t SM.empty with
      | Some e -> Some (List.map (fun x -> SM.find x e) vs)
      | None -> None) !(Hashtbl.find lists a.pred) in
    (vs, List.sort_uniq lcmp tuples) in
  List.iter (function
    | Query (counting, a) ->
      Buffer.add_string out ((if counting then "?- count " else "?- ") ^ a.pred ^
        (if a.args = [] then "" else "(" ^ String.concat ", " (List.map showt a.args) ^ ")")
        ^ ".\n");
      let (vs, tuples) = answers a in
      if counting then
        Buffer.add_string out ("count = " ^ string_of_int (List.length tuples) ^ "\n")
      else if vs = [] then
        Buffer.add_string out (if tuples = [] then "no\n" else "yes\n")
      else if tuples = [] then Buffer.add_string out "no\n"
      else
        List.iter (fun t ->
          Buffer.add_string out
            (String.concat ", " (List.map2 (fun x v -> x ^ " = " ^ show v) vs t) ^ "\n"))
          tuples
    | _ -> ()) cls;
  print_string (Buffer.contents out)
