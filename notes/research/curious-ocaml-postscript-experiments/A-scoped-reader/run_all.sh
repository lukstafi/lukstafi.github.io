#!/bin/bash
# Rebuild and run every program of experiment A. Sources stay here; builds
# go to the directory given as $1. One log per step in $1/logs/<name>.txt.
set -u
SRC="$(cd "$(dirname "$0")" && pwd)"
OUT="${1:?usage: run_all.sh BUILD_DIR}"
rm -rf "$OUT/run"; mkdir -p "$OUT/run" "$OUT/logs"
cp "$SRC"/*.ml "$SRC"/*.mli "$SRC"/*.rs "$SRC"/*.lean "$OUT/run/"
cd "$OUT/run"
printf 'first\nsecond\nthird\n' > three.txt
OC="opam exec --switch=5.5.1 --"
OX="opam exec --switch=5.4.0+ox --"
RUSTC="$HOME/.cargo/bin/rustc --edition 2024"
LEAN="$HOME/.elan/bin/lean"
# step NAME COMMAND [RUN]: log "$ COMMAND", its output and exit code; if it
# succeeded and RUN is given, log "$ RUN" and its output too.
step() {
  local name="$1" cmd="$2" run="${3:-}"
  {
    echo "\$ $cmd"; eval "$cmd" 2>&1; local e=$?; echo "[exit $e]"
    if [ $e = 0 ] && [ -n "$run" ]; then
      echo "\$ $run"; eval "$run" 2>&1; echo "[exit $?]"
    fi
  } > "$OUT/logs/$name.txt"
}
# 1. OCaml
step ocaml_scoped "$OC ocamlfind ocamlopt -package unix ocaml_scoped.ml -o ocaml_scoped" ./ocaml_scoped
step ocaml_pos_in_closed "$OC ocamlopt ocaml_pos_in_closed.ml -o ocaml_pos_in_closed" ./ocaml_pos_in_closed
step ocaml_ask_unhandled "$OC ocamlopt ocaml_ask_unhandled.ml -o ocaml_ask_unhandled" ./ocaml_ask_unhandled
step suspend_leak_ocaml "$OC ocamlopt suspend_leak_ocaml.ml -o suspend_leak_ocaml" ./suspend_leak_ocaml
# 2. OxCaml
rm -f *.cm* *.o
step oxcaml_scoped_i "$OX ocamlopt -i oxcaml_scoped.ml"
step oxcaml_scoped_min_i "$OX ocamlopt -i oxcaml_scoped_min.ml"
step oxcaml_use "$OX ocamlopt oxcaml_scoped.ml oxcaml_use.ml -o oxcaml_use" ./oxcaml_use
for f in ox_escape1_return ox_escape2_ref ox_escape3_closure ox_escape4_exn \
         ox_escape5_mutable ox_escape5b_mutable_global ox_escape5c_mutable_local_field \
         ox_escape5d_local_cell_local_consumer ox_escape6_magic ox_escape7_effect \
         ox_escape8_exclave ox_escape9_lazy ox_escape11_curried ox_escape12_domain \
         ox_fr1_list_init ox_fr2_seq_unfold ox_fr3a_option_map ox_fr3b_option_map_capture \
         ox_fr4a_take_unannotated ox_fr4d_take_legacy_sig ox_fr5_fun_protect \
         ox_fr7_list_iter ox_fr8_book_first_lines ox_fix1b_list_init_nonontail \
         ox_fix8a_local_stream_no_global ox_fix3b_option_match; do
  step $f "$OX ocamlopt -c $f.ml"
done
step ox_fr4a_take_unannotated_i "$OX ocamlopt -i ox_fr4a_take_unannotated.ml"
for f in ox_escape10_external ox_fr4b_take_annotated ox_fr4c_take_inner ox_fr6_loops \
         ox_fix1_list_init ox_fix4c_take_inner_nontail ox_fix5_fun_protect_nontail \
         ox_fix8_local_stream; do
  step $f "$OX ocamlopt oxcaml_scoped.ml $f.ml -o $f" ./$f
done
step suspend_leak_oxcaml "$OX ocamlopt suspend_leak_oxcaml.ml -o suspend_leak_oxcaml" ./suspend_leak_oxcaml
step suspend_leak_oxcaml_safe "$OX ocamlopt suspend_leak_oxcaml_safe.ml -o suspend_leak_oxcaml_safe" ./suspend_leak_oxcaml_safe
step suspend_leak_oxcaml_safe_localconsumer "$OX ocamlopt suspend_leak_oxcaml_safe_localconsumer.ml -o suspend_leak_oxcaml_safe_localconsumer" ./suspend_leak_oxcaml_safe_localconsumer
# 5. Continuations (OxCaml)
step ox_double_resume "$OX ocamlopt ox_double_resume.ml -o ox_double_resume" ./ox_double_resume
step ox_double_resume_uncaught "$OX ocamlopt ox_double_resume_uncaught.ml -o ox_double_resume_uncaught" ./ox_double_resume_uncaught
step ocaml_double_resume_uncaught "$OC ocamlopt ox_double_resume_uncaught.ml -o ocaml_double_resume_uncaught" ./ocaml_double_resume_uncaught
step ox_safe_ask_i "$OX ocamlopt -i ox_safe_ask.ml"
step ox_safe_ask "$OX ocamlopt ox_safe_ask.ml -o ox_safe_ask" ./ox_safe_ask
step ox_safe_no_token "$OX ocamlopt -c ox_safe_no_token.ml"
step ox_safe_stash_handler "$OX ocamlopt -c ox_safe_stash_handler.ml"
step ox_safe_stash_handler2 "$OX ocamlopt -c ox_safe_stash_handler2.ml"
step oneshot "$OX ocamlopt -c oneshot.mli oneshot.ml"
for f in oneshot_use oneshot_forget; do
  step $f "$OX ocamlopt oneshot.cmx $f.ml -o $f" ./$f
done
for f in oneshot_double oneshot_closure_twice oneshot_stash_nomagic oneshot_stash_annotated; do
  step $f "$OX ocamlopt -c $f.ml"
done
# 3, 5. Rust
for f in rust_a_with_lines rust_a_escape1_return rust_a_escape2_store rust_a_escape3_closure \
         rust_a_escape4a_static_mutex rust_a_escape4_static rust_b_scope rust_b_borrow \
         rust_b_forget rust_fnonce_twice rust_fnonce_dropped; do
  step $f "$RUSTC $f.rs -o $f" ./$f
done
# 4. Lean
step lean_escape_run "$LEAN --run lean_escape.lean"
step lean_escape_native "$LEAN -c lean_escape.c lean_escape.lean && $HOME/.elan/toolchains/leanprover--lean4---v4.36.0/bin/leanc lean_escape.c -o lean_escape" ./lean_escape
step lean_generated_c "grep -n -A1 -E '= (lean_io_prim_handle_get_line|l_readOne)\\(v_a_' lean_escape.c"
step lean_reader_effect "$LEAN lean_reader_effect.lean"
echo done
