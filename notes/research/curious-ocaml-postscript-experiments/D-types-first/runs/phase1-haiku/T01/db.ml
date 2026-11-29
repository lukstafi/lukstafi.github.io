type tuple = Value.t list

module PMap = Map.Make (String)

module TSet = Set.Make (struct
  type t = tuple

  let compare = List.compare Value.compare
end)

type t = { rels : TSet.t PMap.t; count : int }

let empty = { rels = PMap.empty; count = 0 }

let rel p db = match PMap.find_opt p db.rels with Some s -> s | None -> TSet.empty

let add p tu db =
  let s = rel p db in
  if TSet.mem tu s then db
  else { rels = PMap.add p (TSet.add tu s) db.rels; count = db.count + 1 }

let mem p tu db = TSet.mem tu (rel p db)

let tuples p db = TSet.elements (rel p db)

let size db = db.count
