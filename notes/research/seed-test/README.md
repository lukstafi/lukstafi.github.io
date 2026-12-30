# Seed test: pilot of 30 December 2026

Do the two senses of a neuron turn up together again when the network is trained from another start? See section 8 of [the outline](../representations-essay-outline.md) for the result and its limits.

Run in this order, in a Python environment with torch, transformers, scipy, scikit-learn and pyarrow. The scripts expect Apple's `mps` device. `get.py` downloads about 1.5 GB into `dl/`, which should not be committed.

1. `get.py`: four Pythia-160M networks and 10,000 documents of the Pile.
2. `pass1.py NET` for `orig`, `ws1` and `ds1`: each neuron's strongest 0.1 percent of positions, in layer 6 of 0 to 11.
3. `ctx.py`, then `ref.py`: 100 contexts per neuron, and their positions in a fourth network (`ws2`) that supplies relatedness.
4. `senses.py`: clusters the contexts into senses.
5. `pairs.py SRC DST`: recurrence against matched controls.
6. `cooc.py`: adds co-occurrence, and compares a new start with a new data order.

`ws1` and `ws2` are the corrected weight-seed models. `ds1` keeps the original start and changes the order of the data. Layer, thresholds and clustering were fixed before any comparison between networks was made; the co-occurrence step was in the plan and was coded after the first comparison.
