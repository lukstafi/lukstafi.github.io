# Experiment A: the scoped reader and the one-shot continuation

Run on 28 Nov 2026 on this machine (macOS, arm64). Toolchains: OCaml 5.5.1, OxCaml 5.4.0+ox, rustc 1.100.1, Lean 4.36.0.

Every output below was produced by `run_all.sh`, which copies the sources in this directory to a build directory outside the repository, builds and runs each program, and writes one log per step. The outputs are pasted from those logs by a script, unedited except that `/Users/lukstafi` is shortened to `~`. Each block begins with the command line (`$ ...`), followed by its output and `[exit N]`. When a compile succeeds and the program is run, the run follows in the same block. To reproduce: `./run_all.sh <build-dir>`.

All programs read a file `three.txt` with the lines `first`, `second`, `third`.

## 1. OCaml 5.5.1, the book's module

### `ocaml_scoped.ml`

The book's `with_source` and `with_lines`, unchanged (the code is identical to `projects/streams/scoped.ml`), plus a test harness. `with_lines_spy` is `with_lines` with a `close` that prints and a slot that keeps the channel, so the harness can test afterwards whether the channel was closed.

```
$ opam exec --switch=5.5.1 -- ocamlfind ocamlopt -package unix ocaml_scoped.ml -o ocaml_scoped
[exit 0]
$ ./ocaml_scoped
(a) early termination
  [close_in_noerr called]
  read: first, second
  channel after scope: closed (input_line raises Sys_error Bad file descriptor)
(b) consumer raises
  [close_in_noerr called]
  caught Failure "consumer gave up"
  channel after scope: closed (input_line raises Sys_error Bad file descriptor)
(c1) consumer returns next
  Invalid_argument "reader used outside its scope"
(c2) consumer returns a closure calling next
  Invalid_argument "reader used outside its scope"
(c3) escaped reader called, exception not caught
Fatal error: exception Invalid_argument("reader used outside its scope")
[exit 2]
```

(a) Two lines were read, `close_in_noerr` ran, and the channel was closed although `third` was never read. (b) When the consumer raises, the channel is closed as well. (c) The escapes `fun next -> next` and `fun next -> fun () -> next ()` compile without any warning. Calling the escaped reader raises `Invalid_argument "reader used outside its scope"` at run time; uncaught, it kills the program (exit 2).

### `ocaml_pos_in_closed.ml` (side check)

The first version of the harness tested closure with `pos_in`, and it reported the closed channel as open. This program shows why.

```
$ opam exec --switch=5.5.1 -- ocamlopt ocaml_pos_in_closed.ml -o ocaml_pos_in_closed
[exit 0]
$ ./ocaml_pos_in_closed
pos_in after close_in returned 0
input_line raised Sys_error Bad file descriptor
[exit 0]
```

`pos_in` on a closed `in_channel` returns 0 without raising; `input_line` raises. The harness therefore uses `input_line`.

## 2. OxCaml 5.4.0+ox

### `oxcaml_scoped.ml`: the module

The book's module with a single change: the parameter `consume` is annotated so that it receives the reader at mode `local`.

```ocaml
let with_source ~acquire ~read ~close
    (consume : (unit -> 'b option) @ local -> 'a) =
```

The function bodies are unchanged. The inferred interface:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -i oxcaml_scoped.ml
val with_source :
  acquire:(unit -> 'c) ->
  read:('c -> 'b option) ->
  close:('c -> unit) -> ((unit -> 'b option) @ local -> 'a) -> 'a
val with_lines : string -> ((unit -> string option) @ local -> 'a) -> 'a
[exit 0]
```

`oxcaml_scoped_min.ml` has the shortest annotation that I found, `(consume : _ @ local -> _)`, in place of `consume`:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -i oxcaml_scoped_min.ml
val with_source :
  acquire:(unit -> 'a) ->
  read:('a -> 'b) -> close:('a -> unit) -> ((unit -> 'b) @ local -> 'c) -> 'c
val with_lines : string -> ((unit -> string option) @ local -> 'a) -> 'a
[exit 0]
```

Both versions keep the `active` flag and the `invalid_arg` branch, so that the experiment can ask whether that branch is still reachable.

### `oxcaml_use.ml`: normal use still compiles and runs

```
$ opam exec --switch=5.4.0+ox -- ocamlopt oxcaml_scoped.ml oxcaml_use.ml -o oxcaml_use
[exit 0]
$ ./oxcaml_use
(a) early termination
  [close_in_noerr called]
  read: first, second
  channel after scope: closed (input_line raises Sys_error Bad file descriptor)
(b) consumer raises
  [close_in_noerr called]
  caught Failure "consumer gave up"
  channel after scope: closed (input_line raises Sys_error Bad file descriptor)
(d) a string read inside leaves the scope: first
[exit 0]
```

Early termination (a) and the raising consumer (b) behave as in OCaml. A string that was read inside the scope can leave it (d): the reader is local, the values it returns are not.

### The three escapes

`ox_escape1_return.ml`, the consumer returns the reader:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_escape1_return.ml
File "ox_escape1_return.ml", line 2, characters 64-68:
2 | let escaped = Oxcaml_scoped.with_lines "three.txt" (fun next -> next)
                                                                    ^^^^
Error: This value is local to the parent region but is expected to be global.
[exit 2]
```

`ox_escape2_ref.ml`, the consumer stores the reader in a global `ref`:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_escape2_ref.ml
File "ox_escape2_ref.ml", line 3, characters 73-77:
3 | let () = Oxcaml_scoped.with_lines "three.txt" (fun next -> stash := Some next)
                                                                             ^^^^
Error: This value is local to the parent region
       but is expected to be global
         because it is contained (via constructor Some) in the value at file "ox_escape2_ref.ml", line 3, characters 68-77
         which is expected to be global.
[exit 2]
```

`ox_escape3_closure.ml`, the consumer returns a closure that captures the reader:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_escape3_closure.ml
File "ox_escape3_closure.ml", line 3, characters 62-66:
3 |   Oxcaml_scoped.with_lines "three.txt" (fun next -> fun () -> next ())
                                                                  ^^^^
Error: The value next is local to the parent region
       but is expected to be global
         because it is used inside the function at file "ox_escape3_closure.ml", line 3, characters 52-69
         which is expected to be global.
[exit 2]
```

All three are compile-time errors.

### Can a well-typed client still reach `invalid_arg "reader used outside its scope"`?

I tried every route I could think of. Each attempt is its own file.

`ox_escape4_exn.ml`, raise an exception that carries the reader:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_escape4_exn.ml
File "ox_escape4_exn.ml", line 4, characters 68-72:
4 |   try Oxcaml_scoped.with_lines "three.txt" (fun next -> raise (Leak next))
                                                                        ^^^^
Error: This value is local to the parent region
       but is expected to be global
         because it is contained (via constructor Leak) in the value at file "ox_escape4_exn.ml", line 4, characters 62-73
         which is expected to be global.
[exit 2]
```

`ox_escape5_mutable.ml`, a mutable field of a record allocated locally outside the scope (rejected first because the consumer closure must be global and so cannot capture a local record):

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_escape5_mutable.ml
File "ox_escape5_mutable.ml", line 6, characters 52-53:
6 |   Oxcaml_scoped.with_lines "three.txt" (fun next -> c.f <- Some next);
                                                        ^
Error: The value c is local
       but is expected to be global
         because it is used inside the function at file "ox_escape5_mutable.ml", line 6, characters 39-69
         which is expected to be global.
[exit 2]
```

`ox_escape5b_mutable_global.ml`, a mutable field of a global record:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_escape5b_mutable_global.ml
File "ox_escape5b_mutable_global.ml", line 5, characters 64-68:
5 |   Oxcaml_scoped.with_lines "three.txt" (fun next -> c.f <- Some next);
                                                                    ^^^^
Error: This value is local to the parent region
       but is expected to be global
         because it is contained (via constructor Some) in the value at file "ox_escape5b_mutable_global.ml", line 5, characters 59-68
         which is expected to be global.
[exit 2]
```

`ox_escape5c_mutable_local_field.ml`, a mutable field declared with the modality `@@ local`. The declaration is accepted; the assignment is not:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_escape5c_mutable_local_field.ml
File "ox_escape5c_mutable_local_field.ml", line 6, characters 64-68:
6 |   Oxcaml_scoped.with_lines "three.txt" (fun next -> c.f <- Some next);
                                                                    ^^^^
Error: This value is local to the parent region
       but is expected to be global
         because it is contained (via constructor Some) in the value at file "ox_escape5c_mutable_local_field.ml", line 6, characters 59-68
         which is expected to be global.
[exit 2]
```

`ox_escape5d_local_cell_local_consumer.ml`, a local record with a `@@ local` mutable field, captured by a consumer that is itself local (this needs its own copy of `with_lines` whose `consume` is `@ local`, called with `[@nontail]`):

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_escape5d_local_cell_local_consumer.ml
File "ox_escape5d_local_cell_local_consumer.ml", line 15, characters 53-57:
15 |   with_lines_lc "three.txt" (fun next -> c.f <- Some next);
                                                          ^^^^
Error: This value is local to the parent region
       but is expected to be global
         because it is contained (via constructor Some) in the value at file "ox_escape5d_local_cell_local_consumer.ml", line 15, characters 48-57
         which is expected to be global.
[exit 2]
```

`ox_escape6_magic.ml`, `Obj.magic`. In OxCaml, `Obj.magic : 'a -> 'b` takes its argument at the default mode, global, so it does not accept a local value:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_escape6_magic.ml
File "ox_escape6_magic.ml", line 3, characters 62-66:
3 |   Oxcaml_scoped.with_lines "three.txt" (fun next -> Obj.magic next)
                                                                  ^^^^
Error: This value is local to the parent region but is expected to be global.
[exit 2]
```

`ox_escape7_effect.ml`, perform an effect that carries the reader to a handler outside the scope:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_escape7_effect.ml
File "ox_escape7_effect.ml", line 7, characters 23-37:
7 |           (fun next -> Effect.perform (Leak next)) with
                           ^^^^^^^^^^^^^^
Alert unsafe_effects: Stdlib.Effect.perform
Use [Effect.Safe.perform]. [Effect.perform] may not function correctly on Js_of_ocaml

File "ox_escape7_effect.ml", line 7, characters 44-48:
7 |           (fun next -> Effect.perform (Leak next)) with
                                                ^^^^
Error: This value is local to the parent region
       but is expected to be global
         because it is contained (via constructor Leak) in the value at file "ox_escape7_effect.ml", line 7, characters 38-49
         which is expected to be global.
[exit 2]
```

`ox_escape8_exclave.ml`, return the reader with `exclave_`:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_escape8_exclave.ml
File "ox_escape8_exclave.ml", line 3, characters 52-65:
3 |   Oxcaml_scoped.with_lines "three.txt" (fun next -> exclave_ next)
                                                        ^^^^^^^^^^^^^
Error: This expression is local because it is an exclave,
       but was expected otherwise.
[exit 2]
```

`ox_escape9_lazy.ml`, a lazy value that calls the reader when forced:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_escape9_lazy.ml
File "ox_escape9_lazy.ml", line 3, characters 58-62:
3 |   Oxcaml_scoped.with_lines "three.txt" (fun next -> lazy (next ()))
                                                              ^^^^
Error: The value next is local to the parent region
       but is expected to be global
         because it is used inside the lazy expression at file "ox_escape9_lazy.ml", line 3, characters 52-66
         which is expected to be global.
[exit 2]
```

`ox_escape11_curried.ml`, a curried consumer `fun next () -> next ()`, so that `with_lines` would return the partial application:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_escape11_curried.ml
File "ox_escape11_curried.ml", line 3, characters 51-75:
3 | let escaped = Oxcaml_scoped.with_lines "three.txt" (fun next () -> next ())
                                                       ^^^^^^^^^^^^^^^^^^^^^^^^
Error: This function or one of its parameters escape their region
       when it is partially applied.
[exit 2]
```

`ox_escape12_domain.ml`, hand the reader to another domain:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_escape12_domain.ml
File "ox_escape12_domain.ml", line 3, characters 10-22:
3 |   ignore (Domain.spawn (fun () -> next ())))
              ^^^^^^^^^^^^
Alert do_not_spawn_domains: Stdlib.Domain.spawn
User programs should never spawn domains. To execute a function on a domain, use [Multicore] from the threading library. This is because spawning more than [recommended_domain_count] domains (the CPU core count) will significantly degrade GC performance. Using both [Domain.spawn] and [Multicore] can cause [Multicore] to abort.

File "ox_escape12_domain.ml", line 3, characters 10-22:
3 |   ignore (Domain.spawn (fun () -> next ())))
              ^^^^^^^^^^^^
Alert unsafe_multidomain: Stdlib.Domain.spawn
Use [Domain.Safe.spawn].

File "ox_escape12_domain.ml", line 3, characters 34-38:
3 |   ignore (Domain.spawn (fun () -> next ())))
                                      ^^^^
Error: The value next is local to the parent region
       but is expected to be global
         because it is used inside the function at file "ox_escape12_domain.ml", line 3, characters 23-42
         which is expected to be global.
[exit 2]
```

`ox_escape10_external.ml` (UNSAFE, a cast). A user-declared `external leak : 'a @ local -> 'a = "%identity"` lies about modes, the way `Obj.magic` lies about types. It compiles without any alert, and the branch is reached:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt oxcaml_scoped.ml ox_escape10_external.ml -o ox_escape10_external
[exit 0]
$ ./ox_escape10_external
Invalid_argument "reader used outside its scope"
[exit 0]
```

Answer: I found no way for a client written in the safe language to reach the `invalid_arg` branch. Twelve attempts, eleven of them safe, failed to compile. The only one that compiled is a hand-written `%identity` external with a false mode signature. The compiler gives no warning for it, and it is as unsafe as `Obj.magic`. With the `local` annotation the flag is a guard against unsafe code only. I did not prove that no other route exists.

### Suspension inside the scope: the resource is not released

This probe is not in the brief, but it bears on the second promise of the module ("released however the consumer finishes"). The consumer performs an effect while inside the scope; the handler, outside `with_lines`, does not resume the continuation.

`suspend_leak_ocaml.ml` (OCaml 5.5.1, the book's module):

```
$ opam exec --switch=5.5.1 -- ocamlopt suspend_leak_ocaml.ml -o suspend_leak_ocaml
[exit 0]
$ ./suspend_leak_ocaml
after the scope was left: closes = 0
[exit 0]
```

`suspend_leak_oxcaml.ml` (OxCaml, local reader, legacy `Effect.perform`):

```
$ opam exec --switch=5.4.0+ox -- ocamlopt suspend_leak_oxcaml.ml -o suspend_leak_oxcaml
File "suspend_leak_oxcaml.ml", line 25, characters 38-52:
25 |        (fun next -> ignore (next ()); Effect.perform Pause; ignore (next ()))
                                           ^^^^^^^^^^^^^^
Alert unsafe_effects: Stdlib.Effect.perform
Use [Effect.Safe.perform]. [Effect.perform] may not function correctly on Js_of_ocaml
[exit 0]
$ ./suspend_leak_oxcaml
after the scope was left: closes = 0
[exit 0]
```

`suspend_leak_oxcaml_safe.ml` (OxCaml, `Effect.Safe.perform` with the handler token `h`). The consumer must capture the local token, and the book-shaped module wants a global consumer:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt suspend_leak_oxcaml_safe.ml -o suspend_leak_oxcaml_safe
File "suspend_leak_oxcaml_safe.ml", line 23, characters 60-61:
23 |          (fun next -> ignore (next ()); Effect.Safe.perform h Pause))
                                                                 ^
Error: The value h is local to the parent region
       but is expected to be global
         because it is used inside the function at file "suspend_leak_oxcaml_safe.ml", line 23, characters 9-68
         which is expected to be global.
[exit 2]
```

`suspend_leak_oxcaml_safe_localconsumer.ml`: the same, with `with_source` changed to take `(consume : (_ @ local -> _) @ local)` and both the inner and outer calls marked `[@nontail]`:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt suspend_leak_oxcaml_safe_localconsumer.ml -o suspend_leak_oxcaml_safe_localconsumer
[exit 0]
$ ./suspend_leak_oxcaml_safe_localconsumer
after the scope was left: closes = 0
[exit 0]
```

In all three versions that compile, `close` never runs: the file stays open after the scope has been left, and nothing reports it. The local mode keeps the reader from escaping, but it does not stop the scope from being abandoned midway. With the safe interface and the book's module shape, the consumer cannot perform an effect at all. If the module is relaxed so that it can, the leak returns.

### Library friction: using the local reader inside the consumer

Each file is compiled against `oxcaml_scoped.ml`. "Compiles" means exit 0.

| File | Code inside the consumer | Result | Smallest fix found |
|---|---|---|---|
| `ox_fr1_list_init.ml` | `List.init 2 (fun _ -> next ())` | error | own `init_local` with `(f @ local)` **and** `[@nontail]` on the call (`ox_fix1_list_init.ml`); the annotation alone is not enough (`ox_fix1b_list_init_nonontail.ml`) |
| `ox_fr2_seq_unfold.ml` | `Seq.unfold (fun () -> ... next () ...)` | error | none within `Seq`: a `Seq.t` is a global closure (no `@ local` anywhere in `seq.mli`); rewrite as a loop or a local stream |
| `ox_fr3a_option_map.ml` | `Option.map String.length (next ())` | compiles | (the closure does not capture `next`) |
| `ox_fr3b_option_map_capture.ml` | `Option.map (fun a -> (a, next ())) (next ())` | error | `match next () with None -> None \| Some a -> Some (a, next ())` (`ox_fix3b_option_match.ml`) |
| `ox_fr4a_take_unannotated.ml` | top-level `let rec take n next = ...`, no annotation | compiles | mode inference gives `take` the type `int -> (unit -> 'a option) @ local -> 'a list` |
| `ox_fr4d_take_legacy_sig.ml` | the same `take` behind `sig val take : int -> (unit -> 'a option) -> 'a list end` | error | write `@ local` in the signature |
| `ox_fr4b_take_annotated.ml` | top-level `take` with `(next @ local)` | compiles, runs | — |
| `ox_fr4c_take_inner.ml` | `let rec take n = ... next () ...` inside the consumer, then `take 2` | error | `take 2 [@nontail]` (`ox_fix4c_take_inner_nontail.ml`) |
| `ox_fr5_fun_protect.ml` | `Fun.protect ~finally (fun () -> next ())` | error | `[@nontail]` on the `Fun.protect` application (`ox_fix5_fun_protect_nontail.ml`) |
| `ox_fr6_loops.ml` | `for` loop and `while` loop calling `next` | compiles, runs | — |
| `ox_fr7_list_iter.ml` | `List.iter (fun _ -> ignore (next ())) [1; 2]` | error | a `for` loop |
| `ox_fr8_book_first_lines.ml` | the book's `first_lines`: `stake n (stream_of_reader next)` | error | a second stream type whose tails return local streams and whose element field is `@@ global`, `exclave_` in two places, `(s @ local)`, `(next @ local)`, `[@nontail]` (`ox_fix8_local_stream.ml`); without `@@ global` it fails again (`ox_fix8a_local_stream_no_global.ml`) |

The messages, in table order:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_fr1_list_init.ml
File "ox_fr1_list_init.ml", line 3, characters 68-72:
3 | let two = with_lines "three.txt" (fun next -> List.init 2 (fun _ -> next ()))
                                                                        ^^^^
Error: The value next is local to the parent region
       but is expected to be global
         because it is used inside the function at file "ox_fr1_list_init.ml", line 3, characters 58-76
         which is expected to be global.
[exit 2]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt oxcaml_scoped.ml ox_fix1_list_init.ml -o ox_fix1_list_init
[exit 0]
$ ./ox_fix1_list_init
first, second
[exit 0]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_fix1b_list_init_nonontail.ml
File "ox_fix1b_list_init_nonontail.ml", line 6, characters 27-31:
6 |   init_local 0 2 (fun _ -> next ()))
                               ^^^^
Error: The value next is local to the parent region
       but is expected to be global
         because it is used inside the function at file "ox_fix1b_list_init_nonontail.ml", line 6, characters 17-35
         which is expected to be global because it is an allocation
         which is expected to be local to the parent region or global
         because it is an argument in a tail call.
[exit 2]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_fr2_seq_unfold.ml
File "ox_fr2_seq_unfold.ml", line 5, characters 35-39:
5 |     Option.map (fun x -> (x, ())) (next ())) ())))
                                       ^^^^
Error: The value next is local to the parent region
       but is expected to be global
         because it is used inside the function at file "ox_fr2_seq_unfold.ml", lines 4-5, characters 38-44
         which is expected to be global.
[exit 2]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_fr3a_option_map.ml
[exit 0]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_fr3b_option_map_capture.ml
File "ox_fr3b_option_map_capture.ml", line 4, characters 27-31:
4 |   Option.map (fun a -> (a, next ())) (next ()))
                               ^^^^
Error: The value next is local to the parent region
       but is expected to be global
         because it is used inside the function at file "ox_fr3b_option_map_capture.ml", line 4, characters 13-36
         which is expected to be global.
[exit 2]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_fix3b_option_match.ml
[exit 0]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_fr4a_take_unannotated.ml
[exit 0]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt -i ox_fr4a_take_unannotated.ml
val with_lines : string -> ((unit -> string option) @ local -> 'a) -> 'a
val take : int -> (unit -> 'a option) @ local -> 'a list
val two : string list
[exit 0]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_fr4d_take_legacy_sig.ml
File "ox_fr4d_take_legacy_sig.ml", line 9, characters 55-59:
9 | let two = with_lines "three.txt" (fun next -> M.take 2 next)
                                                           ^^^^
Error: This value is local to the parent region but is expected to be global.
[exit 2]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt oxcaml_scoped.ml ox_fr4b_take_annotated.ml -o ox_fr4b_take_annotated
[exit 0]
$ ./ox_fr4b_take_annotated
first, second
[exit 0]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt oxcaml_scoped.ml ox_fr4c_take_inner.ml -o ox_fr4c_take_inner
File "ox_fr4c_take_inner.ml", line 7, characters 2-6:
7 |   take 2)
      ^^^^
Error: This value is local
         because it is allocated at file "ox_fr4c_take_inner.ml", lines 4-6, characters 15-63 containing data
         which is local to the parent region
         because it closes over the value next at file "ox_fr4c_take_inner.ml", line 6, characters 10-14
         which is local to the parent region.
       However, the highlighted expression is expected to be local to the parent region or global
         because it is the function in a tail call.
[exit 2]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt oxcaml_scoped.ml ox_fix4c_take_inner_nontail.ml -o ox_fix4c_take_inner_nontail
[exit 0]
$ ./ox_fix4c_take_inner_nontail
first, second
[exit 0]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_fr5_fun_protect.ml
File "ox_fr5_fun_protect.ml", line 5, characters 15-19:
5 |     (fun () -> next ()))
                   ^^^^
Error: The value next is local to the parent region
       but is expected to be global
         because it is used inside the function at file "ox_fr5_fun_protect.ml", line 5, characters 4-23
         which is expected to be global because it is an allocation
         which is expected to be local to the parent region or global
         because it is an argument in a tail call.
[exit 2]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt oxcaml_scoped.ml ox_fix5_fun_protect_nontail.ml -o ox_fix5_fun_protect_nontail
[exit 0]
$ ./ox_fix5_fun_protect_nontail
inner finally
first
[exit 0]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt oxcaml_scoped.ml ox_fr6_loops.ml -o ox_fr6_loops
[exit 0]
$ ./ox_fr6_loops
first
second
while: first
while: second
while: third
[exit 0]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_fr7_list_iter.ml
File "ox_fr7_list_iter.ml", line 4, characters 30-34:
4 |   List.iter (fun _ -> ignore (next ())) [1; 2])
                                  ^^^^
Error: The value next is local to the parent region
       but is expected to be global
         because it is used inside the function at file "ox_fr7_list_iter.ml", line 4, characters 12-39
         which is expected to be global.
[exit 2]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_fr8_book_first_lines.ml
File "ox_fr8_book_first_lines.ml", line 13, characters 61-65:
13 |   with_lines filename (fun next -> stake n (stream_of_reader next))
                                                                  ^^^^
Error: This value is local to the parent region but is expected to be global.
[exit 2]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_fix8a_local_stream_no_global.ml
File "ox_fix8a_local_stream_no_global.ml", line 7, characters 31-32:
7 |   | LCons (a, t) when n > 0 -> a :: lstake (n - 1) (t ())
                                   ^
Error: This value is local to the parent region
         because it is contained (via constructor LCons) in the value at file "ox_fix8a_local_stream_no_global.ml", line 7, characters 4-16
         which is local to the parent region.
       However, the highlighted expression is expected to be global
         because it is contained (via constructor ::) in the value at file "ox_fix8a_local_stream_no_global.ml", line 7, characters 31-57
         which is expected to be global because it is an allocation
         which is expected to be local to the parent region or global
         because it is a function return value.
         Hint: Use exclave_ to return a local value.
[exit 2]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt oxcaml_scoped.ml ox_fix8_local_stream.ml -o ox_fix8_local_stream
[exit 0]
$ ./ox_fix8_local_stream
first, second
[exit 0]
```

`Fun.protect` is declared in the installed `fun.mli` as `finally:(unit -> unit) @ local once -> (unit -> 'a) @ local once -> 'a`, so it does accept local closures. It still fails in tail position: a local closure cannot be allocated in the region that a tail call releases, and the message reports this as "expected to be global because it is an allocation which is expected to be local to the parent region or global because it is an argument in a tail call". The same `[@nontail]` was needed in fix 1, fix 4c and fix 8. The Chapter 8 code path that the book actually uses (`first_lines` over `stream_of_reader`) does not compile against the OxCaml module. It compiles only after the stream type is rewritten (`ox_fix8_local_stream.ml`: the `lstream` type, `lstake` and `lstream_of_reader`, and `first_lines` with `[@nontail]`).

## 3. Rust 1.100.1

### (a) Direct translation: `with_lines(path, |next| ...)`

`rust_a_with_lines.rs`. The reader is `&mut dyn FnMut() -> Option<String>`, borrowed from a closure local to `with_lines`. The file is wrapped in a `Noisy` struct whose `Drop` prints. No lifetime is written anywhere; all are elided.

```
$ ~/.cargo/bin/rustc --edition 2024 rust_a_with_lines.rs -o rust_a_with_lines
[exit 0]
$ ./rust_a_with_lines
(a) early termination
  [file closed]
  read: [Some("first"), Some("second")]
(b) consumer panics

thread 'main' (137389139) panicked at rust_a_with_lines.rs:28:50:
consumer gave up
note: run with `RUST_BACKTRACE=1` environment variable to display a backtrace
  [file closed]
  catch_unwind returned is_err = true
[exit 0]
```

The file is closed after two reads, and on a panic during unwinding.

`rust_a_escape1_return.rs`, the consumer returns the reader:

```
$ ~/.cargo/bin/rustc --edition 2024 rust_a_escape1_return.rs -o rust_a_escape1_return
error: lifetime may not live long enough
  --> rust_a_escape1_return.rs:10:50
   |
10 |     let escaped = with_lines("three.txt", |next| next);
   |                                            ----- ^^^^ returning this value requires that `'1` must outlive `'2`
   |                                            |   |
   |                                            |   return type of closure is &mut (dyn FnMut() -> Option<String> + '2)
   |                                            has type `&'1 mut (dyn FnMut() -> Option<String> + '1)`
   |
   = note: requirement occurs because of a mutable reference to `dyn FnMut() -> Option<String>`
   = note: mutable references are invariant over their type parameter
   = help: see <https://doc.rust-lang.org/nomicon/subtyping.html> for more information about variance

error: aborting due to 1 previous error

[exit 1]
```

`rust_a_escape2_store.rs`, the consumer stores the reader in a variable declared outside (the analogue of a `ref` that outlives the scope):

```
$ ~/.cargo/bin/rustc --edition 2024 rust_a_escape2_store.rs -o rust_a_escape2_store
error[E0521]: borrowed data escapes outside of closure
  --> rust_a_escape2_store.rs:12:38
   |
11 |     let mut stash: Option<&mut dyn FnMut() -> Option<String>> = None;
   |         --------- `stash` declared here, outside of the closure body
12 |     with_lines("three.txt", |next| { stash = Some(next); });
   |                              ----    ^^^^^^^^^^^^^^^^^^ `next` escapes the closure body here
   |                              |
   |                              `next` is only valid in the closure body

error: aborting due to 1 previous error

For more information about this error, try `rustc --explain E0521`.
[exit 1]
```

`rust_a_escape3_closure.rs`, the consumer returns a closure capturing the reader:

```
$ ~/.cargo/bin/rustc --edition 2024 rust_a_escape3_closure.rs -o rust_a_escape3_closure
error: lifetime may not live long enough
  --> rust_a_escape3_closure.rs:10:54
   |
10 |     let mut escaped = with_lines("three.txt", |next| move || next());
   |                                                ----- ^^^^^^^^^^^^^^ returning this value requires that `'1` must outlive `'2`
   |                                                |   |
   |                                                |   return type of closure `{closure@rust_a_escape3_closure.rs:10:54: 10:61}` contains a lifetime `'2`
   |                                                has type `&'1 mut (dyn FnMut() -> Option<String> + '1)`
   |
   = note: requirement occurs because of a mutable reference to `dyn FnMut() -> Option<String>`
   = note: mutable references are invariant over their type parameter
   = help: see <https://doc.rust-lang.org/nomicon/subtyping.html> for more information about variance

error: aborting due to 1 previous error

[exit 1]
```

`rust_a_escape4_static.rs`, a real global (a `thread_local!` static):

```
$ ~/.cargo/bin/rustc --edition 2024 rust_a_escape4_static.rs -o rust_a_escape4_static
error[E0521]: borrowed data escapes outside of closure
  --> rust_a_escape4_static.rs:14:38
   |
14 |     with_lines("three.txt", |next| { STASH.with(|s| *s.borrow_mut() = Some(next)); });
   |                              ----    ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
   |                              |       |
   |                              |       `next` escapes the closure body here
   |                              |       argument requires that `'1` must outlive `'static`
   |                              `next` is only valid in the closure body
   |                              has type `&'1 mut (dyn FnMut() -> Option<String> + '1)`
   |
note: `'static` lifetime requirement from `LocalKey::<T>::with` introduced here
  --> /rustc/20ddd01716a87c0fcf06ae4752d85a4abc15bcdf/library/std/src/thread/local.rs:388:8
   |
   = note: lifetime requirement introduced here
  ::: /rustc/20ddd01716a87c0fcf06ae4752d85a4abc15bcdf/library/std/src/thread/local.rs:425:27
   |
   = note: lifetime requirement introduced here

error: aborting due to 1 previous error

For more information about this error, try `rustc --explain E0521`.
[exit 1]
```

`rust_a_escape4a_static_mutex.rs`, my first try at a real global, a `static Mutex`. It fails on `Send` before lifetimes come into it, so it does not test the escape:

```
$ ~/.cargo/bin/rustc --edition 2024 rust_a_escape4a_static_mutex.rs -o rust_a_escape4a_static_mutex
error[E0308]: mismatched types
  --> rust_a_escape4a_static_mutex.rs:13:68
   |
13 |     with_lines("three.txt", |next| { *STASH.lock().unwrap() = Some(next); });
   |                                                               ---- ^^^^ expected trait `FnMut() -> Option<String> + Send`, found trait `FnMut() -> Option<String>`
   |                                                               |
   |                                                               arguments to this enum variant are incorrect
   |
   = note: expected mutable reference `&mut (dyn FnMut() -> Option<String> + Send + 'static)`
              found mutable reference `&mut dyn FnMut() -> Option<String>`
help: the type constructed contains `&mut dyn FnMut() -> Option<String>` due to the type of the argument passed
  --> rust_a_escape4a_static_mutex.rs:13:63
   |
13 |     with_lines("three.txt", |next| { *STASH.lock().unwrap() = Some(next); });
   |                                                               ^^^^^----^
   |                                                                    |
   |                                                                    this argument influences the type of `Some`
note: tuple variant defined here
  --> /rustc/20ddd01716a87c0fcf06ae4752d85a4abc15bcdf/library/core/src/option.rs:606:4

error: aborting due to 1 previous error

For more information about this error, try `rustc --explain E0308`.
[exit 1]
```

Escapes 1 and 3 give "lifetime may not live long enough", which has no error code; escapes 2 and 4 give E0521.

### (b) Idiomatic Rust: no `with_lines`

`rust_b_noisy.rs` holds the shared `Noisy` file wrapper (included by the others with `include!`). In `rust_b_scope.rs`, `first_lines` is `open(..).lines().take(n).map(..).collect()`. Case (c) moves the reader out of the function that opened it.

```
$ ~/.cargo/bin/rustc --edition 2024 rust_b_scope.rs -o rust_b_scope
[exit 0]
$ ./rust_b_scope
(a) early termination
  [first_lines: file closed]
  read: ["first", "second"]
(b) consumer panics

thread 'main' (137389292) panicked at rust_b_scope.rs:21:9:
consumer gave up
note: run with `RUST_BACKTRACE=1` environment variable to display a backtrace
  [panic: file closed]
  catch_unwind is_err = true
(c) reader moved out of the function that opened it
  later read: Some("second")
  [moved: file closed]
  after drop(rest)
[exit 0]
```

`rust_b_borrow.rs`, a borrow of the reader that outlives it:

```
$ ~/.cargo/bin/rustc --edition 2024 rust_b_borrow.rs -o rust_b_borrow
error[E0597]: `reader` does not live long enough
  --> rust_b_borrow.rs:8:20
   |
 7 |         let mut reader = open("borrow");
   |             ---------- binding `reader` declared here
 8 |         borrowed = &mut reader;
   |                    ^^^^^^^^^^^ borrowed value does not live long enough
 9 |     }
   |     - `reader` dropped here while still borrowed
10 |     let mut s = String::new();
11 |     borrowed.read_line(&mut s).unwrap();
   |     -------- borrow later used here

error: aborting due to 1 previous error

For more information about this error, try `rustc --explain E0597`.
[exit 1]
```

`rust_b_forget.rs`, `std::mem::forget` on the reader:

```
$ ~/.cargo/bin/rustc --edition 2024 rust_b_forget.rs -o rust_b_forget
[exit 0]
$ ./rust_b_forget
  read: Some("first")
  scope left after mem::forget
[exit 0]
```

`mem::forget` is safe Rust, it compiles without a warning, and no "file closed" line is printed: the destructor is skipped and the file descriptor leaks.

What of Chapter 8's construction is unnecessary in (b): all of `with_source`. The callback that owns the scope is unnecessary because a block is already a scope and the reader is a value that the block owns; `Drop` runs at the block's end on normal exit, early exit and unwinding (a, b). `Fun.protect` is unnecessary for the same reason. The `active` flag and the `invalid_arg` branch are unnecessary in both directions. A reader that leaves the scope by move takes the file with it, and the file closes when the new owner drops it, so escaping is safe and allowed (c). A reference that would outlive the reader is a compile error (E0597). The choice of `close_in_noerr` disappears too: the destructor has no exception to replace. What is not removed: the reader is still ephemeral (an `Iterator` advanced twice gives different items), and closing can be skipped with `mem::forget`.

## 4. Lean 4.36.0

### Signatures (read from `~/.elan/toolchains/leanprover--lean4---v4.36.0/src/lean/Init/System/IO.lean`)

```lean
-- line 692, with the end of its docstring (lines 685-687):
-- "There is no explicit operation to close a file: when the last reference to a
--  file handle is dropped, the file is closed automatically."
opaque FS.Handle : Type := Unit

-- line 795
@[extern "lean_io_prim_handle_mk"] opaque mk (fn : @& FilePath) (mode : FS.Mode) : IO Handle

-- line 862
@[extern "lean_io_prim_handle_get_line"] opaque getLine (h : @& Handle) : IO String

-- lines 963-971
/--
Opens the file `fn` with the specified `mode` and passes the resulting file handle to `f`.

The file handle is closed when the last reference to it is dropped. If references escape `f`, then
the file remains open even after `IO.FS.withFile` has finished.
-/
@[inline]
def withFile (fn : FilePath) (mode : Mode) (f : Handle → IO α) : IO α :=
  Handle.mk fn mode >>= f
```

(`Handle.mk` is in `namespace FS`, `namespace Handle`, so its full name is `IO.FS.Handle.mk`.) There is no `Handle.close` in the file.

### `lean_escape.lean`

`openFds` runs `lsof -p <own pid>` and counts lines that mention `three.txt`. Case (2) returns the handle from `withFile` and reads from it afterwards. `readOne` is `@[noinline]`, so that the last use of the handle is a separate call.

Interpreted:

```
$ ~/.elan/bin/lean --run lean_escape.lean
(1) read first; after withFile: 0 open descriptor(s) on three.txt
(2) inside withFile read first
    after withFile returned the handle: 1 open descriptor(s) on three.txt
    read through the escaped handle: second
    after the last use of h: 0 open descriptor(s) on three.txt
(3) caught: consumer gave up; after withFile: 0 open descriptor(s) on three.txt
[exit 0]
```

Compiled to C and native code:

```
$ ~/.elan/bin/lean -c lean_escape.c lean_escape.lean && ~/.elan/toolchains/leanprover--lean4---v4.36.0/bin/leanc lean_escape.c -o lean_escape
[exit 0]
$ ./lean_escape
(1) read first; after withFile: 0 open descriptor(s) on three.txt
(2) inside withFile read first
    after withFile returned the handle: 1 open descriptor(s) on three.txt
    read through the escaped handle: second
    after the last use of h: 0 open descriptor(s) on three.txt
(3) caught: consumer gave up; after withFile: 0 open descriptor(s) on three.txt
[exit 0]
```

Where the generated C drops the handle (`lean_escape.c`, from the native build):

```
$ grep -n -A1 -E '= (lean_io_prim_handle_get_line|l_readOne)\(v_a_' lean_escape.c
377:v___x_117_ = lean_io_prim_handle_get_line(v_a_116_);
378-lean_dec(v_a_116_);
--
426:v___x_153_ = lean_io_prim_handle_get_line(v_a_152_);
427-if (lean_obj_tag(v___x_153_) == 0)
--
469:v___x_168_ = l_readOne(v_a_152_);
470-lean_dec(v_a_152_);
--
520:v___x_185_ = lean_io_prim_handle_get_line(v_a_184_);
521-lean_dec(v_a_184_);
[exit 0]
```

The escape compiles without complaint: `withFile`'s type `(f : Handle → IO α) : IO α` accepts `α := Handle`, and there is no static check of any kind. At run time nothing fails. The escaped handle stays open, and a read through it after `withFile` has returned gives the next line, `second`. The descriptor disappears after the last use of `h`. In the C code, each `getLine`/`readOne` call on the handle is followed by `lean_dec` of the handle (lines 378, 470, 521), except the one at line 426, where the handle is still needed for `pure h`.

What I verified by running: the handle stays open after `withFile` returns it; reading through it works; the descriptor is gone after the last use (both interpreted and compiled); the descriptor is gone after `withFile` in normal use (1) and when the consumer throws (3). What I verified by reading: `withFile` is `Handle.mk fn mode >>= f` and closes nothing itself; the docstrings say a handle is closed when its last reference is dropped; the generated C decrements the handle's reference count right after its last use. What I could not verify: the finalizer itself (the C++ runtime source, `io.cpp` or similar, is not in the toolchain; only `include/lean/lean.h` with the generic `lean_external_class`/`m_finalize` machinery is). So "closed by the finalizer when the reference count reaches zero" rests on the docstring plus the observed timing, not on reading the finalizer.

## 5. The one-shot continuation

### OxCaml: the book's double resumption (section 10.5)

`ox_double_resume.ml`, the book's program verbatim plus a print:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt ox_double_resume.ml -o ox_double_resume
File "ox_double_resume.ml", line 5, characters 8-22:
5 |   match Effect.perform Pause with
            ^^^^^^^^^^^^^^
Alert unsafe_effects: Stdlib.Effect.perform
Use [Effect.Safe.perform]. [Effect.perform] may not function correctly on Js_of_ocaml
[exit 0]
$ ./ox_double_resume
second resumption raised Continuation_already_resumed
[exit 0]
```

`ox_double_resume_uncaught.ml`, the same without the `exception` case, compiled with OxCaml and then with OCaml 5.5.1:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt ox_double_resume_uncaught.ml -o ox_double_resume_uncaught
File "ox_double_resume_uncaught.ml", line 5, characters 8-22:
5 |   match Effect.perform Pause with
            ^^^^^^^^^^^^^^
Alert unsafe_effects: Stdlib.Effect.perform
Use [Effect.Safe.perform]. [Effect.perform] may not function correctly on Js_of_ocaml
[exit 0]
$ ./ox_double_resume_uncaught
Fatal error: exception Stdlib__Effect.Continuation_already_resumed
[exit 2]
```
```
$ opam exec --switch=5.5.1 -- ocamlopt ox_double_resume_uncaught.ml -o ocaml_double_resume_uncaught
[exit 0]
$ ./ocaml_double_resume_uncaught
Fatal error: exception Stdlib.Effect.Continuation_already_resumed
[exit 2]
```

OxCaml's only diagnostic is the `unsafe_effects` alert on `Effect.perform`, which is about the interface, not about resuming twice. The double resumption is detected at run time, as in OCaml.

### OCaml 5.5.1: `Ask` with no handler

`ocaml_ask_unhandled.ml`, Chapter 10's `greeting` performed with no handler installed:

```
$ opam exec --switch=5.5.1 -- ocamlopt ocaml_ask_unhandled.ml -o ocaml_ask_unhandled
[exit 0]
$ ./ocaml_ask_unhandled
Fatal error: exception Effect.Unhandled
[exit 2]
```

It compiles without a warning; the missing handler is found at run time.

### OxCaml: `Ask` against `Effect.Safe`

`ox_safe_ask.ml`: `greeting h () = "Hello, " ^ Effect.Safe.perform h Ask`, an intermediate caller `polite h () = greeting h () ^ "!"`, a handler built with `Effect.Deep.Safe.try_with`, and `mismatch`, which installs a handler for `Ask` only and performs `Other`.

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -i ox_safe_ask.ml
type _ Stdlib.Effect.t += Ask : string Effect.t
type _ Stdlib.Effect.t += Other : int Effect.t
val greeting : Effect.Handler.t @ local -> unit -> string
val polite : Effect.Handler.t @ local -> unit -> string
val answer : unit -> string
val mismatch : unit -> string
[exit 0]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt ox_safe_ask.ml -o ox_safe_ask
[exit 0]
$ ./ox_safe_ask
Hello, reader!
mismatch raised Effect.Unhandled Other
[exit 0]
```

Yes: a function that performs an effect takes `Effect.Handler.t @ local`, and so does every caller between the handler and the `perform` (`polite`). The token is what the type tracks. It says that some handler is installed, not which effects it handles. A performed effect that the installed handler does not handle still raises `Effect.Unhandled` at run time.

`ox_safe_no_token.ml`, performing without a token:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_safe_no_token.ml
File "ox_safe_no_token.ml", line 3, characters 50-53:
3 | let greeting () = "Hello, " ^ Effect.Safe.perform Ask
                                                      ^^^
Error: The constructor Ask has type string Effect.t = string eff
       but an expression was expected of type Effect.Handler.t
[exit 2]
```

`ox_safe_stash_handler.ml` and `ox_safe_stash_handler2.ml`, trying to keep the token beyond its handler (directly, then inside a closure):

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_safe_stash_handler.ml
File "ox_safe_stash_handler.ml", line 5, characters 55-56:
5 |   Effect.Deep.Safe.try_with (fun h () -> stash := Some h) ()
                                                           ^
Error: The value h has type Effect.Handler.t
       but an expression was expected of type ('a : value_or_null)
       The layout of Effect.Handler.t is void.
       But the layout of Effect.Handler.t must be a value layout
         because the type argument of option has layout value_or_null.
[exit 2]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c ox_safe_stash_handler2.ml
File "ox_safe_stash_handler2.ml", line 7, characters 62-63:
7 |     (fun h () -> stash := Some (fun () -> Effect.Safe.perform h Ask)) ()
                                                                  ^
Error: The value h is local to the parent region
       but is expected to be global
         because it is used inside the function at file "ox_safe_stash_handler2.ml", line 7, characters 31-68
         which is expected to be global
         because it is contained (via constructor Some) in the value at file "ox_safe_stash_handler2.ml", line 7, characters 26-68
         which is expected to be global.
[exit 2]
```

The token has layout `void`, so it cannot even be put into an `option`. A closure that captures it is local.

### OxCaml: a one-shot wrapper at mode `once`, without `Obj.magic`

`oneshot.mli` / `oneshot.ml`. The handler receives the continuation as an abstract `('a, 'b) Oneshot.k` at mode `once`. The implementation represents `k` as a closure `('a, exn) result -> 'b` that calls `Effect.Deep.continue` or `discontinue` on the real continuation. Calling a `once` value consumes it, so the wrapper needs no cast: `Oneshot.continue k x = k (Ok x)`.

```ocaml
type ('a, 'b) k
val continue : ('a, 'b) k @ once -> 'a -> 'b
val discontinue : ('a, 'b) k @ once -> exn -> 'b
type 'r handler =
  { effc : 'e. 'e Effect.t -> (('e, 'r) k @ once -> 'r) option }
val run : (Effect.Handler.t @ local -> unit -> 'r) @ unyielding -> 'r handler -> 'r
```

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c oneshot.mli oneshot.ml
[exit 0]
```

`oneshot_use.ml`, `Ask` resumed once:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt oneshot.cmx oneshot_use.ml -o oneshot_use
[exit 0]
$ ./oneshot_use
Hello, reader
[exit 0]
```

`oneshot_double.ml`, resumed twice:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c oneshot_double.ml
File "oneshot_double.ml", line 9, characters 29-30:
9 |             Oneshot.continue k ())
                                 ^
Error: This value is used here,
       but it is defined as once and has already been used at:
File "oneshot_double.ml", line 8, characters 29-30:
8 |             Oneshot.continue k ();
                                 ^
  
[exit 2]
```

`oneshot_closure_twice.ml`, wrap the resumption in a closure and call the closure twice:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c oneshot_closure_twice.ml
File "oneshot_closure_twice.ml", line 9, characters 23-29:
9 |             resume (); resume ())
                           ^^^^^^
Error: This value is used here,
       but it is defined as once and has already been used at:
File "oneshot_closure_twice.ml", line 9, characters 12-18:
9 |             resume (); resume ())
                ^^^^^^
  
[exit 2]
```

`oneshot_stash_nomagic.ml` and `oneshot_stash_annotated.ml`, store `k` in a global `ref` to resume it later (the first without, the second with an explicit `@ once` on the handler's parameter):

```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c oneshot_stash_nomagic.ml
File "oneshot_stash_nomagic.ml", lines 7-10, characters 13-19:
 7 | .............fun (type e) (e : e Effect.t) ->
 8 |         match e with
 9 |         | Pause -> Some (fun (k : (e, unit) Oneshot.k) -> stash := Some k)
10 |         | _ -> None..
Error: This expression has type
         'e Effect.t -> (('e, unit) Oneshot.k -> unit) option
       but an expression was expected of type
         'e Effect.t -> (('e, unit) Oneshot.k @ once -> unit) option
       Type ('e, unit) Oneshot.k -> unit is not compatible with type
         ('e, unit) Oneshot.k @ once -> unit
[exit 2]
```
```
$ opam exec --switch=5.4.0+ox -- ocamlopt -c oneshot_stash_annotated.ml
File "oneshot_stash_annotated.ml", line 9, characters 79-80:
9 |         | Pause -> Some (fun (k : (e, unit) Oneshot.k @ once) -> stash := Some k)
                                                                                   ^
Error: This value is once
       but is expected to be many
         because it is contained (via constructor Some) in the value at file "oneshot_stash_annotated.ml", line 9, characters 74-80
         which is expected to be many.
[exit 2]
```

`oneshot_forget.ml`, the handler forgets `k` while the computation is suspended inside `Fun.protect`:

```
$ opam exec --switch=5.4.0+ox -- ocamlopt oneshot.cmx oneshot_forget.ml -o oneshot_forget
[exit 0]
$ ./oneshot_forget
handler forgot k; released = 0
[exit 0]
```

Resuming twice is now a compile error, with no unsafe cast. A handler that never resumes is accepted, and the `finally` of the suspended `Fun.protect` never runs (`released = 0`): `once` means "at most once". I did not attempt a `unique` variant. The wrapper covers only deep handlers and only the `effc` case. I did not look for other ways to duplicate a `once` value (exceptions, effects inside the handler).

### Rust: `FnOnce`

`rust_fnonce_twice.rs`:

```
$ ~/.cargo/bin/rustc --edition 2024 rust_fnonce_twice.rs -o rust_fnonce_twice
error[E0382]: use of moved value: `k`
 --> rust_fnonce_twice.rs:3:12
  |
2 | fn handler(k: impl FnOnce(i32) -> i32) -> i32 {
  |            - move occurs because `k` has type `impl FnOnce(i32) -> i32`, which does not implement the `Copy` trait
3 |     k(1) + k(2)
  |     ----   ^ value used here after move
  |     |
  |     `k` moved due to this call
  |
note: `FnOnce` closures can only be called once
 --> rust_fnonce_twice.rs:2:20
  |
2 | fn handler(k: impl FnOnce(i32) -> i32) -> i32 {
  |                    ^^^^^^^^^^^^^^^^^^ `impl FnOnce(i32) -> i32` is made to be an `FnOnce` closure here
3 |     k(1) + k(2)
  |     ---- this value implements `FnOnce`, which causes it to be moved when called

error: aborting due to 1 previous error

For more information about this error, try `rustc --explain E0382`.
[exit 1]
```

`rust_fnonce_dropped.rs`: (1) an `FnOnce` closure dropped without being called, capturing a value whose `Drop` prints; (2) the same closure passed to `std::mem::forget`.

```
$ ~/.cargo/bin/rustc --edition 2024 rust_fnonce_dropped.rs -o rust_fnonce_dropped
[exit 0]
$ ./rust_fnonce_dropped
(1) dropped without being called
  [dropped: cleanup ran]
(2) forgotten with mem::forget
end of main
[exit 0]
```

Calling twice is E0382 at compile time. A closure that is dropped uncalled runs the destructors of what it captured, so cleanup happens. A closure that is forgotten does not, and the compiler accepts `mem::forget` without comment.

### Lean: a forgotten handler (side check)

`lean_reader_effect.lean`: Lean has no effect handlers or first-class continuations. The closest analogue of `Ask` is a reader monad, whose "handler" is `.run`. Using `greeting` in `IO` without running it:

```
$ ~/.elan/bin/lean lean_reader_effect.lean
lean_reader_effect.lean:7:16: error: Type mismatch
  greeting
has type
  ReaderT String IO String
but is expected to have type
  IO ?m.9
[exit 1]
```

This is a different mechanism (a monad transformer, not an effect), and I include it only to fill the table's last row.

## Summary table

"run time" = detected when it happens; "compile time" = rejected by the compiler; "never" = not detected; "made unnecessary" = the situation that the promise guards against cannot cause harm.

| Promise | OCaml 5.5.1 | OxCaml 5.4.0+ox | Rust 1.100.1 | Lean 4.36.0 |
|---|---|---|---|---|
| Reader does not escape its scope | run time: `Invalid_argument` on use (`ocaml_scoped.ml` c1–c3) | compile time (`ox_escape1`–`ox_escape12`); defeated by an unsafe `%identity` external (`ox_escape10_external.ml`) | (a) compile time (`rust_a_escape1`–`4`); (b) made unnecessary: moving out is safe, borrows that outlive are compile errors (`rust_b_scope.rs` c, `rust_b_borrow.rs`) | never checked; made harmless: escaped handle stays open and works until its last reference goes (`lean_escape.lean` 2) |
| Resource released on early exit and on exception | run time, by `Fun.protect` (`ocaml_scoped.ml` a, b); never if the consumer suspends and is abandoned (`suspend_leak_ocaml.ml`) | run time, by `Fun.protect` (`oxcaml_use.ml` a, b); never if suspended and abandoned (`suspend_leak_oxcaml*.ml`) | run time, by `Drop` at scope end (`rust_a_with_lines.rs`, `rust_b_scope.rs` a, b); skipped by safe `mem::forget` (`rust_b_forget.rs`) | run time, by reference counting (`lean_escape.lean` 1, 3) |
| Continuation not resumed twice | run time: `Continuation_already_resumed` (`ox_double_resume_uncaught.ml` built with 5.5.1) | run time with the stdlib (`ox_double_resume.ml`); compile time through the `once` wrapper (`oneshot_double.ml`) | compile time, E0382 for `FnOnce` (`rust_fnonce_twice.rs`); no continuations as such | not applicable: no first-class continuations |
| Continuation not forgotten | never (`suspend_leak_ocaml.ml`) | never, also through the `once` wrapper (`oneshot_forget.ml`, `suspend_leak_oxcaml_safe_localconsumer.ml`) | never: a dropped `FnOnce` runs its captures' destructors, a forgotten one does not (`rust_fnonce_dropped.rs`) | not applicable |
| Effect has a handler | run time: `Effect.Unhandled` (`ocaml_ask_unhandled.ml`) | compile time that some handler is installed (`ox_safe_no_token.ml`); run time that it handles this effect (`ox_safe_ask.ml`, `mismatch`) | not applicable (no effects) | compile time for the monadic analogue (`lean_reader_effect.lean`) |

## Size of each version of the reader

| Version | Lines | Annotations |
|---|---|---|
| Book, `projects/streams/scoped.ml` | 19 (2 comment, 1 blank, 16 code) | 0 |
| OxCaml, `oxcaml_scoped.ml` | 19 (1 comment, 1 blank, 17 code: one code line more than the book, for the annotation) | 1 (`(consume : (unit -> 'b option) @ local -> 'a)`, 1 mode) |
| OxCaml, `oxcaml_scoped_min.ml` | 18 (1 comment, 1 blank, 16 code: the same code lines as the book) | 1: `consume` becomes `(consume : _ @ local -> _)`, +19 characters |
| OxCaml, the book's `first_lines` made to compile (`ox_fix8_local_stream.ml`) | a new 1-line stream type, `lstake` and `lstream_of_reader` rewritten | 7: `@ local` in the type, `@@ global`, `(s @ local)`, `(next @ local)`, 2 × `exclave_`, 1 × `[@nontail]` |
| Rust (a), `with_lines` in `rust_a_with_lines.rs` | 5 | 0 lifetimes written (elided); the signature names the reader type `&mut dyn FnMut() -> Option<String>` |
| Rust (b) | 0: no reader module; `BufReader::new(File::open(..)?).lines()` | 0 |
| Lean | 0 written: the library's `withFile` is 2 lines and closes nothing | 0 |

## Surprises, failures, things not established

- OCaml: `pos_in` on a closed `in_channel` returns 0 instead of raising, so my first closure probe reported a closed channel as open (`ocaml_pos_in_closed.ml`).
- OCaml 5.5.1 prints an unhandled `Ask` as `Fatal error: exception Effect.Unhandled`, without naming the effect.
- OxCaml: `Fun.protect` takes `@ local once` closures, but using it with the local reader in tail position fails with an error that says the closure is "expected to be global". The fix is `[@nontail]`, and I needed it in four of the friction fixes (and in `suspend_leak_oxcaml_safe_localconsumer.ml`). The message does not suggest it. (The stream fix's message does suggest `exclave_`.)
- OxCaml: mode inference made an unannotated top-level `take` accept a local reader (`ox_fr4a_take_unannotated.ml`). The same function behind an ordinary OCaml signature, as a legacy `.mli` would give it, does not (`ox_fr4d_take_legacy_sig.ml`). So whether library code works depends on its interface files, not on its implementation.
- OxCaml: the book's own Chapter 8 use (`first_lines` via `stream_of_reader`) does not compile against the local module; making it compile took a second stream type and seven annotations.
- OxCaml: a mutable field with `@@ local` is accepted in a type declaration, but every assignment of a local value to it was still rejected as "expected to be global" (`ox_escape5c`, `ox_escape5d`). I do not know what that modality does on a mutable field.
- OxCaml: suspending inside the scope with an effect and never resuming leaves the file open, with the legacy and with the safe effect interface. Local mode does not cover this.
- OxCaml: with `Effect.Safe` and the book's module shape, a consumer cannot perform effects at all, since it would have to capture the local token. The module must take a local consumer for that to work.
- OxCaml: in `oneshot_stash_nomagic.ml` the mode violation is reported as a type mismatch (`Type ... -> unit is not compatible with type ... @ once -> unit`); only with an explicit `@ once` on the parameter does the message speak of modes.
- OxCaml: `Effect.Handler.t` has layout `void`, so the first attempt to stash it failed on layout, not mode.
- OxCaml: the `do_not_spawn_domains` and `unsafe_multidomain` alerts appeared alongside the mode error in `ox_escape12_domain.ml`.
- Rust: my first "global" escape (a `static Mutex`) failed on `Send` (E0308) before reaching the lifetime check; I replaced it with `thread_local!`.
- Rust: two of the four escape errors have no error code ("lifetime may not live long enough").
- Lean: my own first drafts failed to compile (`String.trimRight` does not exist in 4.36; a type ascription on a `fun` body was misparsed). These are my errors, not findings; the final file compiles.
- Lean: I could not read the handle finalizer; the runtime C++ source is not in the toolchain. The claim that the handle is closed when its count reaches zero rests on the docstrings, the `lsof` timing and the `lean_dec` calls in the generated C.
- Not attempted: a `unique`-mode continuation wrapper; a wrapper for shallow handlers; a systematic search for ways to duplicate a `once` value.
- Not proved: that no safe route reaches the OxCaml `invalid_arg` branch; I only report twelve attempts.

## Time

By the system clock: started 20:51:48, RESULTS.md written at 21:05:32 (CET), including all false starts. A full `run_all.sh` takes about 11 seconds.

## Addendum, 29 November 2026: two snippets compiled for the essay

Added by the drafting session, after the experiment, for the two Rust excerpts the essay shows. Compiled with `~/.cargo/bin/rustc --edition 2024`.

`rust_c_idiom_first_lines.rs`, the idiomatic client with the standard library only:

```
$ rustc --edition 2024 rust_c_idiom_first_lines.rs -o idiom && ./idiom
Ok(["first", "second"])
```

`rust_c_return_borrow.rs`, a reader that borrows the file and is returned from the function that opened it:

```
error[E0515]: cannot return value referencing local variable `file`
 --> leak.rs:6:5
  |
6 |     BufReader::new(&file).lines()
  |     ^^^^^^^^^^^^^^^-----^^^^^^^^^
  |     |              |
  |     |              `file` is borrowed here
  |     returns a value referencing data owned by the current function
```

## Addendum, 29 November 2026: lexical weight of the sources

Added during the reading pass, for the essay's paragraph on why Rust felt bloated. `lexical_weight.py` reads the sources in this directory, removes comments and empties string literals, and reports what share of the non-blank characters is punctuation (not a letter, digit or underscore) and what share needs the shift key on a US keyboard.

```
$ python3 lexical_weight.py
```

| Sources | Files | Code lines | Characters | Punctuation | Shifted |
|---|---|---|---|---|---|
| Rust (`rust_*.rs`) | 15 | 193 | 4830 | 30% | 29% |
|   per file, punctuation | | | | 26% to 37% | |
| OCaml (`ocaml_*.ml`) | 3 | 70 | 1818 | 18% | 18% |
|   per file, punctuation | | | | 18% to 19% | |
| OxCaml (`ox*.ml`) | 46 | 327 | 9552 | 20% | 19% |
|   per file, punctuation | | | | 15% to 27% | |

The snippets the essay prints:

| Snippet | Characters | Punctuation | Shifted | Shifted keys |
|---|---|---|---|---|
| OCaml `first_lines` (book) | 88 | 9% | 11% | 10 |
| OxCaml local stream and `first_lines` | 339 | 18% | 19% | 64 |
| Rust `first_lines` | 123 | 29% | 31% | 38 |
| `std::io::Result<Vec<String>>` | 28 | 29% | 39% | 11 |
| `string vec Std.Io.result` | 22 | 9% | 9% | 2 |

Limits. The files are few, short and written to probe one module, and the Rust ones lean on closures and references. Parentheses count as shifted, which weighs on OCaml. The count measures spelling only: it does not separate punctuation that carries ownership (`&`) from punctuation that carries structure (`::`, `<>`, braces). No Rust file scores below the highest-scoring OCaml file, and one of the 46 OxCaml files scores above the lowest Rust file.

## Addendum, 29 November 2026: two more snippets compiled for the essay

Added during the reading pass, when the essay took on more code in each language. The count above includes `rust_d_alias.rs` and the three OxCaml files of the next addendum.

`rust_d_alias.rs`, Chapter 3's aliasing example (two names for one cell, an assignment through one, a read through the other) on a single thread:

```
$ ~/.cargo/bin/rustc --edition 2024 rust_d_alias.rs -o alias
error[E0502]: cannot borrow `cell` as mutable because it is also borrowed as immutable
 --> rust_d_alias.rs:6:13
  |
5 |     let a = &cell;
  |             ----- immutable borrow occurs here
6 |     let b = &mut cell;
  |             ^^^^^^^^^ mutable borrow occurs here
7 |     *b = 2;
8 |     assert!(*a == 2);
  |             -- immutable borrow later used here

error: aborting due to 1 previous error
[exit 1]
```

`lean_escape_short.lean`, the escape of `lean_escape.lean` in three lines, with `three.txt` as written by the other programs:

```
$ ~/.elan/bin/lean --run lean_escape_short.lean
first

[exit 0]
```

The essay also prints `with_lines` from `rust_a_with_lines.rs` with its signature broken over four lines. That layout was compiled separately and runs as the original does.

## Addendum, 29 November 2026: what OxCaml infers

Added during the reading pass, to test how much of the annotation burden is a matter of defaults. Compiler: `opam exec --switch=5.4.0+ox -- ocamlopt`.

**Which of the seven marks in `ox_fix8_local_stream.ml` can be dropped.** Each was removed alone and the file recompiled against `oxcaml_scoped.ml`.

| Mark removed | Result |
|---|---|
| `(s @ local)` on `lstake` | compiles, runs |
| `(next @ local)` on `lstream_of_reader` | compiles, runs |
| both of the above (`ox_fix8b_local_stream_inferred.ml`) | compiles, runs, prints `first, second` |
| `exclave_` on the body of `lstream_of_reader` | error: "The value next is local to the parent region but is expected to be global" |
| `exclave_` in the tail closure | error: "This value is local but is expected to be local to the parent region or global" |
| `[@nontail]` | error: the same message |
| `@@ global` on the element field | error (this is `ox_fix8a_local_stream_no_global.ml`) |
| `@ local` on the tail's result, in the type | error: "This expression is local because it is an exclave, but was expected otherwise" |

So the count of seven annotations in the size table above overstates what the compiler needs. Five are needed: two in the type declaration and three about regions. The two parameter modes are inferred. `ocamlopt -i` on the reduced file prints `val lstake : int -> 'a lstream @ local -> 'a list` and `val lstream_of_reader : (unit -> 'a option) @ local -> 'a lstream @ local`.

**Inference across a compilation unit.** `ox_infer_lib_take.ml` is the unannotated `take` of `ox_fr4a_take_unannotated.ml` in a file of its own, with no interface file. `ox_infer_lib_client.ml` hands it a local reader.

```
$ ocamlopt -i ox_infer_lib_take.ml
val take : int -> (unit -> 'a option) -> 'a list
$ ocamlopt -c ox_infer_lib_take.ml
$ ocamlopt oxcaml_scoped.cmx ox_infer_lib_take.cmx ox_infer_lib_client.ml -o client
Error: This value is local to the parent region but is expected to be global.
```

In `ox_fr4a_take_unannotated.ml` the same function was inferred to take its reader locally, because a call in the same file passed a local one. Alone in its unit it is exported with a global parameter, with no interface file as well as with a plain one. This refines the earlier finding: what decides is what the unit exports, and an unannotated unit exports the legacy mode.

**With `-extension mode_polymorphism_alpha`.** The installed compiler lists this extension. With it, and `-extension mode_polymorphism_printing`:

```
$ ocamlopt -extension mode_polymorphism_alpha -extension mode_polymorphism_printing -i ox_infer_lib_take.ml
val take :
  int @ [< many read_write > dynamic] ->
  (unit @ 'n -> 'a option @ [< 'm & global]) @ [< many] ->
  'a list @ [< global > 'm | dynamic]
$ ocamlopt -extension mode_polymorphism_alpha -c ox_infer_lib_take.ml
$ ocamlopt -extension mode_polymorphism_alpha oxcaml_scoped.cmx ox_infer_lib_take.cmx ox_infer_lib_client.ml -o client
$ ./client
first, second
```

The reader's locality is left open in the exported type, and the client in another unit is accepted. Compiling the client without the extension against the library compiled with it stopped the compiler: `Fatal error: exception File "typing/typedtree.ml", line 164, characters 2-8: Assertion failed`. The five remaining marks of the local stream are still required under the extension.

Not established: why the unit boundary defaults to the legacy mode. I found no statement of the reason and did not look for one in this pass.
