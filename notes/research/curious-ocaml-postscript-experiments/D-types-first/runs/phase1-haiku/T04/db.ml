module Tuple = struct
  type t = Ast.value list

  let rec compare a b =
    match (a, b) with
    | [], [] -> 0
    | [], _ -> -1
    | _, [] -> 1
    | x :: xs, y :: ys ->
      let c = Value.compare x y in
      if c <> 0 then c else compare xs ys
end

module S = Set.Make (Tuple)

type t = (string, S.t) Hashtbl.t

let create () = Hashtbl.create 16

let get db p = match Hashtbl.find_opt db p with Some s -> s | None -> S.empty

let add db p vs =
  let s = get db p in
  if S.mem vs s then false
  else begin
    Hashtbl.replace db p (S.add vs s);
    true
  end

let mem db p vs = S.mem vs (get db p)

let tuples db p = S.elements (get db p)
