# Outcome counts per configuration

Denominators: 19 vulnerable-labelled and 3 safe-labelled case rows (cases/cases.csv; one collapsed verdict per case row).

| config | TP | FN | FP | TN | other (timeout/exception/mixed) |
|---|---|---|---|---|---|
| baseline | 7/19 | 12/19 | 1/3 | 2/3 | 0 |
| off | 0/19 | 0/19 | 0/3 | 0/3 | 0 |
| settled_only | 0/19 | 0/19 | 0/3 | 0/3 | 0 |
| nonpromise_only | 0/19 | 0/19 | 0/3 | 0/3 | 0 |
| full | 15/19 | 4/19 | 1/3 | 2/3 | 0 |

## Authors' regression tests (odgen_test.py) per configuration

- baseline: Ran 6 tests in 3.765s OK  (raw/baseline/W0_authors_tests/20261027T024813-14)
- full: Ran 6 tests in 3.885s OK  (raw/full/W0_authors_tests/20261027T024850-14)
