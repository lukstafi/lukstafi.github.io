(* Bottom-up evaluation of a checked program to its model (SPEC section 5). *)

(* The set of ground facts of the model, grouped by predicate name. *)
type model

(* An assignment of values to named variables. Each variable occurs at most once. *)
type env = (string * Types.value) list

(* The model of a program that passed Static.check: strata in increasing order,
   each saturated under its rules, negation judged against the model so far. *)
val compute : Types.program -> model

(* One env per fact of the atom's predicate that matches the atom: constants and
   bound variables must agree, "_" matches anything, and a repeated named
   variable must take one value. The atom's arity equals each fact's arity. *)
val matches : model -> Types.atom -> env list
