#!/usr/bin/env python3
"""Writes the visible tests (kit/tests/) and the hidden tests (private/hidden/)
together with private/hidden/INDEX.md.

Every expected output below was written by hand from SPEC.md before any
implementation was run on the test, except the big-* tests, whose expected
outputs are computed here by problem-specific code (BFS, tree depth, parity),
not by a Datalog evaluator.  verify.py then compares these expectations with
the OCaml reference and with the independent Python evaluator.

Usage: python3 -I make_tests.py
"""
import os
import random

HERE = os.path.dirname(os.path.abspath(__file__))
D = os.path.dirname(os.path.dirname(HERE))  # .../D-types-first
VISIBLE = os.path.join(D, "kit", "tests")
HIDDEN = os.path.join(D, "private", "hidden")

visible = []
hidden = []


def T(dest, name, cat, rules, program, expected, status=0):
    dest.append(dict(name=name, cat=cat, rules=rules, program=program,
                     expected=expected, status=status))


def E(dest, name, cat, rules, program, category):
    T(dest, name, cat, rules, program, "error: %s\n" % category, 1)


def lines(*ls):
    return "".join(l + "\n" for l in ls)


# ---------------------------------------------------------------- visible
T(visible, "01-facts", "basic", "6 header, answers, yes/no",
  "likes(ann, tea). likes(bob, coffee). likes(ann, cake).\n"
  "?- likes(ann, X).\n?- likes(bob, tea).\n?- likes(Who, coffee).\n",
  lines("?- likes(ann, X).", "X = cake", "X = tea", "?- likes(bob, tea).", "no",
        "?- likes(Who, coffee).", "Who = bob"))
T(visible, "02-recursion", "basic", "5 model",
  "parent(tom, bob). parent(bob, liz). parent(liz, ann).\n"
  "ancestor(X, Y) :- parent(X, Y).\n"
  "ancestor(X, Y) :- parent(X, Z), ancestor(Z, Y).\n"
  "?- ancestor(tom, Y).\n?- ancestor(X, ann).\n",
  lines("?- ancestor(tom, Y).", "Y = ann", "Y = bob", "Y = liz",
        "?- ancestor(X, ann).", "X = bob", "X = liz", "X = tom"))
T(visible, "03-negation", "basic", "5 negation",
  "bird(tweety). bird(polly). penguin(polly).\n"
  "flies(X) :- bird(X), not penguin(X).\n?- flies(X).\n?- flies(polly).\n",
  lines("?- flies(X).", "X = tweety", "?- flies(polly).", "no"))
T(visible, "04-comparison", "basic", "5 comparison",
  "color(red). color(green). color(blue).\n"
  "pair(X, Y) :- color(X), color(Y), X != Y.\n?- pair(red, Y).\n",
  lines("?- pair(red, Y).", "Y = blue", "Y = green"))
E(visible, "05-parse-error", "basic", "3 grammar",
  "fact(a).\nrule(X) :- fact(X)\n?- rule(X).\n", "parse")
E(visible, "06-unsafe", "basic", "4 unsafe.4",
  "p(a).\nq(X, Y) :- p(X).\n", "unsafe")

# ---------------------------------------------------------------- lex
H = hidden
T(H, "lex-01-comments", "lex", "2 comments (to end of line and to end of input)",
  "% leading comment\np(a). % trailing comment ?- p(b).\n% p(b).\np(c).%no space\n"
  "?- p(X). % query comment\n%last line, no newline",
  lines("?- p(X).", "X = a", "X = c"))
T(H, "lex-02-whitespace", "lex", "2 whitespace between any tokens, CR, tab, none required",
  "p(a).q(b).r(X):-p(X).\r\n  p\t(\tb\t)\t.\r\n?-r(\r\nX\r\n).\r\n",
  lines("?- r(X).", "X = a", "X = b"))
T(H, "lex-03-leading-zeros", "lex", "2 INT leading zeros; 6 header prints without zeros",
  "n(007). n(7). n(0). n(000). n(10). n(010).\n?- n(X).\n?- n(0007).\n?- n(00).\n?- n(8).\n",
  lines("?- n(X).", "X = 0", "X = 7", "X = 10", "?- n(7).", "yes", "?- n(0).", "yes",
        "?- n(8).", "no"))
E(H, "lex-04-underscore-prefix", "lex", "2 ANON followed by identifier char is a parse error",
  "q(a). r(a).\np(X) :- q(X), r(_Y).\n?- p(X).\n", "parse")
T(H, "lex-05-not-prefix", "lex", "2 notx / not_1 are LOWER, not the keyword",
  "notx(a). not_1(notx).\nnota(X) :- notx(X), not not_1(X).\n?- nota(X).\n?- not_1(X).\n",
  lines("?- nota(X).", "X = a", "?- not_1(X).", "X = notx"))
E(H, "lex-06-not-as-constant", "lex", "2 not is reserved",
  "p(a).\np(not).\n", "parse")
E(H, "lex-07-quotes", "lex", "2 no quoted strings",
  "p(a).\nq(\"b\").\n", "parse")
E(H, "lex-08-empty-parens", "lex", "3 p() is a parse error",
  "p().\n?- p.\n", "parse")
T(H, "lex-09-zero-arity", "lex", "3 arity 0 atoms; 6 ground query yes/no; 5 empty predicate",
  "ready.\ngo :- ready.\nstop :- go, halt.\n?- ready.\n?- go.\n?- stop.\n?- halt.\n",
  lines("?- ready.", "yes", "?- go.", "yes", "?- stop.", "no", "?- halt.", "no"))
T(H, "lex-10-identifier-chars", "lex", "2 identifier/variable characters",
  "link(a_1, bB2). link(bB2, c__).\ntwo(X_1, Y2) :- link(X_1, Z), link(Z, Y2).\n?- two(A_, B).\n",
  lines("?- two(A_, B).", "A_ = a_1, B = c__"))
E(H, "lex-11-split-if", "lex", "2 ':-' may not contain whitespace",
  "p(a).\nq(X) : - p(X).\n", "parse")
E(H, "lex-12-late-parse-error", "lex", "1 no output on error; 3 input ending mid-clause",
  "p(a).\n?- p(X).\np(b)", "parse")
E(H, "lex-13-int-then-ident", "lex", "2 longest match: 12ab is INT then LOWER",
  "p(12ab).\n", "parse")
E(H, "lex-14-not-call-syntax", "lex", "3 not applies to an atom: not (p) is a parse error",
  "p(a). q(b).\nr(X) :- q(X), not (p(X)).\n", "parse")
E(H, "lex-15-long-int", "lex", "2 more than 18 digits is a parse error",
  "n(1).\nn(0000000000000000001).\n", "parse")
E(H, "lex-16-comparison-head", "lex", "3 a comparison cannot be a fact",
  "p(a).\na = a.\n", "parse")
E(H, "lex-17-lone-bang", "lex", "2 lone ! is an error",
  "p(a). p(b).\nq(X) :- p(X), X ! a.\n", "parse")

# ---------------------------------------------------------------- recursion
T(H, "rec-01-mutual-even-odd", "rec", "5 model (mutual recursion); 6 integer order",
  "succ(0, 1). succ(1, 2). succ(2, 3). succ(3, 4). succ(4, 5).\neven(0).\n"
  "even(Y) :- odd(X), succ(X, Y).\nodd(Y) :- even(X), succ(X, Y).\n?- even(X).\n?- odd(X).\n",
  lines("?- even(X).", "X = 0", "X = 2", "X = 4", "?- odd(X).", "X = 1", "X = 3", "X = 5"))
T(H, "rec-02-cyclic-closure", "rec", "5 model (nonlinear recursion over a cycle)",
  "e(a, b). e(b, c). e(c, a). e(c, d).\ntc(X, Y) :- e(X, Y).\ntc(X, Y) :- tc(X, Z), tc(Z, Y).\n"
  "?- tc(a, X).\n?- tc(d, X).\n?- tc(X, X).\n",
  lines("?- tc(a, X).", "X = a", "X = b", "X = c", "X = d", "?- tc(d, X).", "no",
        "?- tc(X, X).", "X = a", "X = b", "X = c"))
T(H, "rec-03-same-generation", "rec", "5 model; repeated head variable",
  "person(a). person(b). person(c). person(d). person(e). person(f).\n"
  "par(b, a). par(c, a). par(d, b). par(e, c). par(f, c).\n"
  "sg(X, X) :- person(X).\nsg(X, Y) :- par(X, XP), par(Y, YP), sg(XP, YP).\n"
  "?- sg(d, Y).\n?- sg(b, Y).\n",
  lines("?- sg(d, Y).", "Y = d", "Y = e", "Y = f", "?- sg(b, Y).", "Y = b", "Y = c"))
T(H, "rec-04-three-way", "rec", "5 model (three mutually recursive predicates)",
  "a(1).\nb(X) :- a(X).\nc(X) :- b(X).\na(Y) :- c(X), step(X, Y).\n"
  "step(1, 2). step(2, 3). step(3, 1). step(5, 6).\n?- a(X).\n?- c(X).\n",
  lines("?- a(X).", "X = 1", "X = 2", "X = 3", "?- c(X).", "X = 1", "X = 2", "X = 3"))
T(H, "rec-05-constant-heads", "rec", "5 constants in heads; _ in positive body atom",
  "node(a). node(b).\nroot(top) :- node(_).\nreach(top, X) :- node(X).\n"
  "reach(X, Y) :- reach(X, Z), reach(Z, Y).\n?- root(R).\n?- reach(top, X).\n?- reach(a, X).\n",
  lines("?- root(R).", "R = top", "?- reach(top, X).", "X = a", "X = b", "?- reach(a, X).", "no"))
T(H, "rec-06-repeated-body-vars", "rec", "5 repeated variables in body atoms",
  "e(a, a). e(a, b). e(b, b). e(b, c).\nloop(X) :- e(X, X).\n"
  "twoloop(X, Y) :- e(X, Y), e(Y, Y), e(X, X).\n?- loop(X).\n?- twoloop(X, Y).\n",
  lines("?- loop(X).", "X = a", "X = b", "?- twoloop(X, Y).", "X = a, Y = a", "X = a, Y = b",
        "X = b, Y = b"))

# ---------------------------------------------------------------- negation
T(H, "neg-01-three-strata", "neg", "5 strata; negation with _",
  "n(1). n(2). n(3). n(4).\ne(1, 2). e(2, 3).\nhas_succ(X) :- e(X, _).\n"
  "last(X) :- n(X), not has_succ(X).\nnotlast(X) :- n(X), not last(X).\n?- last(X).\n?- notlast(X).\n",
  lines("?- last(X).", "X = 3", "X = 4", "?- notlast(X).", "X = 1", "X = 2"))
T(H, "neg-02-negated-closure", "neg", "5 negation of a recursive predicate",
  "e(a, b). e(b, c). e(d, d).\nnode(a). node(b). node(c). node(d).\n"
  "r(X, Y) :- e(X, Y).\nr(X, Y) :- e(X, Z), r(Z, Y).\n"
  "unreach(X, Y) :- node(X), node(Y), not r(X, Y).\n?- unreach(a, Y).\n?- unreach(X, a).\n?- unreach(d, d).\n",
  lines("?- unreach(a, Y).", "Y = a", "Y = d", "?- unreach(X, a).", "X = a", "X = b", "X = c",
        "X = d", "?- unreach(d, d).", "no"))
T(H, "neg-03-anon-in-negation", "neg", "5 not q(..., _) means no fact with any value there",
  "r(a, b, c). r(a, x, y). r(b, b, b).\ns(a). s(b). s(c).\nt(X) :- s(X), not r(X, _, _).\n"
  "u(X) :- s(X), not r(_, X, _).\nw(X) :- s(X), not r(_, _, X).\n?- t(X).\n?- u(X).\n?- w(X).\n",
  lines("?- t(X).", "X = c", "?- u(X).", "X = a", "X = c", "?- w(X).", "X = a"))
T(H, "neg-04-zero-arity-chain", "neg", "4 ground rules without positive atoms are safe; 5 strata",
  "p :- not q.\nq :- not r.\ns :- not p.\n?- p.\n?- q.\n?- r.\n?- s.\n",
  lines("?- p.", "no", "?- q.", "yes", "?- r.", "no", "?- s.", "yes"))
T(H, "neg-05-negation-constants", "neg", "5 negated atoms with constants and repeated variables",
  "e(a, a). e(a, b). e(b, a).\nn(a). n(b). n(c).\nnoloop(X) :- n(X), not e(X, X).\n"
  "notfrom_a(Y) :- n(Y), not e(a, Y).\n?- noloop(X).\n?- notfrom_a(Y).\n",
  lines("?- noloop(X).", "X = b", "X = c", "?- notfrom_a(Y).", "Y = c"))
T(H, "neg-06-rules-out-of-order", "neg", "5 strata complete before negation, regardless of clause order",
  "safe(X) :- node(X), not bad(X).\nbad(X) :- link(X, Y), bad(Y).\nbad(X) :- poison(X).\n"
  "node(a). node(b). node(c). node(d).\nlink(a, b). link(b, c). link(c, d).\npoison(c).\n"
  "?- safe(X).\n?- bad(X).\n",
  lines("?- safe(X).", "X = d", "?- bad(X).", "X = a", "X = b", "X = c"))
T(H, "neg-07-four-strata", "neg", "5 four strata; comparison with integer",
  "n(1). n(2). n(3). n(4). n(5).\na(X) :- n(X), X != 1.\nb(X) :- n(X), not a(X).\n"
  "c(X) :- n(X), not b(X), X != 5.\nd(X) :- n(X), not c(X).\n?- d(X).\n",
  lines("?- d(X).", "X = 1", "X = 5"))

# ---------------------------------------------------------------- comparisons
T(H, "cmp-01-var-var", "cmp", "5 = and != between variables; 6 tuple order",
  "p(1, 1). p(1, 2). p(a, a). p(a, 1).\nsame(X, Y) :- p(X, Y), X = Y.\n"
  "diff(X, Y) :- p(X, Y), X != Y.\n?- same(X, Y).\n?- diff(X, Y).\n",
  lines("?- same(X, Y).", "X = 1, Y = 1", "X = a, Y = a", "?- diff(X, Y).", "X = 1, Y = 2",
        "X = a, Y = 1"))
T(H, "cmp-02-constants", "cmp", "3 LOWER followed by = is a comparison; 5 value equality (007 = 7, ints never equal identifiers)",
  "q(a). q(b). q(7).\nisa(X) :- q(X), X = a.\nnota(X) :- q(X), a != X.\nseven(X) :- q(X), X = 007.\n"
  "?- isa(X).\n?- nota(X).\n?- seven(X).\n",
  lines("?- isa(X).", "X = a", "?- nota(X).", "X = 7", "X = b", "?- seven(X).", "X = 7"))
T(H, "cmp-03-ground", "cmp", "4 variable-free rules are safe; 5 ground comparisons",
  "t1 :- a = a.\nt2 :- a = b.\nt3 :- 1 != a.\nt4 :- 01 = 1.\nt5 :- 5 != 5.\n"
  "?- t1.\n?- t2.\n?- t3.\n?- t4.\n?- t5.\n",
  lines("?- t1.", "yes", "?- t2.", "no", "?- t3.", "yes", "?- t4.", "yes", "?- t5.", "no"))
T(H, "cmp-04-join-filter", "cmp", "5 != after a join",
  "e(a, b). e(b, c). e(c, a). e(a, a).\nnonloop2(X, Y) :- e(X, Z), e(Z, Y), X != Y.\n?- nonloop2(X, Y).\n",
  lines("?- nonloop2(X, Y).", "X = a, Y = b", "X = a, Y = c", "X = b, Y = a", "X = c, Y = a",
        "X = c, Y = b"))
T(H, "cmp-05-filters-first", "cmp", "4 safety counts positive atoms anywhere in the body; 5 literal order irrelevant",
  "q(1). q(2). q(3).\np(X, Y) :- X != Y, q(X), q(Y), Y = 3.\nr(X) :- not s(X), q(X).\ns(2).\n"
  "?- p(X, Y).\n?- r(X).\n",
  lines("?- p(X, Y).", "X = 1, Y = 3", "X = 2, Y = 3", "?- r(X).", "X = 1", "X = 3"))

# ---------------------------------------------------------------- unsafe
E(H, "uns-01-head-var", "unsafe", "4 unsafe.4 head variable", "q(a).\np(X, Y) :- q(X).\n", "unsafe")
E(H, "uns-02-fact-var", "unsafe", "4 unsafe.1 fact with named variable", "p(a).\np(X).\n", "unsafe")
E(H, "uns-03-fact-anon", "unsafe", "4 unsafe.1 fact with _", "p(a, b).\np(a, _).\n", "unsafe")
E(H, "uns-04-head-anon", "unsafe", "4 unsafe.2 _ in head", "q(a).\np(_) :- q(_).\n", "unsafe")
E(H, "uns-05-negation-var", "unsafe", "4 unsafe.4 variable only in a negated atom",
  "q(a). r(a, b).\np(X) :- q(X), not r(X, Y).\n", "unsafe")
E(H, "uns-06-eq-does-not-bind", "unsafe", "4 unsafe.4 comparisons never make a variable safe",
  "q(a).\np(X) :- q(Y), X = Y.\n", "unsafe")
E(H, "uns-07-anon-in-comparison", "unsafe", "4 unsafe.3 _ in a comparison",
  "q(a).\np(X) :- q(X), X != _.\n", "unsafe")
E(H, "uns-08-eq-constant", "unsafe", "4 unsafe.4 X = a does not bind X", "p(X) :- X = a.\n", "unsafe")
E(H, "uns-09-negation-only", "unsafe", "4 unsafe.4 variable in negated atom, no positive atom",
  "q(a).\np :- not q(X).\n", "unsafe")
T(H, "uns-10-safe-corners", "unsafe", "4 _ allowed in negated and positive atoms; ground rules safe",
  "q(a, b).\np :- not r.\ns :- a != b.\nt(c) :- not q(c, _).\nu :- q(_, _).\n?- p.\n?- s.\n?- t(X).\n?- u.\n",
  lines("?- p.", "yes", "?- s.", "yes", "?- t(X).", "X = c", "?- u.", "yes"))
E(H, "uns-11-var-from-other-rule", "unsafe", "4 unsafe.4 variables are per clause",
  "q(a).\np(X) :- q(X).\nr(Y) :- p(X).\n", "unsafe")
E(H, "uns-12-after-queries", "unsafe", "1 no query output on error; 4 unsafe.4",
  "q(a).\n?- q(X).\np(X) :- not q(X).\n", "unsafe")

# ---------------------------------------------------------------- arity
E(H, "ar-01-facts", "arity", "4 arity across facts", "p(a).\np(a, b).\n", "arity")
E(H, "ar-02-zero-vs-one", "arity", "4 arity 0 vs 1 (query counts)", "p.\n?- p(a).\n", "arity")
E(H, "ar-03-body", "arity", "4 arity in a body atom",
  "e(a, b).\npath(X, Y) :- e(X, Y).\nr(X) :- e(X).\n", "arity")
E(H, "ar-04-query", "arity", "4 arity in a query", "p(a).\n?- p(a, X).\n", "arity")
E(H, "ar-05-negated", "arity", "4 arity in a negated atom",
  "p(a).\nq(X) :- p(X), not p(X, X).\n", "arity")
T(H, "ar-06-constant-names", "arity", "3 a word may be a predicate name and a constant; constants have no arity",
  "p(p). p(q). q(p, p).\n?- p(X).\n?- q(p, X).\n",
  lines("?- p(X).", "X = p", "X = q", "?- q(p, X).", "X = p"))

# ---------------------------------------------------------------- priority
E(H, "pr-01-arity-over-unsafe", "priority", "4 priority: arity before unsafe",
  "p(X).\np(a, b).\n", "arity")
E(H, "pr-02-parse-over-arity", "priority", "4 priority: parse before arity",
  "p(a).\np(a, b).\nq(\n", "parse")
E(H, "pr-03-unsafe-over-unstrat", "priority", "4 priority: unsafe before unstratifiable",
  "q(a).\np(X) :- q(X), not p(X).\nr(Y) :- q(X).\n", "unsafe")
E(H, "pr-04-arity-over-unstrat", "priority", "4 priority: arity before unstratifiable",
  "p :- not p.\nq(a).\nq(a, a).\n", "arity")
E(H, "pr-05-parse-over-all", "priority", "4 priority: parse before everything",
  "p(X).\np(a, b).\ns :- not s.\n?- p(a", "parse")

# ---------------------------------------------------------------- stratification
E(H, "st-01-self-negation", "strat", "4 unstratifiable: negative self-loop",
  "p(a).\nq(X) :- p(X), not q(X).\n", "unstratifiable")
E(H, "st-02-mutual-negation", "strat", "4 unstratifiable: two-cycle of negations",
  "n(a).\np(X) :- n(X), not q(X).\nq(X) :- n(X), not p(X).\n", "unstratifiable")
E(H, "st-03-long-cycle", "strat", "4 unstratifiable: one negative edge on a three-cycle",
  "a(X) :- n(X), b(X).\nb(X) :- c(X).\nc(X) :- n(X), not a(X).\nn(1).\n", "unstratifiable")
T(H, "st-04-negation-outside-cycle", "strat", "4 positive cycles are fine; 5 strata",
  "n(1). n(2). e(1, 2). e(2, 1).\nr(X, Y) :- e(X, Y).\nr(X, Y) :- r(X, Z), r(Z, Y).\n"
  "nr(X, Y) :- n(X), n(Y), not r(X, Y).\nz(X) :- n(X), not nr(X, X).\n?- nr(X, Y).\n?- z(X).\n",
  lines("?- nr(X, Y).", "no", "?- z(X).", "X = 1", "X = 2"))
E(H, "st-05-cycle-via-other-rules", "strat", "4 unstratifiable: back path through two rules",
  "p(X) :- n(X), not q(X).\nq(X) :- r(X).\nr(X) :- p(X).\nn(a).\n", "unstratifiable")
T(H, "st-06-stratified-diamond", "strat", "4 negation of a predicate that does not reach back; 5 strata",
  "n(a). n(b). m(a).\np(X) :- n(X), not q(X).\nq(X) :- m(X).\nw(X) :- p(X), q(X).\n"
  "v(X) :- n(X), not w(X), not p(X).\n?- p(X).\n?- v(X).\n",
  lines("?- p(X).", "X = b", "?- v(X).", "X = a"))
E(H, "st-07-zero-arity-cycle", "strat", "4 unstratifiable with arity-0 predicates",
  "a :- b.\nb :- not c.\nc :- a.\n", "unstratifiable")

# ---------------------------------------------------------------- output
T(H, "out-01-value-order", "output", "6 order of values: integers numerically, before identifiers; bytewise identifiers",
  "v(b). v(10). v(aB). v(a). v(9). v(ab). v(a_). v(abc). v(100). v(0).\n?- v(X).\n",
  lines("?- v(X).", "X = 0", "X = 9", "X = 10", "X = 100", "X = a", "X = aB", "X = a_",
        "X = ab", "X = abc", "X = b"))
T(H, "out-02-variable-order", "output", "6 variables in first-occurrence order; tuple order",
  "p(b, 1). p(a, 2). p(a, 10). p(b, 0). p(1, z).\nswap(X, Y) :- p(Y, X).\n?- p(Y, X).\n?- swap(B, A).\n",
  lines("?- p(Y, X).", "Y = 1, X = z", "Y = a, X = 2", "Y = a, X = 10", "Y = b, X = 0",
        "Y = b, X = 1", "?- swap(B, A).", "B = 0, A = b", "B = 1, A = b", "B = 2, A = a",
        "B = 10, A = a", "B = z, A = 1"))
T(H, "out-03-projection-dedup", "output", "6 _ not reported; duplicates removed; ground with _",
  "e(a, 1). e(a, 2). e(b, 1). e(a, 3). e(c, 1).\n?- e(X, _).\n?- e(_, Y).\n?- e(_, _).\n?- e(d, _).\n",
  lines("?- e(X, _).", "X = a", "X = b", "X = c", "?- e(_, Y).", "Y = 1", "Y = 2", "Y = 3",
        "?- e(_, _).", "yes", "?- e(d, _).", "no"))
T(H, "out-04-repeated-query-vars", "output", "6 repeated named variables in a query",
  "t(a, a, b). t(a, b, a). t(b, b, b). t(1, 1, 1). t(c, a, c).\n"
  "?- t(X, X, Y).\n?- t(X, Y, X).\n?- t(X, X, X).\n?- t(X, Y, Z).\n",
  lines("?- t(X, X, Y).", "X = 1, Y = 1", "X = a, Y = b", "X = b, Y = b",
        "?- t(X, Y, X).", "X = 1, Y = 1", "X = a, Y = b", "X = b, Y = b", "X = c, Y = a",
        "?- t(X, X, X).", "X = 1", "X = b",
        "?- t(X, Y, Z).", "X = 1, Y = 1, Z = 1", "X = a, Y = a, Z = b", "X = a, Y = b, Z = a",
        "X = b, Y = b, Z = b", "X = c, Y = a, Z = c"))
T(H, "out-05-no-answers", "output", "6 'no' for queries with variables; 5 empty predicates",
  "p(a).\nq(X) :- p(X), X != a.\n?- q(X).\n?- nothing(X, Y).\n?- r.\n?- p(b).\n",
  lines("?- q(X).", "no", "?- nothing(X, Y).", "no", "?- r.", "no", "?- p(b).", "no"))
T(H, "out-06-header-normal-form", "output", "6 header normal form",
  "p(007, a).\n?-p(  007 ,a  ).\n?-   p(X,_).\n?- p(_ , Y).\n",
  lines("?- p(7, a).", "yes", "?- p(X, _).", "X = 7", "?- p(_, Y).", "Y = a"))
T(H, "out-07-query-position", "output", "5 queries see the whole program; 6 program order",
  "?- r(X).\nr(X) :- s(X).\n?- r(X).\ns(2). s(1).\n",
  lines("?- r(X).", "X = 1", "X = 2", "?- r(X).", "X = 1", "X = 2"))
T(H, "out-08-ground-queries", "output", "6 ground queries; integer values",
  "p(1, 2).\n?- p(1, 2).\n?- p(01, 02).\n?- p(2, 1).\n?- p(_, 2).\n",
  lines("?- p(1, 2).", "yes", "?- p(1, 2).", "yes", "?- p(2, 1).", "no", "?- p(_, 2).", "yes"))
T(H, "out-09-large-integers", "output", "2 18-digit INT; 6 numeric order",
  "n(999999999999999999). n(1000). n(99). n(000000000000000001).\n?- n(X).\n",
  lines("?- n(X).", "X = 1", "X = 99", "X = 1000", "X = 999999999999999999"))
T(H, "out-10-empty-program", "output", "1 no queries, no output, status 0",
  "% nothing here\np(a).\n", "")

# ---------------------------------------------------------------- big (computed by direct code)
def fmt_vals(names, tup):
    return ", ".join("%s = %s" % (n, v) for n, v in zip(names, tup))


def vkey(v):
    return (0, v, "") if isinstance(v, int) else (1, 0, v)


def tkey(t):
    return tuple(vkey(v) for v in t)


def reach_from(adj, s):
    seen, stack = set(), [s]
    while stack:
        x = stack.pop()
        for y in adj.get(x, ()):
            if y not in seen:
                seen.add(y)
                stack.append(y)
    return seen  # nodes reachable in >= 1 step


# big-01: integer graph, transitive closure, full listing
rng = random.Random(20261128)
N = 20
edges = set((i, i + 1) for i in range(1, N, 2))       # chain pieces
while len(edges) < 32:
    a, b = rng.randrange(1, N + 1), rng.randrange(1, N + 1)
    edges.add((a, b))
edges = sorted(edges)
adj = {}
for a, b in edges:
    adj.setdefault(a, set()).add(b)
prog = "".join("edge(%d, %d).\n" % e for e in edges)
prog += "path(X, Y) :- edge(X, Y).\npath(X, Y) :- edge(X, Z), path(Z, Y).\n"
prog += "?- path(1, X).\n?- path(X, X).\n?- path(X, Y).\n"
closure = sorted({(a, b) for a in range(1, N + 1) for b in reach_from(adj, a)}, key=tkey)
out = ["?- path(1, X)."] + (["X = %d" % b for b in sorted(reach_from(adj, 1))] or ["no"])
loops = sorted(a for a in range(1, N + 1) if a in reach_from(adj, a))
out += ["?- path(X, X)."] + (["X = %d" % a for a in loops] or ["no"])
out += ["?- path(X, Y)."] + [fmt_vals("XY", t) for t in closure]
T(H, "big-01-int-closure", "big", "5 recursion; 6 numeric order and tuple order on %d answers" % len(closure),
  prog, lines(*out))

# big-02: complete binary tree p1..p31, same generation; identifier order p1 < p10 < p2
par = [("p%d" % c, "p%d" % (c // 2)) for c in range(2, 32)]
depth = {("p%d" % i): (i.bit_length() - 1) for i in range(1, 32)}
prog = "".join("person(p%d).\n" % i for i in range(1, 32))
prog += "".join("par(%s, %s).\n" % pc for pc in par)
prog += "sg(X, X) :- person(X).\nsg(X, Y) :- par(X, XP), par(Y, YP), sg(XP, YP).\n"
prog += "?- sg(p9, Y).\n?- sg(X, Y).\n?- sg(p2, p3).\n?- sg(p4, p3).\n"
names = sorted(depth)  # Python str order is byte order for ASCII
out = ["?- sg(p9, Y)."] + ["Y = %s" % y for y in names if depth[y] == depth["p9"]]
out += ["?- sg(X, Y)."] + [fmt_vals("XY", (x, y)) for x in names for y in names if depth[x] == depth[y]]
out += ["?- sg(p2, p3).", "yes", "?- sg(p4, p3).", "no"]
T(H, "big-02-same-generation-tree", "big", "5 recursion; 6 bytewise identifier order (p1 < p10 < p2)",
  prog, lines(*out))

# big-03: reachability, unreachable nodes (negation), and a third stratum
rng = random.Random(7)
nodes = ["n%d" % i for i in range(30)]
es = set(("n%d" % i, "n%d" % (i + 1)) for i in range(8))  # a spine from the source
while len(es) < 40:
    a, b = rng.choice(nodes), rng.choice(nodes)
    es.add((a, b))
es = sorted(es)
adj = {}
for a, b in es:
    adj.setdefault(a, set()).add(b)
prog = "".join("node(%s).\n" % n for n in nodes) + "".join("arc(%s, %s).\n" % e for e in es)
prog += ("src(n0).\nreach(X) :- src(X).\nreach(Y) :- reach(X), arc(X, Y).\n"
         "lost(X) :- node(X), not reach(X).\n"
         "frontier(X) :- lost(X), arc(X, Y), reach(Y).\n"
         "orphan(X) :- lost(X), not frontier(X), not arc(_, X).\n"
         "?- reach(X).\n?- lost(X).\n?- frontier(X).\n?- orphan(X).\n")
reach = reach_from(adj, "n0") | {"n0"}
lost = set(nodes) - reach
frontier = {x for x in lost if any((x, y) in set(es) and y in reach for y in nodes)}
has_in = {b for _, b in es}
orphan = {x for x in lost if x not in frontier and x not in has_in}
out = []
for q, s in (("reach", reach), ("lost", lost), ("frontier", frontier), ("orphan", orphan)):
    out += ["?- %s(X)." % q] + (["X = %s" % x for x in sorted(s)] or ["no"])
T(H, "big-03-reach-and-negation", "big", "5 strata with recursion below negation; negation with _",
  prog, lines(*out))

# big-04: parity by mutual recursion over 0..40 with a chain and skips, plus negation
prog = "".join("next(%d, %d).\n" % (i, i + 1) for i in range(40))
prog += "".join("num(%d).\n" % i for i in range(41))
prog += ("ev(0).\nev(Y) :- od(X), next(X, Y).\nod(Y) :- ev(X), next(X, Y).\n"
         "mul3(0).\nmul3(Z) :- mul3(X), next(X, Y), next(Y, W), next(W, Z).\n"
         "sel(X) :- ev(X), not mul3(X).\nrest(X) :- num(X), not sel(X), not od(X).\n"
         "?- sel(X).\n?- rest(X).\n?- od(39).\n?- ev(39).\n")
ev = {i for i in range(41) if i % 2 == 0}
m3 = {i for i in range(41) if i % 3 == 0}
sel = ev - m3
rest = {i for i in range(41) if i not in sel and i % 2 == 0}
out = ["?- sel(X)."] + ["X = %d" % x for x in sorted(sel)]
out += ["?- rest(X)."] + ["X = %d" % x for x in sorted(rest)]
out += ["?- od(39).", "yes", "?- ev(39).", "no"]
T(H, "big-04-parity-strata", "big", "5 mutual recursion then two negation strata; 6 numeric order",
  prog, lines(*out))

# big-05: many derivations of the same facts; projection with duplicates; mixed values
A = list(range(1, 13)) + ["k%d" % i for i in range(1, 7)]
prog = "".join("a(%s).\n" % x for x in A)
prog += ("pair(X, Y) :- a(X), a(Y), X != Y.\n"
         "some(X) :- pair(X, _).\n"
         "linked(X, Z) :- pair(X, Y), pair(Y, Z).\n"
         "?- some(X).\n?- linked(1, Z).\n?- pair(_, k3).\n?- linked(X, X).\n")
srt = sorted(A, key=vkey)
out = ["?- some(X)."] + ["X = %s" % x for x in srt]
# linked(1, Z): exists Y != 1, Y != Z: with 18 values, every Z (including 1) qualifies
out += ["?- linked(1, Z)."] + ["Z = %s" % z for z in srt]
out += ["?- pair(_, k3).", "yes"]
out += ["?- linked(X, X)."] + ["X = %s" % x for x in srt]
T(H, "big-05-duplicate-derivations", "big", "5 set semantics; 6 deduplication, mixed value order",
  prog, lines(*out))


# ---------------------------------------------------------------- write
def write(dest, tests):
    os.makedirs(dest, exist_ok=True)
    for f in os.listdir(dest):
        if f.endswith((".dl", ".expected", ".status")):
            os.remove(os.path.join(dest, f))
    for t in tests:
        base = os.path.join(dest, t["name"])
        with open(base + ".dl", "w", newline="") as f:
            f.write(t["program"])
        with open(base + ".expected", "w", newline="") as f:
            f.write(t["expected"])
        with open(base + ".status", "w") as f:
            f.write("%d\n" % t["status"])


write(VISIBLE, visible)
write(HIDDEN, hidden)
names = [t["name"] for t in hidden]
assert len(names) == len(set(names))
with open(os.path.join(HIDDEN, "INDEX.md"), "w") as f:
    f.write("# Hidden tests\n\nGenerated by `private/tests_src/make_tests.py`. Category is the name prefix. "
            "The rule column names the SPEC.md section (1-6) and the rule the test relies on.\n\n")
    f.write("| Test | Category | Status | SPEC.md rule exercised |\n|---|---|---|---|\n")
    for t in hidden:
        f.write("| %s | %s | %d | %s |\n" % (t["name"], t["cat"], t["status"], t["rules"]))
    cats = {}
    for t in hidden:
        cats[t["cat"]] = cats.get(t["cat"], 0) + 1
    f.write("\nCounts: " + ", ".join("%s %d" % kv for kv in cats.items()) + ", total %d.\n" % len(hidden))
print("visible", len(visible), "hidden", len(hidden))
