# Specification: a small Datalog interpreter

Write a program `datalog`. It reads one Datalog program from standard input, checks it for static errors, computes its model, and answers the program's queries on standard output.

## 1. Invocation

- `./datalog` takes no command-line arguments. It reads all of standard input as one program.
- If the program has a static error (section 4), the program writes exactly one line, `error: <category>`, to standard output and exits with status 1. It writes nothing else to standard output, not even answers to queries that precede the error.
- Otherwise it writes the answers to the queries (section 6) and exits with status 0. A program without queries produces no output.
- Every output line, including the last, ends with a single line feed (byte 10). There are no blank lines and no trailing spaces.
- Standard error is ignored by the tests.

## 2. Lexical structure

The input is a sequence of bytes. It is split into tokens from left to right; at each position the longest possible token is taken.

**Whitespace** is space (byte 32), tab (9), line feed (10) and carriage return (13). **A comment** runs from `%` up to the next line feed or the end of the input, and may contain any bytes. Whitespace and comments may appear between any two tokens and are otherwise ignored: `p ( a ) .` is the fact `p(a).`, and line breaks may fall anywhere between tokens. They are never required between tokens: `p(a).q(b).` is two facts. A comment or whitespace inside a token splits it (`: -` is not `:-`).

The tokens are:

| Token | Form | Notes |
|---|---|---|
| LOWER | a lowercase letter `a`–`z`, then zero or more of `a`–`z`, `A`–`Z`, `0`–`9`, `_` | except the word `not` |
| `not` | the word `not` | a reserved word. `notx` and `not_1` are LOWER tokens. |
| UPPER | an uppercase letter `A`–`Z`, then zero or more of `a`–`z`, `A`–`Z`, `0`–`9`, `_` | a named variable |
| ANON | `_` | the anonymous variable. A `_` immediately followed by a letter, digit or `_` is a parse error (`_x`, `_1`, `__` are errors). |
| INT | one or more digits `0`–`9` | value in decimal. Leading zeros are allowed and do not change the value: `007` and `7` are the same integer. A digit sequence longer than 18 digits (leading zeros included) is a parse error. |
| punctuation | `(` `)` `,` `.` `:-` `?-` `=` `!=` | `:-`, `?-` and `!=` are single tokens and may not contain whitespace. |

Any other byte outside a comment is a parse error. In particular there are no quoted strings: `"` and `'` are errors. A lone `:`, `?` or `!` is an error.

Because the longest token is taken, `ab1` is one LOWER token, and `12ab` is the INT `12` followed by the LOWER `ab` (which the grammar then rejects wherever it appears).

## 3. Grammar

```
program  ::= clause*
clause   ::= fact | rule | query
fact     ::= atom "."
rule     ::= atom ":-" literal ( "," literal )* "."
query    ::= "?-" atom "."
literal  ::= atom
           | "not" atom
           | term "=" term
           | term "!=" term
atom     ::= LOWER
           | LOWER "(" term ( "," term )* ")"
term     ::= LOWER | INT | UPPER | ANON
```

- An atom without parentheses has arity 0. An atom with parentheses has at least one argument: `p()` is a parse error.
- A literal that begins with a LOWER token immediately followed by `=` or `!=` is a comparison (for example `a = X`). Any other literal that begins with LOWER is an atom.
- `not` applies to a single atom. `not X = Y`, `not not p` and `not (p)` are parse errors.
- A rule body has at least one literal: `p :- .` is a parse error.
- A head is an atom. Comparisons, negated atoms and queries cannot be heads or facts: `a = b.` and `not p.` are parse errors.
- A query is a single atom. A query cannot contain `not`, a comparison, or more than one atom.
- The input ending in the middle of a clause (for example a missing final `.`) is a parse error.

**Names.** The LOWER token at the start of an atom is a *predicate name*. A LOWER or INT token in term position is a *constant*. The same word may be used as a predicate name and as a constant (`p(p).` is fine). An UPPER token is a *named variable*; within a clause, all occurrences of the same name are the same variable. Variables in different clauses are unrelated. Each ANON occurrence is a distinct variable that is never reported.

## 4. Static errors

A program has a static error of a category when the condition below holds. All four conditions are checked on the whole program before anything is evaluated.

**`parse`**: the input does not satisfy sections 2 and 3.

**`arity`**: some predicate name occurs in two atoms with different numbers of arguments. Every atom counts: facts, rule heads, positive and negated body atoms, and queries. For example `p.` together with `p(a).` is an arity error.

**`unsafe`**: any of the following.

1. A fact contains a variable (a named variable or `_`).
2. A rule's head contains `_`.
3. A comparison contains `_`.
4. A named variable occurs in a rule's head, in a negated atom, or in a comparison, but does not occur in any positive atom of the same rule's body. Comparisons never make a variable safe: `p(X) :- X = a.` is unsafe, and so is `p(X) :- q(Y), X = Y.`

`_` inside a positive or a negated body atom is allowed and never makes a rule unsafe. Queries are never unsafe. Conditions 1 to 4 are the only safety conditions: in particular a rule without named variables is safe even when its body has no positive atom, so `p :- not q.`, `p :- a = a.` and `r(b) :- not s(b, _).` are safe.

**`unstratifiable`**: build the dependency graph whose nodes are the predicate names. For every rule with head predicate `h`, and for every atom in its body with predicate `q`, there is an edge from `h` to `q`, labelled *negative* if the atom is negated and *positive* otherwise. The program is unstratifiable if there is a negative edge from some `h` to some `q` such that `h` can be reached from `q` along zero or more edges. So `p :- not p.` is unstratifiable, and so are `p :- not q.` with `q :- p.`. Comparisons add no edges.

**Priority.** When a program has errors of several categories, only the first category in the order `parse`, `arity`, `unsafe`, `unstratifiable` is reported. For example, a program with an arity error and an unsafe rule reports `error: arity`. Exactly one line is printed, however many errors of that category there are.

## 5. Meaning

**Values.** A constant denotes a value: a LOWER constant denotes the identifier of that spelling, an INT constant denotes an integer. Two values are equal when both are identifiers with the same spelling or both are integers with the same value. An identifier never equals an integer.

**Facts.** A *ground fact* is a predicate name with a list of values of the predicate's arity. The program's facts are ground facts.

**Rule instances.** A rule *fires* in a set of ground facts S, with the negations judged against a set N, under an assignment θ of a value to every named variable of the rule, when all of the following hold. (Write θ(t) for the value of term t: the constant's value, or the variable's value under θ.)

- For each positive body atom `q(t1, ..., tn)`: S contains a fact `q(v1, ..., vn)` with vi = θ(ti) for every ti that is not `_`. Each `_` matches any value independently.
- For each negated body atom `not q(t1, ..., tn)`: N contains no fact `q(v1, ..., vn)` with vi = θ(ti) for every ti that is not `_`. So `not parent(X, _)` holds when X is nobody's parent.
- For each comparison `t1 = t2`: θ(t1) equals θ(t2). For each `t1 != t2`: θ(t1) does not equal θ(t2).

When it fires, it derives the ground fact θ(head). A zero-arity atom is matched by the zero-arity fact of the same name.

**Strata.** A *stratification* gives every predicate name p a number s(p) ≥ 0 such that s(h) ≥ s(q) for every positive edge from h to q and s(h) > s(q) for every negative edge from h to q (edges as in section 4). A program without static errors has a stratification.

**Model.** Pick a stratification with largest number k. Let M start as the set of the program's facts. For i = 0, 1, ..., k in turn: repeatedly add to M every fact derived by a rule whose head predicate p has s(p) = i, firing in S = M with N = M, until no rule adds a new fact. The final M is the model. (Within stratum i, negated atoms only refer to predicates of strata below i, which are already complete, so the result is the least set closed under the stratum's rules. The model is the same for every stratification.)

**Queries** are answered against the final model, whatever their position in the program: a query may come before the facts and rules it depends on. Queries do not change the model. A predicate that has no facts and no rules is empty.

## 6. Output of a query

Queries are answered in program order. For each query, print a header line and then its answer lines.

**Header.** `?- ` followed by the query's atom in normal form, followed by `.`. The normal form of an atom is its predicate name; when the arity is above zero, it is followed by `(`, the arguments separated by `, ` (a comma and one space), and `)`. Arguments are printed as follows: an identifier as written; an integer in decimal without leading zeros (`0` for zero); a named variable as written; `_` as `_`. So `?-path( a,X ).` has the header `?- path(a, X).`, and `?- p(007).` has the header `?- p(7).`

**Matching.** A fact `q(v1, ..., vn)` of the model matches the query `?- q(t1, ..., tn).` when there is an assignment θ to the query's named variables with vi = θ(ti) for every ti that is not `_`. A named variable that occurs more than once must take the same value at each occurrence: `?- edge(X, X).` matches only loops.

**Query without named variables** (only constants and `_`, or arity 0): one line, `yes` if some fact matches, `no` otherwise.

**Query with named variables.** Let X1, ..., Xm be the distinct named variables of the query in order of their first occurrence, left to right. Each matching fact gives the tuple (θ(X1), ..., θ(Xm)). Collect the distinct tuples; the `_` positions are not part of a tuple, so facts that differ only there give one tuple. If there are none, print one line `no`. Otherwise print one line per distinct tuple, in ascending order (below), of the form

```
X1 = v1, X2 = v2, ..., Xm = vm
```

that is, each variable name, ` = `, its value printed as in the header, with the pairs separated by `, `. For example `Y = 2, X = a` for the query `?- p(Y, X).`

**Order of values.** Every integer precedes every identifier. Integers are ordered by numeric value (`9` before `10`). Identifiers are ordered by comparing byte codes left to right; at the first differing position the smaller byte code comes first, and a proper prefix comes before the longer word. So the ascending order of `b, 10, aB, a, 9, ab, a_, abc` is `9, 10, a, aB, a_, ab, abc, b` (byte codes: `B` 66, `_` 95, `b` 98).

**Order of tuples.** Lexicographic: compare the first components; when equal, the second; and so on.

## 7. Worked examples

Each example gives the complete standard input, the complete standard output, and the exit status.

### Example 1: recursion

Input:
```
% a small graph
edge(a, b).
edge(b, c).
edge(c, d).
path(X, Y) :- edge(X, Y).
path(X, Y) :- edge(X, Z), path(Z, Y).
?- path(a, X).
?- path(X, d).
?- path(d, a).
```
Output (exit status 0):
```
?- path(a, X).
X = b
X = c
X = d
?- path(X, d).
X = a
X = b
X = c
?- path(d, a).
no
```

### Example 2: negation, integers and the order of values

Input:
```
item(10). item(9). item(apple). item(0010). item(b2).
sold(9).
unsold(X) :- item(X), not sold(X).
?- unsold(X).
?-item( X ).
```
Output (exit status 0):
```
?- unsold(X).
X = 10
X = apple
X = b2
?- item(X).
X = 9
X = 10
X = apple
X = b2
```
`item(0010)` is the same fact as `item(10)`.

### Example 3: repeated and anonymous variables, comparisons, arity zero

Input:
```
?- go.
pair(1, 1). pair(1, 2). pair(2, 2). pair(3, 1).
differs(X, Y) :- pair(X, Y), X != Y.
ready.
go :- ready, not stop.
?- pair(X, X).
?- pair(_, Y).
?- differs(A, B).
?- stop.
?- pair(3, _).
```
Output (exit status 0):
```
?- go.
yes
?- pair(X, X).
X = 1
X = 2
?- pair(_, Y).
Y = 1
Y = 2
?- differs(A, B).
A = 1, B = 2
A = 3, B = 1
?- stop.
no
?- pair(3, _).
yes
```
The first query comes before the rules it uses. `stop` has no facts and no rules, so it is empty and `not stop` holds.

### Example 4: anonymous variable under negation

Input:
```
parent(ann, bob). parent(bob, cid).
person(ann). person(bob). person(cid).
childless(X) :- person(X), not parent(X, _).
?- childless(Who).
```
Output (exit status 0):
```
?- childless(Who).
Who = cid
```

### Example 5: static errors

Each of the following is a separate complete input. Each prints the one line shown and exits with status 1.

| Input | Output |
|---|---|
| `p(a). ?- p(X)` | `error: parse` (no final `.`) |
| `p(a). p(a, b). ?- p(X).` | `error: arity` |
| `q(a). p(X) :- q(Y).` | `error: unsafe` |
| `q(a). p(X) :- q(X), not r(Y).` | `error: unsafe` |
| `p :- not q. q :- p.` | `error: unstratifiable` |
| `p(a). p(a, b). q(X) :- r. s :- not s.` | `error: arity` (it is also unsafe and unstratifiable) |
| `?- p(X). p(X) :- p(X), not p(a).` | `error: unstratifiable` (no query output) |
