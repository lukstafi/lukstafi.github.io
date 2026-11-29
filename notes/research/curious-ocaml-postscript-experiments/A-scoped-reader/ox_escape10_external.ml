(* Escape 10 (UNSAFE, a cast): a user-declared identity external whose
   mode annotations lie. Like Obj.magic, this is outside the safe language. *)
external leak : 'a @ local -> 'a = "%identity"
let escaped =
  Oxcaml_scoped.with_lines "three.txt" (fun next -> leak next)
let () =
  try ignore (escaped ())
  with Invalid_argument m -> Printf.printf "Invalid_argument %S\n" m
