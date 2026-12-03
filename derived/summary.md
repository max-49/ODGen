# Outcome counts per configuration

Denominators: 19 vulnerable-labelled and 4 safe-labelled case rows (cases/cases.csv; one collapsed verdict per case row).

| config | TP | FN | FP | TN | other (timeout/exception/mixed) |
|---|---|---|---|---|---|
| baseline | 7/19 | 12/19 | 1/4 | 3/4 | 0 |
| off | 7/19 | 12/19 | 1/4 | 3/4 | 0 |
| settled_only | 9/19 | 10/19 | 1/4 | 3/4 | 0 |
| nonpromise_only | 12/19 | 7/19 | 1/4 | 3/4 | 0 |
| full | 14/19 | 5/19 | 1/4 | 3/4 | 0 |

## Authors' regression tests (odgen_test.py) per configuration

- baseline: Ran 6 tests in 3.948s OK  (raw/baseline/W0_authors_tests/20261027T025203-12)
- off: Ran 6 tests in 3.869s OK  (raw/off/W0_authors_tests/20261027T025624-8)
- settled_only: Ran 6 tests in 3.801s OK  (raw/settled_only/W0_authors_tests/20261027T025706-8)
- nonpromise_only: Ran 6 tests in 4.057s OK  (raw/nonpromise_only/W0_authors_tests/20261027T025746-5983)
- full: Ran 6 tests in 3.989s OK  (raw/full/W0_authors_tests/20261027T025242-12)
