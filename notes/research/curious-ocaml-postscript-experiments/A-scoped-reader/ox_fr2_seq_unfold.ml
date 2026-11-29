(* Friction 2: Seq.unfold over the local reader, consumed inside. *)
let with_lines = Oxcaml_scoped.with_lines
let two = with_lines "three.txt" (fun next ->
  List.of_seq (Seq.take 2 (Seq.unfold (fun () ->
    Option.map (fun x -> (x, ())) (next ())) ())))
