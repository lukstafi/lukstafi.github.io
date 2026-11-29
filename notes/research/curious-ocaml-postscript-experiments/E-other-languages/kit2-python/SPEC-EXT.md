# Specification extension: strings, ordering comparisons, undefined predicates, counting queries

This document extends `SPEC.md`. Everything in `SPEC.md` holds except where this document says otherwise. Section numbers in the form "§n" refer to `SPEC.md`.

The extension adds four things: string constants, the comparisons `<` and `<=`, a static error category `undefined`, and counting queries.

## 1. Lexical structure (changes to §2)

**Strings.** There is a new token, STRING. It is a `"` (byte 34), then zero or more string characters, then a closing `"`. A string character is one of:

- the escape `\"` (a backslash, byte 92, followed by `"`), which denotes the byte `"`;
- the escape `\\` (two backslashes), which denotes the byte `\`;
- any single byte other than `"`, `\` and line feed (byte 10), which denotes itself.

The *contents* of a string are the bytes its string characters denote, in order. The token `"a\"b"` has the three-byte contents `a"b`; the token `"a\\b"` has the three-byte contents `a\b`; `""` has empty contents.

- A `\` inside a string that is followed by any byte other than `"` and `\`, or by the end of the input, is a parse error. So `"a\nb"` (a backslash followed by the letter `n`) is a parse error.
- A string that is not closed before a line feed or before the end of the input is a parse error (an unterminated string). A string cannot span lines.
- Inside a string, `%`, whitespace and every other byte except `"`, `\` and line feed are part of the string: `"50% off"` is one STRING token with the contents `50% off`, and no comment begins inside it.
- §2 says that `"` is an error. That no longer holds: `"` begins a STRING. `'` is still a parse error.

**Ordering punctuation.** `<` and `<=` are new punctuation tokens. `<=` is a single token and may not contain whitespace: `< =` is the token `<` followed by the token `=`. `>` and `>=` are not tokens; `>` is still a parse error, as is any other byte not mentioned in §2 or here.

**Reserved word `count`.** The word `count` is a reserved word, like `not`. It is not a LOWER token. `countx`, `count_1` and `counts` are LOWER tokens, and `Count` is an UPPER token.

## 2. Grammar (changes to §3)

The rules for `query`, `literal` and `term` become:

```
query    ::= "?-" atom "."
           | "?-" "count" atom "."
literal  ::= atom
           | "not" atom
           | term "=" term
           | term "!=" term
           | term "<" term
           | term "<=" term
term     ::= LOWER | INT | STRING | UPPER | ANON
```

The other rules of §3 are unchanged.

- A query of the second form is a *counting query*. Its atom is the counting query's atom.
- The reserved word `count` may appear only directly after `?-`, and must be followed there by an atom. Anywhere else it is a parse error: `count(a).`, `p(count).`, `p :- count.`, `p :- not count.`, `?- count.` and `?- count count.` are all parse errors. `?- count not p.` and `?- count X = a.` are parse errors, because what follows `count` must be an atom.
- §3 says which literals are comparisons. That rule now reads: a literal that begins with a LOWER token immediately followed by `=`, `!=`, `<` or `<=` is a comparison; any other literal that begins with LOWER is an atom. A literal that begins with INT, STRING, UPPER or ANON can only be a comparison.
- **Names.** A LOWER, INT or STRING token in term position is a constant. A STRING is never a predicate name: `"p"(a).` and `?- "p".` are parse errors.
- Wherever §3 or §4 says "comparison", it now means a literal with any of `=`, `!=`, `<`, `<=`.

## 3. Static errors (changes to §4)

There is a fifth category of static error.

**`undefined`**: some atom in a rule body, or the atom of a query, has a predicate name that is not defined. A predicate name is *defined* when it is the predicate of at least one fact or of the head of at least one rule.

- Every body atom counts, positive or negated: in `p(a). q(X) :- p(X), not r(X).`, the predicate `r` is undefined.
- Every query counts, ordinary or counting: `p(a). ?- q(X).` and `p(a). ?- count q(X).` both have the error.
- Predicates of arity zero are treated like any other: in `go :- ready.`, with no fact `ready.` and no rule with head `ready`, the predicate `ready` is undefined.
- A predicate defined only by rules is defined, even if those rules never derive a fact: `r(X) :- s(X), r(X). s(a). ?- r(X).` has no `undefined` error (it prints `no`).
- Atoms in facts and in rule heads are never undefined occurrences. Comparisons contain no predicates.
- A fact defines its predicate even when the fact is unsafe (contains a variable): `p(X). ?- p(a).` has no `undefined` error, and reports `error: unsafe`.
- A program whose rules and queries use only defined predicates has no `undefined` error, however many unused predicates it defines.

**Safety.** The safety conditions of §4 apply unchanged to the new comparisons, since every comparison is now one of `=`, `!=`, `<` and `<=`. A comparison that contains `_` is unsafe (condition 3). A named variable in a comparison must occur in a positive atom of the same rule's body (condition 4): `p(X) :- q(X), X < Y.` is unsafe. Constants of every kind, strings included, may appear on either side of a comparison: `p :- 1 < 2.` and `p(X) :- q(X), X <= "m".` are safe.

**Arity.** The atom of a counting query counts for `arity` like the atom of any query: `p(a). ?- count p(a, X).` is an arity error.

**Stratification** is unchanged. Comparisons and queries add no edges to the dependency graph.

**Priority.** The order of §4 becomes: `parse`, `arity`, `undefined`, `unsafe`, `unstratifiable`. Only the first category in this order that the program has is reported, as one line `error: <category>`. So a program with an arity error and an undefined predicate reports `error: arity`, and a program with an undefined predicate and an unsafe rule reports `error: undefined`.

## 4. Meaning (changes to §5)

**Values.** A STRING constant denotes the string with its contents. Two strings are equal when their contents are the same bytes. A string never equals an identifier or an integer: `"a"` and `a` are different values, and so are `"7"` and `7`.

**Order of values.** This order replaces the one in §6, and it is used both for sorting answers and for the comparisons `<` and `<=`. Every integer precedes every identifier, and every identifier precedes every string. Integers are ordered by numeric value. Identifiers are ordered as in §6. Strings are ordered by comparing their contents (not their escaped spelling) byte by byte, left to right: at the first differing position the smaller byte code comes first, and a proper prefix comes before the longer string, so the empty string comes before every other string. For example, the ascending order of `"b"`, `b`, `"a\\b"`, `"A"`, `7`, `"ab"`, `""`, `"a\"b"` is `7`, `b`, `""`, `"A"`, `"a\"b"`, `"a\\b"`, `"ab"`, `"b"` (byte codes: `"` 34, `A` 65, `\` 92, `b` 98).

**Rule instances.** Two conditions join the list in §5:

- For each comparison `t1 < t2`: θ(t1) precedes θ(t2) in the order of values, and is not equal to it.
- For each comparison `t1 <= t2`: θ(t1) precedes θ(t2) in the order of values, or equals it.

Values of different kinds may be compared: `5 < a`, `a < "a"` and `5 <= "5"` hold, and `a < 5` does not.

## 5. Output (changes to §6)

**Printing a string.** Wherever §6 prints a value (in a header and in an answer line), a string is printed as `"`, then its contents with each `\` printed as `\\` and each `"` printed as `\"`, then `"`. Every other byte of the contents is printed as it is. So the constant written `"say \"hi\""` prints as `"say \"hi\""`, and `"a\\b"` prints as `"a\\b"`. Because a string has only this one spelling, a STRING token always prints exactly as it was written.

**Counting queries.** A counting query is answered in program order with the other queries, against the final model. It prints a header line and then exactly one line.

- The header is `?- count `, then its atom in the normal form of §6, then `.`. So `?-count p( X,_ ).` has the header `?- count p(X, _).`
- The second line is `count = N`, where N is a non-negative integer printed in decimal without leading zeros.
  - If the atom has named variables, N is the number of distinct tuples that the ordinary query `?- atom.` collects under §6, which is the number of answer lines it would print, or 0 when it would print `no`. The `_` positions are not part of a tuple, so `?- count edge(X, _).` counts the distinct X that have at least one edge, not the edges. A repeated variable must take the same value at each occurrence, as in §6.
  - If the atom has no named variables (only constants and `_`, or arity 0), N is 1 when some fact matches and 0 otherwise.

## 6. Worked examples

**Changed examples of §7.** Two of the examples in `SPEC.md` §7 have a different output under this extension. Every other example of §7 is unchanged.

- Example 3: `stop` has no facts and no rules, and it occurs in the body atom `not stop` and in the query `?- stop.` The whole input now prints the one line `error: undefined` and exits with status 1.
- Example 5, the input `q(a). p(X) :- q(X), not r(Y).`: the predicate `r` is undefined, and `undefined` comes before `unsafe`, so it now prints `error: undefined`.
- Example 5, the input `p(a). p(a, b). q(X) :- r. s :- not s.`, still prints `error: arity`; it is now also undefined (`r`), besides unsafe and unstratifiable.

### Example 6: strings

Input:
```
name(1, "Ann"). name(2, "bob"). name(3, "say \"hi\""). name(4, "a\\b"). name(5, ann).
?- name(_, X).
?- name(_, "bob").
?- name(N, "ann").
```
Output (exit status 0):
```
?- name(_, X).
X = ann
X = "Ann"
X = "a\\b"
X = "bob"
X = "say \"hi\""
?- name(_, "bob").
yes
?- name(N, "ann").
no
```
The identifier `ann` comes before every string. The string `"ann"` is not the identifier `ann`, so the last query has no answers.

### Example 7: ordering comparisons

Input:
```
v(3). v(10). v(b). v(a). v("a").
lt(X, Y) :- v(X), v(Y), X < Y, Y <= 10.
small(X) :- v(X), X <= a.
big(X) :- v(X), a < X.
?- lt(X, Y).
?- small(X).
?- big(X).
```
Output (exit status 0):
```
?- lt(X, Y).
X = 3, Y = 10
?- small(X).
X = 3
X = 10
X = a
?- big(X).
X = b
X = "a"
```

### Example 8: counting queries

Input:
```
edge(a, b). edge(a, c). edge(b, c). edge(c, c).
?- count edge(X, _).
?- count edge(X, Y).
?- count edge(X, X).
?- count edge(a, _).
?- count edge(d, _).
```
Output (exit status 0):
```
?- count edge(X, _).
count = 3
?- count edge(X, Y).
count = 4
?- count edge(X, X).
count = 1
?- count edge(a, _).
count = 1
?- count edge(d, _).
count = 0
```

### Example 9: static errors

Each of the following is a separate complete input. Each prints the one line shown and exits with status 1.

| Input | Output |
|---|---|
| `p(a). ?- q(X).` | `error: undefined` |
| `p(a). r :- p(a), not q.` | `error: undefined` |
| `p(a). ?- count q.` | `error: undefined` |
| `p(a). p(a, b). ?- q(X).` | `error: arity` (it is also undefined) |
| `p(X) :- q(Y).` | `error: undefined` (it is also unsafe) |
| `q(a). p(X) :- q(X), X < Y.` | `error: unsafe` |
| `q(a). p(X) :- q(X), X <= _.` | `error: unsafe` |
| `p("a).` | `error: parse` (unterminated string) |
| `p("a\b").` | `error: parse` (bad escape) |
| `count(a).` | `error: parse` (`count` is reserved) |
| `p(a). ?- count.` | `error: parse` |
| `p(a). q(X) :- p(X), X > a.` | `error: parse` (`>` is not a token) |
