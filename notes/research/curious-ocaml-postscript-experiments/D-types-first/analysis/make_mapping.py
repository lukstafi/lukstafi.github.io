import random, csv, sys
runs = ["T%02d" % i for i in range(1, 9)] + ["N%02d" % i for i in range(1, 9)]
rng = random.Random(20261128)
rng.shuffle(runs)
w = csv.writer(open(sys.argv[1], "w", newline=""))
w.writerow(["code", "original_run", "original_arm", "seed"])
for i, r in enumerate(runs, 1):
    w.writerow(["P%02d" % i, "sonnet/" + r, r[0], 20261128])
