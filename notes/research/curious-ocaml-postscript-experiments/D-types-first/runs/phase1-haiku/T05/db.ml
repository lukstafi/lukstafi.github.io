(* Facts of one predicate: a set of tuples, and an index from the first argument. *)
type relation = {
  all : (Value.t list, unit) Hashtbl.t;
  by_first : (Value.t, Value.t list) Hashtbl.t; (* several bindings per key allowed *)
}

type t = (string, relation) Hashtbl.t

let create () : t = Hashtbl.create 64

let relation db p =
  match Hashtbl.find_opt db p with
  | Some r -> r
  | None ->
    let r = { all = Hashtbl.create 16; by_first = Hashtbl.create 16 } in
    Hashtbl.replace db p r;
    r

let add db p vals =
  let r = relation db p in
  if Hashtbl.mem r.all vals then false
  else begin
    Hashtbl.replace r.all vals ();
    (match vals with
     | v :: _ -> Hashtbl.add r.by_first v vals
     | [] -> ());
    true
  end

let mem db p vals =
  match Hashtbl.find_opt db p with
  | Some r -> Hashtbl.mem r.all vals
  | None -> false

let facts db p =
  match Hashtbl.find_opt db p with
  | Some r -> Hashtbl.fold (fun vals () acc -> vals :: acc) r.all []
  | None -> []

let facts_by_first db p v =
  match Hashtbl.find_opt db p with
  | Some r -> Hashtbl.find_all r.by_first v
  | None -> []
