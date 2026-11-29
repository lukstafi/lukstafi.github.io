(* Shared types: the things a Datalog program contains. *)

(* A value: an identifier, an integer or a string. *)
type value = Int of int | Sym of string | Str of string

(* A term in an atom or comparison. Anon is the anonymous variable. *)
type term = Const of value | Var of string | Anon

(* An atom: predicate name and its arguments (possibly none). *)
type atom = { pred : string; args : term list }

(* A body literal. *)
type literal =
  | Pos of atom
  | Neg of atom
  | Eq of term * term
  | Neq of term * term
  | Lt of term * term
  | Le of term * term

(* A top-level clause. *)
type clause =
  | Fact of atom
  | Rule of atom * literal list
  | Query of atom
  | CountQuery of atom

(* Static error categories, in priority order. *)
type error_category = Parse | Arity | Undefined | Unsafe | Unstratifiable

(* Total order on values: integers first (numeric), then identifiers (bytewise),
   then strings (by contents, bytewise). *)
let compare_value a b =
  match a, b with
  | Int x, Int y -> compare x y
  | Int _, _ -> -1
  | _, Int _ -> 1
  | Sym x, Sym y -> String.compare x y
  | Sym _, Str _ -> -1
  | Str _, Sym _ -> 1
  | Str x, Str y -> String.compare x y

(* A ground tuple of values. *)
type tuple = value list

let rec compare_tuple a b =
  match a, b with
  | [], [] -> 0
  | [], _ -> -1
  | _, [] -> 1
  | x :: xs, y :: ys ->
    let c = compare_value x y in
    if c <> 0 then c else compare_tuple xs ys

module TupleSet = Set.Make (struct
  type t = tuple
  let compare = compare_tuple
end)

(* A database: for each predicate name, its set of ground tuples. *)
type db = (string, TupleSet.t) Hashtbl.t

(* Assignment of predicate names to stratum numbers. *)
type strata = (string * int) list
