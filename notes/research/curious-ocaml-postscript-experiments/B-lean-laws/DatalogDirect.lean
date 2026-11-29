/- Probe 2: the saturation loop of projects/datalog/engine.ml (`run`, called by
   `saturate_with`), transcribed as directly as possible. Facts are any type with
   decidable equality; a database is a list of facts; a round takes the database
   and the delta and returns the heads it fires (OCaml: instances, then head_of). -/

structure Stats where
  rounds : Nat
  firings : Nat
  derived : List Nat

def dedup {F : Type} [DecidableEq F] : List F → List F
  | [] => []
  | x :: xs => if x ∈ xs then dedup xs else x :: dedup xs

def run {F : Type} [DecidableEq F] (round : List F → List F → List F)
    (db delta : List F) : List F × Stats :=
  let rec loop (n : Nat) (db delta : List F) (firings : Nat) (derived : List Nat) :
      List F × Stats :=
    let fired := round db delta
    let heads := dedup fired
    let fresh := heads.filter (· ∉ db)
    let firings := firings + fired.length
    let derived := fresh.length :: derived
    if fresh.isEmpty then
      (db, { rounds := n, firings, derived := derived.reverse })
    else loop (n + 1) (db ++ fresh) fresh firings derived
  loop 1 db delta 0 []

def saturateWith {F : Type} [DecidableEq F] (round : List F → List F → List F)
    (facts : List F) : List F × Stats :=
  let base := dedup facts
  run round base base
