module VL = Set.Make (struct
    type t = Value.t list

    let rec compare a b =
      match a, b with
      | [], [] -> 0
      | [], _ -> -1
      | _, [] -> 1
      | x :: xs, y :: ys ->
        let c = Value.compare x y in
        if c <> 0 then c else compare xs ys
  end)

module SM = Map.Make (String)

type fact = string * Value.t list

type t = VL.t SM.t

let empty = SM.empty

let add (p, args) db =
  let s = match SM.find_opt p db with Some s -> s | None -> VL.empty in
  SM.add p (VL.add args s) db

let mem (p, args) db =
  match SM.find_opt p db with Some s -> VL.mem args s | None -> false

let facts_of db p =
  match SM.find_opt p db with Some s -> VL.elements s | None -> []
