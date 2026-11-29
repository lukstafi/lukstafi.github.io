open Ast

type error = Arity | Undefined | Unsafe | Unstratifiable

let name = function
  | Arity -> "arity"
  | Undefined -> "undefined"
  | Unsafe -> "unsafe"
  | Unstratifiable -> "unstratifiable"

let atoms_of = function
  | Fact a | Query a | CountQuery a -> [ a ]
  | Rule (h, body) ->
    h :: List.filter_map (function Pos a | Neg a -> Some a | _ -> None) body

let arity_error cls =
  let tbl = Hashtbl.create 16 in
  List.exists
    (fun c ->
       List.exists
         (fun a ->
            let k = List.length a.args in
            match Hashtbl.find_opt tbl a.pred with
            | None -> Hashtbl.add tbl a.pred k; false
            | Some k' -> k <> k')
         (atoms_of c))
    cls

(* a predicate is defined by a fact or by a rule head *)
let undefined_error cls =
  let defined = Hashtbl.create 16 in
  List.iter
    (function
      | Fact a | Rule (a, _) -> Hashtbl.replace defined a.pred ()
      | Query _ | CountQuery _ -> ())
    cls;
  let used a = not (Hashtbl.mem defined a.pred) in
  List.exists
    (function
      | Fact _ -> false
      | Rule (_, body) -> List.exists (function Pos a | Neg a -> used a | _ -> false) body
      | Query a | CountQuery a -> used a)
    cls

let vars_of_terms ts = List.filter_map (function Var v -> Some v | _ -> None) ts
let has_anon ts = List.exists (fun t -> t = Anon) ts

let comparison_terms body =
  List.concat_map
    (function Eq (a, b) | Neq (a, b) | Lt (a, b) | Le (a, b) -> [ a; b ] | _ -> [])
    body

let unsafe_clause = function
  | Query _ | CountQuery _ -> false
  | Fact a -> List.exists (fun t -> match t with Const _ -> false | _ -> true) a.args
  | Rule (h, body) ->
    if has_anon h.args then true
    else begin
      let cmp_terms = comparison_terms body in
      if has_anon cmp_terms then true
      else begin
        let pos =
          List.concat_map (function Pos a -> vars_of_terms a.args | _ -> []) body in
        let need =
          vars_of_terms h.args
          @ List.concat_map (function Neg a -> vars_of_terms a.args | _ -> []) body
          @ vars_of_terms cmp_terms in
        List.exists (fun v -> not (List.mem v pos)) need
      end
    end

(* edges: (head, body pred, negative) *)
let edges cls =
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
    cls

let unstratifiable cls =
  let es = edges cls in
  let adj = Hashtbl.create 16 in
  List.iter (fun (h, q, _) -> Hashtbl.add adj h q) es;
  let reaches src dst =
    let seen = Hashtbl.create 16 in
    let rec go x =
      x = dst
      || (not (Hashtbl.mem seen x)
          && (Hashtbl.add seen x (); List.exists go (Hashtbl.find_all adj x)))
    in
    go src
  in
  List.exists (fun (h, q, neg) -> neg && reaches q h) es

let check cls =
  if arity_error cls then Some Arity
  else if undefined_error cls then Some Undefined
  else if List.exists unsafe_clause cls then Some Unsafe
  else if unstratifiable cls then Some Unstratifiable
  else None

let stratify cls =
  let es = edges cls in
  let s = Hashtbl.create 16 in
  let get p = try Hashtbl.find s p with Not_found -> 0 in
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter
      (fun (h, q, neg) ->
         let need = get q + if neg then 1 else 0 in
         if get h < need then (Hashtbl.replace s h need; changed := true))
      es
  done;
  get
