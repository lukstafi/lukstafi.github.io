
### Phase 1, python writers

| measure | arm T, runs 1–8 | arm N, runs 1–8 | T median [range] | N median [range] | Mann–Whitney (two-sided, exact) |
|---|---|---|---|---|---|
| E1 hidden passed /80 | 80 80 80 80 80 78 80 80 | 80 80 80 80 80 80 80 80 | 80 [78–80] | 80 [80–80] | U=28, p=1.0000 (12870/12870) |
| normal-output tests /43 | 43 43 43 43 43 41 43 43 | 43 43 43 43 43 43 43 43 | 43 [41–43] | 43 [43–43] | |
| error tests /37 | 37 37 37 37 37 37 37 37 | 37 37 37 37 37 37 37 37 | 37 [37–37] | 37 [37–37] | |
| hidden tests ending in an uncaught exception | 0 0 0 0 0 2 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–2] | 0 [0–0] | |
| check.log runs | 5 5 8 6 5 6 3 4 | 2 1 1 1 1 1 1 1 | 5 [3–8] | 1 [1–2] | |
| check.log runs_types | 4 4 5 4 4 4 2 3 | 0 0 0 0 0 0 0 0 | 4 [2–5] | 0 [0–0] | |
| check.log runs_full | 1 1 3 2 1 2 1 1 | 2 1 1 1 1 1 1 1 | 1 [1–3] | 1 [1–2] | |
| check.log failed_builds | 2 2 3 2 2 2 0 1 | 0 0 0 0 0 0 0 0 | 2 [0–3] | 0 [0–0] | |
| check.log runs_with_failing_visible | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log runs_with_crash | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log first_all_pass_index | 5 5 4 4 5 4 3 4 | 1 1 1 1 1 1 1 1 | 4 [3–5] | 1 [1–1] | |
| check.log span_s | 38 42 42 58 34 39 38 38 | 4 0 0 0 0 0 0 0 | 38.5 [34–58] | 0 [0–4] | |
|   failed builds, syntax | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   failed builds, unbound | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   failed builds, type | 2 2 3 2 2 2 0 1 | 0 0 0 0 0 0 0 0 | 2 [0–3] | 0 [0–0] | |
|   failed builds, other | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| py_files | 7 7 6 6 7 7 7 7 | 1 1 1 1 1 1 1 1 | 7 [6–7] | 1 [1–1] | |
| loc | 528 508 443 484 466 451 507 520 | 375 343 369 361 432 380 353 403 | 495.5 [443–528] | 372 [343–432] | |
| type_decls | 21 22 18 21 18 19 22 20 | 2 2 1 2 2 2 3 2 | 20.5 [18–22] | 2 [1–3] | |
| classes | 15 14 12 12 13 13 15 15 | 2 2 1 2 2 2 3 2 | 13.5 [12–15] | 2 [1–3] | |
| type_aliases | 6 8 6 9 5 6 7 5 | 0 0 0 0 0 0 0 0 | 6 [5–9] | 0 [0–0] | |
| enum_members | 13 6 0 0 0 6 13 6 | 0 0 0 0 0 0 0 0 | 6 [0–13] | 0 [0–0] | |
| class_fields | 15 15 14 13 16 16 15 16 | 0 0 0 0 0 0 0 0 | 15 [13–16] | 0 [0–0] | |
| match_statements | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| assert_never | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| isinstance | 32 34 28 32 28 28 39 27 | 1 0 1 1 1 1 1 1 | 30 [27–39] | 1 [0–1] | |
| raise | 10 9 6 10 9 9 6 12 | 9 7 6 8 8 8 8 6 | 9 [6–12] | 8 [6–9] | |
| try | 1 1 1 1 1 1 1 2 | 1 1 1 1 1 1 1 1 | 1 [1–2] | 1 [1–1] | |
| any | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| type_ignore | 0 0 0 1 0 0 1 0 | 0 0 0 0 0 0 0 0 | 0 [0–1] | 0 [0–0] | |
| cast | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| functions | 35 39 29 30 33 32 32 35 | 22 23 18 19 23 21 24 23 | 32.5 [29–39] | 22.5 [18–24] | |
| functions_fully_annotated | 35 39 29 30 33 32 32 35 | 0 0 0 0 0 0 0 0 | 32.5 [29–39] | 0 [0–0] | |
| mypy invoked by a build script (1=yes) | 1 1 1 1 1 1 1 1 | 0 0 0 0 0 0 0 0 | 1 [1–1] | 0 [0–0] | |
| mypy --strict (1=yes) | 1 1 1 1 1 1 1 1 | 0 0 0 0 0 0 0 0 | 1 [1–1] | 0 [0–0] | |
| E7 tokens | 62776 63747 62422 63269 61347 61314 62214 62838 | 57864 56147 57302 56893 58076 56652 56728 57295 | 62599 [61314–63747] | 57094 [56147–58076] | |
| E7 duration, ms | 70399 73564 68415 76039 60614 63226 65644 69980 | 49174 37472 43478 42216 50319 41335 38935 44224 | 69197.5 [60614–76039] | 42847 [37472–50319] | |
| tool uses | 5 6 7 8 5 6 3 5 | 3 2 2 2 2 2 2 2 | 5.5 [3–8] | 2 [2–3] | |

heuristic term_repr: T tagged (union alias Term) / tagged (union alias Term) / tagged (union alias Term) / tagged (union alias Term) / tagged (union alias Term) / tagged (union alias Term) / tagged (union alias Term) / tagged (union alias Term); N tuple / tuple / tuple / tuple / tuple / tuple / tuple / tuple

heuristic error_repr: T strings / strings / strings / strings / strings / strings / strings / strings; N strings / strings / strings / strings / strings / strings / strings / strings

### Phase 2, python extenders (columns: original writer's run T01..T08, N01..N08)

codes: T P16 P07 P12 P02 P13 P06 P15 P01; N P04 P03 P14 P08 P09 P05 P10 P11

| measure | arm T, runs 1–8 | arm N, runs 1–8 | T median [range] | N median [range] | Mann–Whitney (two-sided, exact) |
|---|---|---|---|---|---|
| E2 hidden2 passed /172 | 172 172 171 172 171 168 172 172 | 172 172 171 172 171 170 172 171 | 172 [168–172] | 171.5 [170–172] | U=35, p=0.9021 (11610/12870) |
| new tests /92 | 92 92 91 92 91 89 92 92 | 92 92 91 92 91 90 92 91 | 92 [89–92] | 91.5 [90–92] | |
| regression tests /80 | 80 80 80 80 80 79 80 80 | 80 80 80 80 80 80 80 80 | 80 [79–80] | 80 [80–80] | |
| hidden tests ending in an uncaught exception | 0 0 0 0 0 4 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–4] | 0 [0–0] | |
| check.log runs | 2 2 1 1 1 1 1 1 | 1 1 1 2 1 1 2 2 | 1 [1–2] | 1 [1–2] | |
| check.log runs_types | 1 1 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–1] | 0 [0–0] | |
| check.log failed_builds | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log runs_with_failing_visible | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 1 | 0 [0–0] | 0 [0–1] | |
| check.log runs_with_crash | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 1 | 0 [0–0] | 0 [0–1] | |
| lines_added | 103 103 104 69 71 76 110 87 | 77 70 82 67 77 57 73 71 | 95 [69–110] | 72 [57–82] | |
| lines_removed | 16 15 24 25 23 26 21 16 | 17 14 16 18 13 13 19 12 | 22 [15–26] | 15 [12–19] | |
| files_changed | 7 7 5 6 7 7 7 7 | 1 1 1 1 1 1 1 1 | 7 [5–7] | 1 [1–1] | |
| files_new | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| decls_added | 7 7 5 3 5 6 9 7 | 0 0 1 0 0 1 0 0 | 6.5 [3–9] | 0 [0–1] | |
| type definitions changed (1=yes) | 1 1 1 1 1 1 1 1 | 0 0 1 0 0 1 0 0 | 1 [1–1] | 0 [0–1] | |
| loc after | 607 586 517 526 510 497 588 586 | 431 397 432 409 494 419 407 460 | 556 [497–607] | 425 [397–494] | |
| type_decls after | 21 23 19 21 19 20 23 21 | 2 2 2 2 2 3 3 2 | 21 [19–23] | 2 [2–3] | |
| any after | 0 0 0 2 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–2] | 0 [0–0] | |
| type_ignore after | 0 0 0 2 0 0 1 1 | 0 0 0 0 0 0 0 0 | 0 [0–2] | 0 [0–0] | |
| cast after | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| tokens | 67409 65956 66493 70446 66033 66098 67236 64797 | 61065 63245 60787 63182 73075 60946 63270 63955 | 66295.5 [64797–70446] | 63213.5 [60787–73075] | |
| duration, ms | 32565 38587 30285 172464 32728 32279 32039 27382 | 28270 29897 24980 36545 76319 30319 26827 26672 | 32422 [27382–172464] | 29083.5 [24980–76319] | |
| tool uses | 5 7 3 10 6 4 4 5 | 4 5 4 7 22 5 4 4 | 5 [3–10] | 4.5 [4–22] | |

failed tests: P12(T03): str-19-tab-and-high-bytes; P13(T05): str-19-tab-and-high-bytes; P06(T06): ord-04-ground-constants;ord-18-numeric-strings;reg-cmp-03-ground;str-20-string-led-comparison; P14(N03): str-19-tab-and-high-bytes; P09(N05): str-19-tab-and-high-bytes; P05(N06): cnt-30-big-closure;str-18-stratified; P11(N08): str-19-tab-and-high-bytes

pooled: 1 of 16 below 80 in phase 1; 7 of 16 below 172 in phase 2
phase 1 tokens: total 956884, median 59695
phase 1 duration_ms: total 895034, median 55466.5
phase 2 tokens: total 1043993, median 65376.5
phase 2 duration_ms: total 678158, median 31179

### Phase 1, typescript writers

| measure | arm T, runs 1–8 | arm N, runs 1–8 | T median [range] | N median [range] | Mann–Whitney (two-sided, exact) |
|---|---|---|---|---|---|
| E1 hidden passed /80 | 80 80 80 80 80 80 80 80 | 80 80 80 80 80 80 80 80 | 80 [80–80] | 80 [80–80] | U=32, p=1.0000 (12870/12870) |
| normal-output tests /43 | 43 43 43 43 43 43 43 43 | 43 43 43 43 43 43 43 43 | 43 [43–43] | 43 [43–43] | |
| error tests /37 | 37 37 37 37 37 37 37 37 | 37 37 37 37 37 37 37 37 | 37 [37–37] | 37 [37–37] | |
| hidden tests ending in an uncaught exception | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log runs | 3 4 4 2 5 3 6 2 | 1 2 1 2 2 2 3 1 | 3.5 [2–6] | 2 [1–3] | |
| check.log runs_types | 2 3 2 1 2 1 3 1 | 0 0 0 0 0 0 0 0 | 2 [1–3] | 0 [0–0] | |
| check.log runs_full | 1 1 2 1 3 2 3 1 | 1 2 1 2 2 2 3 1 | 1.5 [1–3] | 2 [1–3] | |
| check.log failed_builds | 1 1 2 0 2 1 3 0 | 0 1 0 1 0 0 0 0 | 1 [0–3] | 0 [0–1] | |
| check.log runs_with_failing_visible | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log runs_with_crash | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log first_all_pass_index | 3 3 4 2 5 3 6 2 | 1 2 1 2 1 1 1 1 | 3 [2–6] | 1 [1–2] | |
| check.log span_s | 44 49 59 35 42 36 39 42 | 0 9 0 6 7 7 8 0 | 42 [35–59] | 6.5 [0–9] | |
|   failed builds, syntax | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   failed builds, unbound | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
|   failed builds, type | 0 0 1 0 2 1 2 0 | 0 1 0 1 0 0 0 0 | 0.5 [0–2] | 0 [0–1] | |
|   failed builds, other | 1 1 1 0 0 0 1 0 | 0 0 0 0 0 0 0 0 | 0.5 [0–1] | 0 [0–0] | |
| ts_files | 7 8 9 7 7 6 8 7 | 1 1 1 1 1 1 1 1 | 7 [6–9] | 1 [1–1] | |
| loc | 433 516 503 418 454 399 378 450 | 376 356 387 387 361 414 419 387 | 441.5 [378–516] | 387 [356–419] | |
| type_decls | 17 20 24 17 23 21 22 17 | 12 10 11 11 9 9 10 10 | 20.5 [17–24] | 10 [9–12] | |
| type_aliases | 9 9 12 8 18 17 17 7 | 5 8 9 9 7 7 8 8 | 10.5 [7–18] | 8 [5–9] | |
| interfaces | 7 9 10 8 3 3 4 8 | 5 0 0 0 0 0 0 0 | 7.5 [3–10] | 0 [0–5] | |
| enums | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| classes | 1 2 2 1 2 1 1 2 | 2 2 2 2 2 2 2 2 | 1.5 [1–2] | 2 [2–2] | |
| union_members | 16 19 36 22 21 17 16 19 | 12 9 11 11 12 10 12 13 | 19 [16–36] | 11.5 [9–13] | |
| switch | 1 1 1 1 1 1 1 1 | 0 0 0 0 1 0 0 0 | 1 [1–1] | 0 [0–1] | |
| never | 1 1 1 1 1 1 0 1 | 0 1 1 0 1 1 1 1 | 1 [0–1] | 1 [0–1] | |
| throw | 2 5 5 5 5 5 15 2 | 9 11 9 10 7 9 9 7 | 5 [2–15] | 9 [7–11] | |
| try | 1 1 1 1 1 1 1 1 | 1 1 1 1 1 1 1 1 | 1 [1–1] | 1 [1–1] | |
| any | 0 0 0 0 0 0 3 0 | 0 3 5 0 0 3 1 5 | 0 [0–3] | 2 [0–5] | |
| as_assertions | 4 3 4 3 2 2 2 3 | 3 1 3 5 2 2 1 3 | 3 [2–4] | 2.5 [1–5] | |
| non_null | 4 31 31 9 8 8 9 7 | 9 5 9 6 10 9 9 7 | 8.5 [4–31] | 9 [5–10] | |
| ts_ignore | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| ts_expect_error | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| Map | 11 11 10 8 9 10 12 10 | 9 14 10 10 12 13 12 9 | 10 [8–12] | 11 [9–14] | |
| Set | 3 3 7 4 5 4 3 3 | 4 3 5 4 3 4 7 5 | 3.5 [3–7] | 4 [3–7] | |
| strict effective (1=yes) | 1 1 1 1 1 1 1 1 | 1 1 1 1 1 1 1 1 | 1 [1–1] | 1 [1–1] | |
| E7 tokens | 62184 62673 65512 59599 63753 61709 62131 62296 | 58597 61506 59479 60771 59057 60695 60862 61042 | 62240 [59599–65512] | 60733 [58597–61506] | |
| E7 duration, ms | 70297 69335 88611 51150 73417 62058 63813 68510 | 48265 66806 54353 59828 50396 62393 62594 65814 | 68922.5 [51150–88611] | 61110.5 [48265–66806] | |
| tool uses | 6 5 7 3 6 6 5 4 | 2 6 2 4 5 5 5 2 | 5.5 [3–7] | 4.5 [2–6] | |

heuristic term_repr: T discriminated union (Term.k) / discriminated union (Term.k) / discriminated union (Term.kind) / discriminated union (Term.k) / discriminated union (Term.k) / discriminated union (Term.k) / discriminated union (Term.kind) / discriminated union (Term.k); N unknown / unknown / unknown / unknown / unknown / unknown / unknown / unknown

heuristic error_repr: T union of literals (ErrorCategory) / union of literals (ErrorCategory) / union of literals (ErrorCategory) / union of literals (ErrorCategory) / union of literals (ErrorCategory) / union of literals (ErrorCategory) / union of literals (ErrorCategory) / union of literals (ErrorCategory); N strings / strings / strings / strings / strings / strings / strings / strings

### Phase 2, typescript extenders (columns: original writer's run T01..T08, N01..N08)

codes: T P14 P10 P09 P02 P16 P13 P04 P01; N P03 P15 P08 P06 P12 P07 P05 P11

| measure | arm T, runs 1–8 | arm N, runs 1–8 | T median [range] | N median [range] | Mann–Whitney (two-sided, exact) |
|---|---|---|---|---|---|
| E2 hidden2 passed /172 | 172 172 171 171 172 172 171 172 | 172 172 172 171 171 172 172 171 | 172 [171–172] | 172 [171–172] | U=32, p=1.0000 (12870/12870) |
| new tests /92 | 92 92 91 91 92 92 91 92 | 92 92 92 91 91 92 92 91 | 92 [91–92] | 92 [91–92] | |
| regression tests /80 | 80 80 80 80 80 80 80 80 | 80 80 80 80 80 80 80 80 | 80 [80–80] | 80 [80–80] | |
| hidden tests ending in an uncaught exception | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log runs | 2 1 2 1 3 3 1 2 | 1 3 2 1 1 3 2 1 | 2 [1–3] | 1.5 [1–3] | |
| check.log runs_types | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| check.log failed_builds | 0 0 0 0 2 1 0 1 | 0 2 1 0 0 0 0 0 | 0 [0–2] | 0 [0–2] | |
| check.log runs_with_failing_visible | 0 0 1 0 0 0 0 0 | 0 0 0 0 0 1 0 0 | 0 [0–1] | 0 [0–1] | |
| check.log runs_with_crash | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| lines_added | 79 67 72 75 61 70 62 65 | 57 53 68 65 62 69 62 73 | 68.5 [61–79] | 63.5 [53–73] | |
| lines_removed | 21 19 27 21 19 24 29 18 | 19 19 24 20 12 23 19 26 | 21 [18–29] | 19.5 [12–26] | |
| files_changed | 6 7 9 6 7 6 7 7 | 1 1 1 1 1 1 1 1 | 7 [6–9] | 1 [1–1] | |
| files_new | 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 | 0 [0–0] | 0 [0–0] | |
| decls_added | 7 7 12 8 8 7 7 8 | 4 4 3 3 3 4 2 5 | 7.5 [7–12] | 3.5 [2–5] | |
| type definitions changed (1=yes) | 1 1 1 1 1 1 1 1 | 1 1 1 1 1 1 1 1 | 1 [1–1] | 1 [1–1] | |
| loc after | 490 563 547 471 496 444 410 497 | 414 388 431 431 410 459 462 432 | 493 [410–563] | 431 [388–462] | |
| type_decls after | 17 20 24 17 23 21 22 17 | 13 10 11 12 9 9 10 10 | 20.5 [17–24] | 10 [9–13] | |
| any after | 0 0 0 0 0 0 4 0 | 0 3 6 0 0 4 1 6 | 0 [0–4] | 2 [0–6] | |
| as_assertions after | 8 3 4 5 2 2 2 3 | 3 2 3 5 2 2 1 3 | 3 [2–8] | 2.5 [1–5] | |
| non_null after | 4 32 32 11 8 8 9 7 | 9 5 9 6 14 9 9 7 | 8.5 [4–32] | 9 [5–14] | |
| tokens | 64320 65601 70036 65259 66364 63440 63631 68673 | 62750 67104 68134 62844 62682 71492 65080 65025 | 65430 [63440–70036] | 65052.5 [62682–71492] | |
| duration, ms | 32868 32074 43575 29339 40951 34551 27346 38040 | 27578 33515 35698 26179 26291 52560 33145 28481 | 33709.5 [27346–43575] | 30813 [26179–52560] | |
| tool uses | 7 6 7 5 9 6 4 8 | 4 5 5 4 4 10 7 5 | 6.5 [4–9] | 5 [4–10] | |

failed tests: P09(T03): str-19-tab-and-high-bytes; P02(T04): str-19-tab-and-high-bytes; P04(T07): str-19-tab-and-high-bytes; P06(N04): str-19-tab-and-high-bytes; P12(N05): str-19-tab-and-high-bytes; P11(N08): str-19-tab-and-high-bytes

pooled: 0 of 16 below 80 in phase 1; 6 of 16 below 172 in phase 2
phase 1 tokens: total 981866, median 61274
phase 1 duration_ms: total 1017640, median 63203.5
phase 2 tokens: total 1052435, median 65169.5
phase 2 duration_ms: total 542191, median 33006.5

### Across languages (Fisher's exact test, two-sided; OCaml = D's sixteen Sonnet runs: 2 of 16 below 80, 2 of 16 below 172)

- python phase 2: 7/16 against OCaml 2/16, p=0.1134
- python phase 1 (exploratory): 1/16 against OCaml 2/16, p=1.0000
- typescript phase 2: 6/16 against OCaml 2/16, p=0.2200
- typescript phase 1 (exploratory): 0/16 against OCaml 2/16, p=0.4839
