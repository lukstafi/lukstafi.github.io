import random, csv, sys
# Usage: make_mapping.py <out.csv> <language> <seed>
# The 16 phase 1 runs of one language in a shuffled order, named P01..P16.
out, lang, seed = sys.argv[1], sys.argv[2], int(sys.argv[3])
runs = ["T%02d" % i for i in range(1, 9)] + ["N%02d" % i for i in range(1, 9)]
rng = random.Random(seed)
rng.shuffle(runs)
w = csv.writer(open(out, "w", newline=""))
w.writerow(["code", "original_run", "original_arm", "seed"])
for i, r in enumerate(runs, 1):
    w.writerow(["P%02d" % i, lang + "/" + r, r[0], seed])
