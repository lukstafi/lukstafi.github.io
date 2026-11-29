(** The first static-error category (parse excluded) of a program, if any. *)
val check : Types.clause list -> Types.category option
(** A stratum number for each predicate name; valid only for error-free programs. *)
val stratify : Types.clause list -> string -> int
(** Name printed after "error: " for a category. *)
val category_name : Types.category -> string
