open Types

let read_all () =
  let buf = Buffer.create 4096 in
  let chunk = Bytes.create 4096 in
  let rec loop () =
    let n = input stdin chunk 0 (Bytes.length chunk) in
    if n > 0 then begin
      Buffer.add_subbytes buf chunk 0 n;
      loop ()
    end
  in
  loop ();
  Buffer.contents buf

let category_name = function
  | Parse -> "parse"
  | Arity -> "arity"
  | Unsafe -> "unsafe"
  | Unstratifiable -> "unstratifiable"

let () =
  let src = read_all () in
  let fail cat =
    print_string ("error: " ^ category_name cat ^ "\n");
    exit 1
  in
  match Parser.parse src with
  | exception Parser.Parse_error -> fail Parse
  | prog -> (
      match Checks.first_static_error prog with
      | Some cat -> fail cat
      | None ->
          let model = Eval.compute prog in
          List.iter
            (function
              | Query a ->
                  List.iter (fun line -> print_string (line ^ "\n")) (Output.render_query model a)
              | Fact _ | Rule _ -> ())
            prog;
          exit 0)
