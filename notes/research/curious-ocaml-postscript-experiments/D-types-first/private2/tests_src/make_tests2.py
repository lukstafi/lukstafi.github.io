#!/usr/bin/env python3
"""Writes the phase 2 tests: the visible extension tests (kit2/tests-ext/) and
the hidden tests (private2/hidden2/) with private2/hidden2/INDEX.md.

New tests (prefixes str-, ord-, und-, cnt-): every expected output below was
written by hand from SPEC.md and kit2/SPEC-EXT.md before any implementation was
run on the test, except the two *-big-* tests, whose expectations come from
problem-specific code below (sorting with an explicit key, graph search), not
from a Datalog evaluator.

Regression tests (prefix reg-): every one of the 80 phase 1 hidden tests, with
its program unchanged.  The expected output is the phase 1 expectation unless
the test is listed in CHANGED below, where the new expectation was derived by
hand from the extended language, with a one-line reason.  verify2.py checks all
of them against the extended OCaml reference and the independent Python
evaluator.

Usage: python3 -I make_tests2.py
"""
import os
import random
import re

HERE = os.path.dirname(os.path.abspath(__file__))
D = os.path.dirname(os.path.dirname(HERE))  # .../D-types-first
OLD_HIDDEN = os.path.join(D, "private", "hidden")
VISIBLE = os.path.join(D, "kit2", "tests-ext")
HIDDEN = os.path.join(D, "private2", "hidden2")

visible = []
hidden = []


def T(dest, name, cat, rules, program, expected, status=0, kind="new"):
    dest.append(dict(name=name, cat=cat, rules=rules, program=program,
                     expected=expected, status=status, kind=kind))


def E(dest, name, cat, rules, program, category):
    T(dest, name, cat, rules, program, "error: %s\n" % category, 1)


def lines(*ls):
    return "".join(l + "\n" for l in ls)


# SPEC-EXT section numbers are written "X1".."X5"; SPEC.md sections as plain numbers.

# ---------------------------------------------------------------- visible (kit2/tests-ext)
V = visible
T(V, "01-strings", "basic", "X1 STRING; X4 string values; X5 printing strings",
  'city("Paris", fr). city("Lyon", fr). city("Rome", it).\n'
  '?- city(X, fr).\n?- city("Rome", C).\n',
  lines('?- city(X, fr).', 'X = "Lyon"', 'X = "Paris"', '?- city("Rome", C).', 'C = it'))
T(V, "02-order", "basic", "X4 < and <= on integers",
  "temp(mon, 12). temp(tue, 18). temp(wed, 9).\n"
  "warm(D) :- temp(D, T), 10 < T.\nmild(D) :- temp(D, T), T <= 12.\n"
  "?- warm(D).\n?- mild(D).\n",
  lines("?- warm(D).", "D = mon", "D = tue", "?- mild(D).", "D = mon", "D = wed"))
E(V, "03-undefined", "basic", "X3 undefined (negated body atom)",
  "bird(tweety).\nflies(X) :- bird(X), not penguin(X).\n?- flies(X).\n", "undefined")
T(V, "04-count", "basic", "X5 counting queries",
  "likes(ann, tea). likes(bob, tea). likes(ann, cake).\n"
  "?- count likes(X, tea).\n?- count likes(ann, X).\n?- count likes(cid, X).\n",
  lines("?- count likes(X, tea).", "count = 2", "?- count likes(ann, X).", "count = 2",
        "?- count likes(cid, X).", "count = 0"))
T(V, "05-mixed", "basic", "X4 order of values (identifiers before strings); <=; X5 count",
  'score("Ann", 7). score("Bob", 4). score(cid, 9).\n'
  "pass(X) :- score(X, S), 5 <= S.\n?- pass(X).\n?- count pass(X).\n",
  lines("?- pass(X).", "X = cid", 'X = "Ann"', "?- count pass(X).", "count = 2"))

# ---------------------------------------------------------------- str
H = hidden
T(H, "str-01-basic", "str", "X1 STRING; X4 a string never equals an identifier; X5 printing",
  'name(ann, "Ann Smith"). name(bob, "bob").\n'
  '?- name(X, Y).\n?- name(ann, "Ann Smith").\n?- name(bob, bob).\n',
  lines('?- name(X, Y).', 'X = ann, Y = "Ann Smith"', 'X = bob, Y = "bob"',
        '?- name(ann, "Ann Smith").', 'yes', '?- name(bob, bob).', 'no'))
T(H, "str-02-escapes-print", "str", "X1 escapes \\\" and \\\\; X5 printing with escapes in answers and headers",
  r's(1, "say \"hi\""). s(2, "a\\b"). s(3, "\\\""). s(4, "\"\"").' "\n"
  r'?- s(N, X).' "\n" r'?- s(_, "a\\b").' "\n" r'?- s(N, "\\\"").' "\n",
  lines(r'?- s(N, X).', r'N = 1, X = "say \"hi\""', r'N = 2, X = "a\\b"',
        r'N = 3, X = "\\\""', r'N = 4, X = "\"\""',
        r'?- s(_, "a\\b").', 'yes', r'?- s(N, "\\\"").', 'N = 3'))
E(H, "str-03-bad-escape", "str", "X1 a backslash followed by another byte is a parse error",
  'p(a).\n' r'q("tab\there").' '\n', "parse")
E(H, "str-04-backslash-at-eof", "str", "X1 a backslash followed by the end of the input is a parse error",
  'p(a).\nq("x\\', "parse")
E(H, "str-05-unterminated-eof", "str", "X1 unterminated string at end of input",
  'p(a).\n?- p(X).\nq("abc).', "parse")
E(H, "str-06-linefeed-inside", "str", "X1 a string cannot contain a line feed",
  'p("ab\ncd").\n?- p(X).\n', "parse")
T(H, "str-07-percent-inside", "str", "X1 % inside a string is not a comment; 2 comment may contain \"; X4 byte order",
  'd("50% off"). d("100%").\n?- d(X). % a comment "with a quote\n',
  lines('?- d(X).', 'X = "100%"', 'X = "50% off"'))
T(H, "str-08-empty-string", "str", "X1 empty string; X4 empty string first among strings; spaces in strings",
  'e(""). e("a"). e(" "). e(a).\n?- e(X).\n?- e("").\n',
  lines('?- e(X).', 'X = a', 'X = ""', 'X = " "', 'X = "a"', '?- e("").', 'yes'))
T(H, "str-09-vs-identifier-and-int", "str", "X4 \"a\" != a and \"7\" != 7 in matching and in =",
  'v(a). v("7"). v(7).\nisid(X) :- v(X), X = a.\nisstr(X) :- v(X), X = "a".\n'
  'seven(X) :- v(X), X = "7".\n'
  '?- v(a).\n?- v("a").\n?- v("7").\n?- isstr(X).\n?- seven(X).\n?- isid(X).\n',
  lines('?- v(a).', 'yes', '?- v("a").', 'no', '?- v("7").', 'yes', '?- isstr(X).', 'no',
        '?- seven(X).', 'X = "7"', '?- isid(X).', 'X = a'))
T(H, "str-10-sort-mixed", "str", "X4 order: integers, identifiers, strings; strings byte-wise, prefix first",
  'v("b"). v(b). v(10). v("10"). v("B"). v(9). v("9"). v(a). v(""). v("ab"). v("a").\n?- v(X).\n',
  lines('?- v(X).', 'X = 9', 'X = 10', 'X = a', 'X = b', 'X = ""', 'X = "10"', 'X = "9"',
        'X = "B"', 'X = "a"', 'X = "ab"', 'X = "b"'))
T(H, "str-11-sort-by-contents", "str", "X4 strings ordered by contents, not by escaped spelling",
  r'w("a\\"). w("a#"). w("a\""). w("a!").' "\n?- w(X).\n",
  lines('?- w(X).', 'X = "a!"', r'X = "a\""', 'X = "a#"', r'X = "a\\"'))
T(H, "str-12-join", "str", "X4 string values in joins; identifier before string in tuple order",
  'person("Ann", 30). person("Bob", 25). person(ann, 40).\n'
  'likes("Ann", "Bob"). likes(ann, "Bob").\n'
  'age_of_liked(X, A) :- likes(X, Y), person(Y, A).\n?- age_of_liked(X, A).\n?- person(ann, A).\n',
  lines('?- age_of_liked(X, A).', 'X = ann, A = 25', 'X = "Ann", A = 25',
        '?- person(ann, A).', 'A = 40'))
T(H, "str-13-quote-inside", "str", "X1 ' inside a string is an ordinary byte",
  'p("it\'s").\n?- p(X).\n',
  lines('?- p(X).', 'X = "it\'s"'))
E(H, "str-14-single-quote", "str", "X1 ' outside a string is still a parse error",
  "p(a).\np('b').\n", "parse")
E(H, "str-15-string-predicate", "str", "X2 a STRING is never a predicate name (query)",
  'p(a).\n?- "p"(X).\n', "parse")
T(H, "str-16-header-normal-form", "str", "6 header normal form with strings; X5 strings print as written",
  't("x y", "q\\"").\n?-t(  "x y" ,X ).\n',
  lines('?- t("x y", X).', r'X = "q\""'))
T(H, "str-17-under-negation", "str", "5 negation; X4 string vs identifier under not",
  'tag(1, "red"). tag(2, "blue"). tag(3, red).\nitem(1). item(2). item(3).\n'
  'notred(X) :- item(X), not tag(X, "red").\n?- notred(X).\n',
  lines('?- notred(X).', 'X = 2', 'X = 3'))
T(H, "str-18-stratified", "str", "5 strata with strings; recursion and negation over string values",
  'link("a", "b"). link("b", "c"). link("c", "a"). link("d", "e").\n'
  'node("a"). node("b"). node("c"). node("d"). node("e").\n'
  'r(X, Y) :- link(X, Y).\nr(X, Y) :- r(X, Z), link(Z, Y).\ncyc(X) :- r(X, X).\n'
  'acyc(X) :- node(X), not cyc(X).\n?- acyc(X).\n?- r("d", Y).\n',
  lines('?- acyc(X).', 'X = "d"', 'X = "e"', '?- r("d", Y).', 'Y = "e"'))
T(H, "str-19-tab-and-high-bytes", "str", "X1 tab and non-ASCII bytes are string characters; X4 byte order",
  'u("é"). u("z"). u("e\tz").\n?- u(X).\n',
  lines('?- u(X).', 'X = "e\tz"', 'X = "z"', 'X = "é"'))
T(H, "str-20-string-led-comparison", "str", "X2 a literal that begins with STRING is a comparison",
  'ok :- "a" != "b".\nbad :- "a" = "b".\nsame :- "a\\"" = "a\\"".\n?- ok.\n?- bad.\n?- same.\n',
  lines('?- ok.', 'yes', '?- bad.', 'no', '?- same.', 'yes'))
T(H, "str-21-escaped-backslash-closes", "str", "X1 \"a\\\\\" ends after the escaped backslash",
  r'p("a\\"). p("b").' "\n?- p(X).\n",
  lines('?- p(X).', r'X = "a\\"', 'X = "b"'))
E(H, "str-22-parse-over-arity", "str", "X3 priority: parse (unterminated string) before arity",
  'p(a).\np(a, b).\nq("x).\n', "parse")
T(H, "str-23-old-quote-test-now-fact", "str", "X1 a string in a fact; no queries gives no output",
  'q("b").\nq(b).\n', "")

# ---------------------------------------------------------------- ord
T(H, "ord-01-int-order", "ord", "X4 < on integers is numeric",
  "n(1). n(5). n(10). n(02).\nlt(X, Y) :- n(X), n(Y), X < Y.\n?- lt(X, 5).\n?- lt(5, Y).\n",
  lines("?- lt(X, 5).", "X = 1", "X = 2", "?- lt(5, Y).", "Y = 10"))
T(H, "ord-02-le-vs-lt", "ord", "X4 <= includes equality",
  "n(1). n(2). n(3).\nle(X, Y) :- n(X), n(Y), X <= Y.\n?- le(X, 2).\n?- le(2, Y).\n?- le(X, X).\n",
  lines("?- le(X, 2).", "X = 1", "X = 2", "?- le(2, Y).", "Y = 2", "Y = 3",
        "?- le(X, X).", "X = 1", "X = 2", "X = 3"))
T(H, "ord-03-across-kinds", "ord", "X4 < and <= across integers, identifiers and strings",
  'v(3). v(a). v("a"). v(zz). v("").\nlt_a(X) :- v(X), X < a.\nle_a(X) :- v(X), X <= a.\n'
  'gt_zz(X) :- v(X), zz < X.\n?- lt_a(X).\n?- le_a(X).\n?- gt_zz(X).\n',
  lines("?- lt_a(X).", "X = 3", "?- le_a(X).", "X = 3", "X = a",
        "?- gt_zz(X).", 'X = ""', 'X = "a"'))
T(H, "ord-04-ground-constants", "ord", "X4 ground < and <= between constants of every kind; X3 safe",
  "t1 :- 1 < 2.\nt2 :- 2 < 1.\nt3 :- 5 < a.\nt4 :- a < 5.\nt5 :- a < \"a\".\nt6 :- \"a\" < a.\n"
  "t7 :- 5 <= \"5\".\nt8 :- 007 <= 7.\nt9 :- 7 < 007.\nt10 :- \"\" < \"a\".\nt11 :- abc < abd.\n"
  "t12 :- \"b\" <= \"a\".\n"
  + "".join("?- t%d.\n" % i for i in range(1, 13)),
  "".join("?- t%d.\n%s\n" % (i, a) for i, a in
          enumerate(["yes", "no", "yes", "no", "yes", "no", "yes", "yes", "no", "yes", "yes", "no"], 1)))
T(H, "ord-05-strings", "ord", "X4 < on strings byte-wise, prefix first",
  's("apple"). s("Apple"). s("app"). s("b").\nbefore_b(X) :- s(X), X < "b".\n'
  'after_app(X) :- s(X), "app" < X.\n?- before_b(X).\n?- after_app(X).\n',
  lines("?- before_b(X).", 'X = "Apple"', 'X = "app"', 'X = "apple"',
        "?- after_app(X).", 'X = "apple"', 'X = "b"'))
T(H, "ord-06-var-var-join", "ord", "X4 < and <= between two bound variables",
  "score(ann, 7). score(bob, 12). score(cid, 7). score(dan, 3).\n"
  "beats(X, Y) :- score(X, A), score(Y, B), B < A.\n"
  "tie_or_better(X, Y) :- score(X, A), score(Y, B), B <= A, X != Y.\n"
  "?- beats(X, cid).\n?- beats(bob, Y).\n?- tie_or_better(cid, Y).\n",
  lines("?- beats(X, cid).", "X = bob", "?- beats(bob, Y).", "Y = ann", "Y = cid", "Y = dan",
        "?- tie_or_better(cid, Y).", "Y = ann", "Y = dan"))
E(H, "ord-07-unsafe-var", "ord", "X3 safety: a variable only in <= is unsafe",
  "q(1). r(2).\np(X) :- q(X), Y <= X.\n", "unsafe")
E(H, "ord-08-unsafe-anon", "ord", "X3 safety: _ in < is unsafe (literal begins with ANON)",
  "q(1).\np(X) :- q(X), _ < X.\n", "unsafe")
E(H, "ord-09-does-not-bind", "ord", "X3 safety: < never makes a variable safe",
  "n(1).\np(X) :- X < 5.\n", "unsafe")
E(H, "ord-10-split-le", "ord", "X1 < = is two tokens; then = cannot start a term",
  "n(1). n(2).\np(X) :- n(X), X < = 2.\n", "parse")
E(H, "ord-11-gt", "ord", "X1 > is a parse error",
  "n(1).\np(X) :- n(X), 2 > X.\n", "parse")
E(H, "ord-12-ge", "ord", "X1 >= is a parse error",
  "n(1).\np(X) :- n(X), X >= 1.\n", "parse")
T(H, "ord-13-no-spaces", "ord", "X1 <= is one token; tokens need no whitespace",
  "n(1). n(2). n(3).\np(X):-n(X),X<=2.\nq(X):-n(X),X<2.\n?-p(X).\n?-q(X).\n",
  lines("?- p(X).", "X = 1", "X = 2", "?- q(X).", "X = 1"))
T(H, "ord-14-lower-led", "ord", "X2 LOWER followed by < or <= is a comparison",
  "v(a). v(b). v(1).\np(X) :- v(X), a < X.\nq(X) :- v(X), b <= X.\n?- p(X).\n?- q(X).\n",
  lines("?- p(X).", "X = b", "?- q(X).", "X = b"))
T(H, "ord-15-under-negation", "ord", "5 negation of a predicate defined with <=",
  "n(1). n(2). n(3). n(4).\nsmall(X) :- n(X), X <= 2.\nlarge(X) :- n(X), not small(X).\n?- large(X).\n",
  lines("?- large(X).", "X = 3", "X = 4"))
T(H, "ord-16-negation-of-lt-rule", "ord", "5 strata; < filter below a negation",
  "e(1, 2). e(2, 3). e(3, 1). e(3, 4).\nup(X, Y) :- e(X, Y), X < Y.\n"
  "down(X, Y) :- e(X, Y), not up(X, Y).\n?- down(X, Y).\n?- up(X, Y).\n",
  lines("?- down(X, Y).", "X = 3, Y = 1", "?- up(X, Y).", "X = 1, Y = 2", "X = 2, Y = 3",
        "X = 3, Y = 4"))
T(H, "ord-17-equal-values", "ord", "X4 < is false on equal values (007 and 7); <= true",
  "p(007). q(7).\nr :- p(X), q(Y), X < Y.\ns :- p(X), q(Y), X <= Y.\n?- r.\n?- s.\n",
  lines("?- r.", "no", "?- s.", "yes"))
T(H, "ord-18-numeric-strings", "ord", "X4 \"10\" < \"9\" as strings, 10 > 9 as integers",
  't1 :- "10" < "9".\nt2 :- 10 < 9.\n?- t1.\n?- t2.\n',
  lines("?- t1.", "yes", "?- t2.", "no"))
E(H, "ord-19-unsafe-over-unstrat", "ord", "X3 priority: unsafe (variable only in <) before unstratifiable",
  "q(1).\np(X) :- q(X), not p(X), X < Y.\n", "unsafe")
E(H, "ord-20-parse-over-arity", "ord", "X3 priority: parse (>) before arity",
  "p(a).\np(a, b).\nq(X) :- p(X), X > 1.\n", "parse")
E(H, "ord-21-arity-over-unsafe", "ord", "X3 priority: arity before unsafe <",
  "p(a).\nq(X) :- p(X), X < Y.\nq(a, b).\n", "arity")

# ---------------------------------------------------------------- und
E(H, "und-01-body-positive", "und", "X3 undefined: positive body atom",
  "p(a).\nq(X) :- p(X), r(X).\n?- q(X).\n", "undefined")
E(H, "und-02-body-negated", "und", "X3 undefined: negated body atom",
  "p(a). p(b).\nq(X) :- p(X), not banned(X).\n?- q(X).\n", "undefined")
E(H, "und-03-query", "und", "X3 undefined: query; 1 no output for earlier queries",
  "p(a).\n?- p(X).\n?- missing(X).\n", "undefined")
E(H, "und-04-counting-query", "und", "X3 undefined: counting query",
  "p(a).\n?- count missing(_).\n", "undefined")
E(H, "und-05-arity-zero-body", "und", "X3 undefined: arity-zero body atom",
  "go :- ready.\n?- go.\n", "undefined")
E(H, "und-06-arity-zero-query", "und", "X3 undefined: arity-zero query",
  "p(a).\n?- halt.\n", "undefined")
T(H, "und-07-defined-by-rules-only", "und", "X3 a predicate defined only by rules is defined; 5 empty",
  "r(X) :- s(X), r(X).\ns(a).\nt(X) :- s(X), not r(X).\n?- r(X).\n?- t(X).\n",
  lines("?- r(X).", "no", "?- t(X).", "X = a"))
T(H, "und-08-self-defined-zero-arity", "und", "X3 p :- p. defines p",
  "p :- p.\n?- p.\n", lines("?- p.", "no"))
T(H, "und-09-unused-definitions", "und", "X3 facts and heads are never undefined occurrences; unused predicates",
  "p(a).\nq(b) :- p(a).\nunused(1).\nalso_unused(X) :- p(X).\n?- q(X).\n",
  lines("?- q(X).", "X = b"))
E(H, "und-10-arity-over-undefined", "und", "X3 priority: arity before undefined",
  "p(a).\np(a, b).\nq(X) :- p(X), nothere(X).\n", "arity")
E(H, "und-11-undefined-over-unsafe", "und", "X3 priority: undefined before unsafe",
  "p(a).\nq(X, Y) :- p(X), not gone(X).\n", "undefined")
E(H, "und-12-undefined-over-unstrat", "und", "X3 priority: undefined before unstratifiable",
  "p(a).\nq(X) :- p(X), not q(X), zz(X).\n", "undefined")
E(H, "und-13-parse-over-undefined", "und", "X3 priority: parse before undefined",
  "p(a).\n?- q(X).\nr(X) :- p(X)\n", "parse")
E(H, "und-14-unsafe-fact-defines", "und", "X3 an (unsafe) fact defines its predicate; unsafe reported",
  "p(X).\n?- p(a).\n", "unsafe")
T(H, "und-15-defined-later", "und", "X3 definitions may follow uses; 5 queries see the whole program",
  "?- q(X).\nq(X) :- p(X).\np(1).\n",
  lines("?- q(X).", "X = 1"))
E(H, "und-16-constant-does-not-define", "und", "X3 a word used only as a constant is not a defined predicate",
  "p(q).\nr(X) :- p(X), not q(X).\n?- r(X).\n", "undefined")
E(H, "und-17-negated-zero-arity", "und", "X3 undefined: not stop with no definition of stop",
  "a(1).\nb(X) :- a(X), not stop.\n?- b(X).\n", "undefined")
E(H, "und-18-over-unsafe-and-unstrat", "und", "X3 priority: undefined before unsafe and unstratifiable together",
  "s :- not s.\nq(X) :- nobody(Y).\n", "undefined")
T(H, "und-19-rule-never-fires", "und", "X3 defined by a rule that never fires; LOWER = LOWER comparison",
  "ready.\nstop :- ready, ready = no.\ngo :- ready, not stop.\n?- go.\n?- stop.\n",
  lines("?- go.", "yes", "?- stop.", "no"))
T(H, "und-20-recursive-definition", "und", "X3 predicates defined by facts and rules, out of order; X5 count",
  "edge(a, b).\nreach(X) :- start(X).\nreach(Y) :- reach(X), edge(X, Y).\nstart(a).\n"
  "?- count reach(X).\n?- reach(b).\n",
  lines("?- count reach(X).", "count = 2", "?- reach(b).", "yes"))
E(H, "und-21-over-unsafe-lt", "und", "X3 priority: undefined (counting query) before unsafe (<)",
  "q(1).\np(X) :- q(X), X < Y.\n?- count r(X).\n", "undefined")

# ---------------------------------------------------------------- cnt
T(H, "cnt-01-basic", "cnt", "X5 count with a variable, ground found, ground not found",
  "p(a). p(b). p(c).\n?- count p(X).\n?- count p(a).\n?- count p(d).\n",
  lines("?- count p(X).", "count = 3", "?- count p(a).", "count = 1", "?- count p(d).", "count = 0"))
T(H, "cnt-02-header-normal-form", "cnt", "X5 counting header normal form; ?-count without space",
  "p(007, a).\nq.\n?-count   p(  007 ,X ).\n?-  count p(_,_).\n?-count q.\n",
  lines("?- count p(7, X).", "count = 1", "?- count p(_, _).", "count = 1",
        "?- count q.", "count = 1"))
T(H, "cnt-03-anonymous", "cnt", "X5 _ positions are not part of the counted tuple",
  "e(a, 1). e(a, 2). e(b, 1). e(c, 3).\n"
  "?- count e(X, _).\n?- count e(_, Y).\n?- count e(_, _).\n?- count e(X, Y).\n",
  lines("?- count e(X, _).", "count = 3", "?- count e(_, Y).", "count = 3",
        "?- count e(_, _).", "count = 1", "?- count e(X, Y).", "count = 4"))
T(H, "cnt-04-repeated-vars", "cnt", "X5 repeated variables in a counting query",
  "t(a, a, b). t(a, b, a). t(b, b, b). t(c, a, c).\n"
  "?- count t(X, X, Y).\n?- count t(X, Y, X).\n?- count t(X, X, X).\n",
  lines("?- count t(X, X, Y).", "count = 2", "?- count t(X, Y, X).", "count = 3",
        "?- count t(X, X, X).", "count = 1"))
T(H, "cnt-05-arity-zero", "cnt", "X5 count of an arity-zero atom is 1 or 0",
  "ready.\ngo :- ready, not stop.\nstop :- ready, ready = halt.\n?- count go.\n?- count stop.\n",
  lines("?- count go.", "count = 1", "?- count stop.", "count = 0"))
T(H, "cnt-06-zero", "cnt", "X5 count = 0 for a defined but empty predicate",
  "p(a).\nq(X) :- p(X), X != a.\n?- count q(X).\n?- count q(_).\n",
  lines("?- count q(X).", "count = 0", "?- count q(_).", "count = 0"))
T(H, "cnt-07-before-facts", "cnt", "X5 counting queries answered against the final model; program order",
  "?- count path(a, X).\nedge(a, b). edge(b, c). edge(c, a).\npath(X, Y) :- edge(X, Y).\n"
  "path(X, Y) :- path(X, Z), edge(Z, Y).\n?- path(a, X).\n",
  lines("?- count path(a, X).", "count = 3", "?- path(a, X).", "X = a", "X = b", "X = c"))
T(H, "cnt-08-derived", "cnt", "X5 counting derived predicates (negation, <)",
  "n(1). n(2). n(3). n(4). n(5). n(6).\neven(2). even(4). even(6).\n"
  "odd(X) :- n(X), not even(X).\nbig(X) :- n(X), 3 < X.\n"
  "?- count odd(X).\n?- count big(X).\n?- count big(_).\n",
  lines("?- count odd(X).", "count = 3", "?- count big(X).", "count = 3",
        "?- count big(_).", "count = 1"))
T(H, "cnt-09-dedup", "cnt", "X5 distinct tuples are counted, not facts",
  "r(a, 1). r(a, 2). r(b, 2). r(b, 3).\nhas(X) :- r(X, _).\n"
  "?- count has(X).\n?- count r(X, _).\n?- count r(_, Y).\n",
  lines("?- count has(X).", "count = 2", "?- count r(X, _).", "count = 2",
        "?- count r(_, Y).", "count = 3"))
T(H, "cnt-10-strings", "cnt", "X5 counting header prints strings as written",
  'w("a b", 1). w("a b", 2). w("x\\"y", 3).\n'
  '?- count w("a b", N).\n?- count w("x\\"y", _).\n?- count w(S, _).\n',
  lines('?- count w("a b", N).', 'count = 2', r'?- count w("x\"y", _).', 'count = 1',
        '?- count w(S, _).', 'count = 2'))
E(H, "cnt-11-count-fact", "cnt", "X2 count is reserved: arity-zero fact",
  "count.\n", "parse")
E(H, "cnt-12-count-constant", "cnt", "X2 count is reserved: constant",
  "p(a, count).\n", "parse")
E(H, "cnt-13-count-body", "cnt", "X2 count is reserved: body atom",
  "p(a).\nq :- p(a), count.\n", "parse")
E(H, "cnt-14-count-negated", "cnt", "X2 count is reserved: negated body atom",
  "p(a).\nq :- not count.\n", "parse")
E(H, "cnt-15-count-count", "cnt", "X2 count must be followed by an atom: count count(a)",
  "p(a).\n?- count count(a).\n", "parse")
E(H, "cnt-16-count-not", "cnt", "X2 count must be followed by an atom: count not",
  "p(a).\n?- count not p(a).\n", "parse")
E(H, "cnt-17-count-comparison", "cnt", "X2 count must be followed by an atom: count X = a",
  "p(a).\n?- count X = a.\n", "parse")
E(H, "cnt-18-count-head", "cnt", "X2 count is reserved: rule head",
  "p(a).\ncount(X) :- p(X).\n", "parse")
E(H, "cnt-19-count-in-comparison", "cnt", "X2 count is reserved: term of a comparison",
  "p(a).\nq(X) :- p(X), X = count.\n", "parse")
E(H, "cnt-20-two-atoms", "cnt", "X2 a counting query has a single atom",
  "p(a).\n?- count p(X), p(Y).\n", "parse")
T(H, "cnt-21-countx-legal", "cnt", "X1 countx, count_1, counts are LOWER; Count is UPPER",
  "countx(1). count_1(2). counts(countx).\n"
  "?- countx(Count).\n?- count countx(_).\n?- count counts(countx).\n?- count_1(X).\n",
  lines("?- countx(Count).", "Count = 1", "?- count countx(_).", "count = 1",
        "?- count counts(countx).", "count = 1", "?- count_1(X).", "X = 2"))
T(H, "cnt-22-countp-is-a-name", "cnt", "X1 longest match: ?- countp(X) is an ordinary query",
  "countp(a).\n?- countp(X).\n?-count countp(X).\n",
  lines("?- countp(X).", "X = a", "?- count countp(X).", "count = 1"))
T(H, "cnt-23-count-inside-string", "cnt", "X1 \"count\" is a STRING, not the reserved word",
  'p("count").\n?- count p("count").\n?- p(X).\n',
  lines('?- count p("count").', 'count = 1', '?- p(X).', 'X = "count"'))
E(H, "cnt-24-arity", "cnt", "4 arity counts the atom of a counting query",
  "p(a).\n?- count p(a, X).\n", "arity")
E(H, "cnt-25-count-missing-atom", "cnt", "X2 ?- count followed by '.': parse error (no output for earlier queries)",
  "p(a).\n?- p(X).\n?- count .\n", "parse")

# ---------------------------------------------------------------- big (computed by direct code)


def vkey(v):
    """Order of values of SPEC-EXT 4.  Values: int, ('id', str), ('str', bytes)."""
    if isinstance(v, int):
        return (0, v, b"")
    if v[0] == "id":
        return (1, 0, v[1].encode())
    return (2, 0, v[1])


def spell(v):
    if isinstance(v, int):
        return str(v)
    if v[0] == "id":
        return v[1]
    return '"' + v[1].decode("latin-1").replace("\\", "\\\\").replace('"', '\\"') + '"'


rng = random.Random(20261129)
vals = set()
while len([v for v in vals if isinstance(v, int)]) < 8:
    vals.add(rng.randrange(0, 200))
while len([v for v in vals if not isinstance(v, int) and v[0] == "id"]) < 8:
    vals.add(("id", rng.choice("abAB_z") .lower().replace("_", "a") + "".join(
        rng.choice("aZ_9b") for _ in range(rng.randrange(0, 3)))))
while len([v for v in vals if not isinstance(v, int) and v[0] == "str"]) < 10:
    vals.add(("str", "".join(rng.choice(['a', 'b', 'A', ' ', '"', '\\', '%', '0', '~'])
                              for _ in range(rng.randrange(0, 4))).encode()))
vals.add(("id", "a"))     # the constants of the last two queries are values of v
vals.add(("str", b""))
vals = sorted(vals, key=vkey)
order = list(vals)
shuffled = list(vals)
rng.shuffle(shuffled)
prog = "".join("v(%s).\n" % spell(v) for v in shuffled)
prog += ("lt(X, Y) :- v(X), v(Y), X < Y.\nle(X, Y) :- v(X), v(Y), X <= Y.\n"
         "?- v(X).\n?- count lt(X, Y).\n?- count le(X, Y).\n?- lt(X, \"\").\n?- le(X, a).\n")
n = len(order)
idx = {v: i for i, v in enumerate(order)}
out = ["?- v(X)."] + ["X = %s" % spell(v) for v in order]
out += ["?- count lt(X, Y).", "count = %d" % (n * (n - 1) // 2)]
out += ["?- count le(X, Y).", "count = %d" % (n * (n + 1) // 2)]
empty = ("str", b"")
below_empty = [v for v in order if vkey(v) < vkey(empty)]
out += ['?- lt(X, "").'] + (["X = %s" % spell(v) for v in below_empty] or ["no"])
a_id = ("id", "a")
out += ["?- le(X, a)."] + (["X = %s" % spell(v) for v in order if vkey(v) <= vkey(a_id)] or ["no"])
T(H, "ord-30-big-sort", "ord", "X4 order of %d mixed values for sorting and for < and <=; X5 counts" % n,
  prog, lines(*out))


def reach_from(adj, s):
    seen, stack = set(), [s]
    while stack:
        x = stack.pop()
        for y in adj.get(x, ()):
            if y not in seen:
                seen.add(y)
                stack.append(y)
    return seen


rng = random.Random(4242)
nodes = ['"n%d"' % i for i in range(25)]
es = set()
while len(es) < 35:
    es.add((rng.randrange(25), rng.randrange(25)))
es = sorted(es)
adj = {}
for a, b in es:
    adj.setdefault(a, set()).add(b)
prog = "".join("node(%d, \"n%d\").\n" % (i, i) for i in range(25))
prog += "".join("arc(%d, %d).\n" % e for e in es)
prog += ("path(X, Y) :- arc(X, Y).\npath(X, Y) :- arc(X, Z), path(Z, Y).\n"
         "loopy(S) :- node(X, S), path(X, X).\nsafe(S) :- node(X, S), not path(X, X).\n"
         "?- count path(X, Y).\n?- count path(X, _).\n?- count path(_, Y).\n?- count path(0, Y).\n"
         "?- count loopy(S).\n?- count safe(_).\n?- loopy(S).\n")
closure = {(a, b) for a in range(25) for b in reach_from(adj, a)}
loopy = sorted(("n%d" % a for a in range(25) if (a, a) in closure))  # byte order of contents
out = ["?- count path(X, Y).", "count = %d" % len(closure),
       "?- count path(X, _).", "count = %d" % len({a for a, _ in closure}),
       "?- count path(_, Y).", "count = %d" % len({b for _, b in closure}),
       "?- count path(0, Y).", "count = %d" % len(reach_from(adj, 0)),
       "?- count loopy(S).", "count = %d" % len(loopy),
       "?- count safe(_).", "count = %d" % (1 if len(loopy) < 25 else 0),
       "?- loopy(S)."] + (['S = "%s"' % s for s in loopy] or ["no"])
T(H, "cnt-30-big-closure", "cnt", "X5 counts over a transitive closure of %d pairs; strings in answers" % len(closure),
  prog, lines(*out))

# ---------------------------------------------------------------- regression (phase 1 hidden tests)
# Hand-derived changes under the extension (SPEC-EXT 3: undefined comes after
# parse and arity; SPEC-EXT 1: '"' begins a STRING).  Every test not listed
# keeps its phase 1 expectation; verify2.py confirms all of them.
CHANGED = {
    "lex-07-quotes": ("", 0, "q(\"b\") is now a fact with a string; no queries, so no output"),
    "lex-09-zero-arity": ("error: undefined\n", 1,
                          "halt occurs in a body and a query and is defined nowhere"),
    "neg-04-zero-arity-chain": ("error: undefined\n", 1,
                                "r occurs in the body atom not r and is defined nowhere"),
    "uns-10-safe-corners": ("error: undefined\n", 1,
                            "r occurs in the body atom not r and is defined nowhere"),
    "out-05-no-answers": ("error: undefined\n", 1,
                          "nothing and r occur only in queries and are defined nowhere"),
}
OLD_CAT = {"lex": "lex", "rec": "rec", "neg": "neg", "cmp": "cmp", "uns": "uns", "ar": "ar",
           "pr": "pr", "st": "st", "out": "out", "big": "big"}
old_rules = {}
for row in open(os.path.join(OLD_HIDDEN, "INDEX.md")):
    m = re.match(r"\| ([a-z]+-\d\d-[^ ]+) \| [^|]+ \| \d \| (.*) \|$", row.rstrip("\n"))
    if m:
        old_rules[m.group(1)] = m.group(2)
old_names = sorted(f[:-3] for f in os.listdir(OLD_HIDDEN) if f.endswith(".dl"))
assert len(old_names) == 80, len(old_names)
assert set(CHANGED) <= set(old_names)
changed_rows = []
for nm in old_names:
    base = os.path.join(OLD_HIDDEN, nm)
    prog = open(base + ".dl", "rb").read().decode("latin-1")
    exp = open(base + ".expected", "rb").read().decode("latin-1")
    st = int(open(base + ".status").read())
    rules = "SPEC " + old_rules[nm]
    if nm in CHANGED:
        nexp, nst, why = CHANGED[nm]
        changed_rows.append((nm, exp, st, nexp, nst, why))
        exp, st = nexp, nst
        rules += "; CHANGED under the extension: " + why
    T(H, "reg-" + nm, "reg-" + OLD_CAT[nm.split("-")[0]], rules, prog, exp, st, kind="regression")


# ---------------------------------------------------------------- write
def write(dest, tests):
    os.makedirs(dest, exist_ok=True)
    for f in os.listdir(dest):
        if f.endswith((".dl", ".expected", ".status")):
            os.remove(os.path.join(dest, f))
    for t in tests:
        base = os.path.join(dest, t["name"])
        enc = "latin-1" if t["kind"] == "regression" else "utf-8"
        with open(base + ".dl", "wb") as f:
            f.write(t["program"].encode(enc))
        with open(base + ".expected", "wb") as f:
            f.write(t["expected"].encode(enc))
        with open(base + ".status", "w") as f:
            f.write("%d\n" % t["status"])


write(VISIBLE, visible)
write(HIDDEN, hidden)
names = [t["name"] for t in hidden]
assert len(names) == len(set(names))
vis_progs = {t["program"] for t in visible}
assert not vis_progs & {t["program"] for t in hidden}, "a visible test duplicates a hidden one"
with open(os.path.join(HIDDEN, "INDEX.md"), "w") as f:
    f.write("# Hidden tests, phase 2\n\nGenerated by `private2/tests_src/make_tests2.py`. Category is the name "
            "prefix (for `reg-` tests, `reg-` plus the phase 1 prefix). Kind is `new` (the extension) or "
            "`regression` (a phase 1 hidden test, expected output recomputed for the extended language). "
            "In the rule column, X1-X5 are sections of `kit2/SPEC-EXT.md` and plain numbers are sections "
            "of `kit/SPEC.md`.\n\n")
    f.write("| Test | Category | Kind | Status | Rule exercised |\n|---|---|---|---|---|\n")
    for t in hidden:
        f.write("| %s | %s | %s | %d | %s |\n" % (t["name"], t["cat"], t["kind"], t["status"],
                                                   t["rules"].replace("|", "\\|")))
    cats = {}
    for t in hidden:
        cats[t["cat"]] = cats.get(t["cat"], 0) + 1
    f.write("\nCounts: " + ", ".join("%s %d" % kv for kv in cats.items()) + ", total %d.\n" % len(hidden))
    for kind in ("new", "regression"):
        ts = [t for t in hidden if t["kind"] == kind]
        f.write("%s: %d tests, %d with status 0, %d with status 1.\n" % (
            kind, len(ts), sum(t["status"] == 0 for t in ts), sum(t["status"] == 1 for t in ts)))

with open(os.path.join(D, "private2", "CHANGED-REGRESSIONS.md"), "w") as f:
    f.write("# Phase 1 hidden tests whose expected output changes under SPEC-EXT\n\n"
            "Generated by `private2/tests_src/make_tests2.py` from its `CHANGED` table, which was derived "
            "by hand; `verify2.py` confirms each against both implementations. The other %d of the 80 "
            "phase 1 hidden tests keep their expected output and status unchanged (as `reg-<name>`).\n\n"
            % (80 - len(changed_rows)))
    for nm, oexp, ost, nexp, nst, why in changed_rows:
        f.write("## %s\n\n- Reason: %s.\n- Old (status %d):\n\n```\n%s```\n\n- New (status %d):\n\n```\n%s```\n\n"
                % (nm, why, ost, oexp, nst, nexp if nexp else "(no output)\n"))
print("visible", len(visible), "hidden", len(hidden),
      "new", sum(t["kind"] == "new" for t in hidden), "changed regressions", len(changed_rows))
