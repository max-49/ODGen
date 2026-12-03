# Data-flow edges into the sink statement (from main.log, first run per config)

## P1 (P1_await_async_helper.js, sink on line 6)
```
[baseline] verdict=NOT_DETECTED  raw/baseline/P1/20261027T025208-405/
    OBJ REACHES 68 -> 112 (Line 6 -> Line 6), by OBJ 1717
[settled_only] verdict=NOT_DETECTED  raw/settled_only/P1/20261027T025711-397/
    AWAIT-SYNC mode=settled_only ast=61 line=5 obj=1673 branch=B3_b2_disabled
    OBJ REACHES 68 -> 112 (Line 6 -> Line 6), by OBJ 1717
[nonpromise_only] verdict=DETECTED  raw/nonpromise_only/P1/20261027T025752-6372/
    AWAIT-SYNC mode=nonpromise_only ast=61 line=5 obj=1673 branch=B2_nonpromise
    OBJ REACHES 42 -> 68 (Line 4 -> Line 6), by OBJ 1669
    OBJ REACHES 42 -> 68 (Line 4 -> Line 6), by OBJ 1673
    OBJ REACHES 68 -> 112 (Line 6 -> Line 6), by OBJ 1704
[full] verdict=DETECTED  raw/full/P1/20261027T025248-6425/
    AWAIT-SYNC mode=full ast=61 line=5 obj=1673 branch=B2_nonpromise
    OBJ REACHES 42 -> 68 (Line 4 -> Line 6), by OBJ 1673
    OBJ REACHES 42 -> 68 (Line 4 -> Line 6), by OBJ 1669
    OBJ REACHES 68 -> 112 (Line 6 -> Line 6), by OBJ 1704
```

## C1 (C1_no_await_sync_helper.js, sink on line 6)
```
[baseline] verdict=DETECTED  raw/baseline/C1/20261027T025210-655/
    OBJ REACHES 42 -> 67 (Line 4 -> Line 6), by OBJ 1668
    OBJ REACHES 42 -> 67 (Line 4 -> Line 6), by OBJ 1672
    OBJ REACHES 67 -> 111 (Line 6 -> Line 6), by OBJ 1703
[settled_only] verdict=DETECTED  raw/settled_only/C1/20261027T025712-644/
    OBJ REACHES 42 -> 67 (Line 4 -> Line 6), by OBJ 1672
    OBJ REACHES 42 -> 67 (Line 4 -> Line 6), by OBJ 1668
    OBJ REACHES 67 -> 111 (Line 6 -> Line 6), by OBJ 1703
[nonpromise_only] verdict=DETECTED  raw/nonpromise_only/C1/20261027T025753-6622/
    OBJ REACHES 42 -> 67 (Line 4 -> Line 6), by OBJ 1672
    OBJ REACHES 42 -> 67 (Line 4 -> Line 6), by OBJ 1668
    OBJ REACHES 67 -> 111 (Line 6 -> Line 6), by OBJ 1703
[full] verdict=DETECTED  raw/full/C1/20261027T025249-6675/
    OBJ REACHES 42 -> 67 (Line 4 -> Line 6), by OBJ 1672
    OBJ REACHES 42 -> 67 (Line 4 -> Line 6), by OBJ 1668
    OBJ REACHES 67 -> 111 (Line 6 -> Line 6), by OBJ 1703
```

## r4_await_inline (r4_await_inline.js, sink on line 4)
```
[baseline] verdict=DETECTED  raw/baseline/r4_await_inline/20261027T025220-1245/
    OBJ REACHES 42 -> 58 (Line 3 -> Line 4), by OBJ 1664
    OBJ REACHES 42 -> 58 (Line 3 -> Line 4), by OBJ 1668
[settled_only] verdict=DETECTED  raw/settled_only/r4_await_inline/20261027T025723-1228/
    AWAIT-SYNC mode=settled_only ast=65 line=4 obj=1668 branch=B3_b2_disabled
    OBJ REACHES 42 -> 58 (Line 3 -> Line 4), by OBJ 1664
    OBJ REACHES 42 -> 58 (Line 3 -> Line 4), by OBJ 1668
    OBJ REACHES 42 -> 58 (Line 3 -> Line 4), by OBJ 1664
    OBJ REACHES 42 -> 58 (Line 3 -> Line 4), by OBJ 1668
[nonpromise_only] verdict=DETECTED  raw/nonpromise_only/r4_await_inline/20261027T025803-7206/
    AWAIT-SYNC mode=nonpromise_only ast=65 line=4 obj=1668 branch=B2_nonpromise
    OBJ REACHES 42 -> 58 (Line 3 -> Line 4), by OBJ 1664
    OBJ REACHES 42 -> 58 (Line 3 -> Line 4), by OBJ 1668
    OBJ REACHES 42 -> 58 (Line 3 -> Line 4), by OBJ 1664
    OBJ REACHES 42 -> 58 (Line 3 -> Line 4), by OBJ 1668
[full] verdict=DETECTED  raw/full/r4_await_inline/20261027T025259-7259/
    AWAIT-SYNC mode=full ast=65 line=4 obj=1668 branch=B2_nonpromise
    OBJ REACHES 42 -> 58 (Line 3 -> Line 4), by OBJ 1664
    OBJ REACHES 42 -> 58 (Line 3 -> Line 4), by OBJ 1668
    OBJ REACHES 42 -> 58 (Line 3 -> Line 4), by OBJ 1664
    OBJ REACHES 42 -> 58 (Line 3 -> Line 4), by OBJ 1668
```

## r5_new_promise (r5_new_promise.js, sink on line 4)
```
[baseline] verdict=NOT_DETECTED  raw/baseline/r5_new_promise/20261027T025221-1498/
[settled_only] verdict=DETECTED  raw/settled_only/r5_new_promise/20261027T025724-1478/
    AWAIT-SYNC mode=settled_only ast=45 line=3 obj=1680 branch=B1_settled
    OBJ REACHES 26 -> 70 (Line 2 -> Line 4), by OBJ 1659
    OBJ REACHES 26 -> 70 (Line 2 -> Line 4), by OBJ 1655
[nonpromise_only] verdict=NOT_DETECTED  raw/nonpromise_only/r5_new_promise/20261027T025804-7456/
    AWAIT-SYNC mode=nonpromise_only ast=45 line=3 obj=1680 branch=B3_b1_disabled
[full] verdict=DETECTED  raw/full/r5_new_promise/20261027T025301-7509/
    AWAIT-SYNC mode=full ast=45 line=3 obj=1680 branch=B1_settled
    OBJ REACHES 26 -> 70 (Line 2 -> Line 4), by OBJ 1655
    OBJ REACHES 26 -> 70 (Line 2 -> Line 4), by OBJ 1659
```

## N2_then_chain (N2_await_then_chain.js, sink on line 5)
```
[baseline] verdict=NOT_DETECTED  raw/baseline/N2_then_chain/20261027T025232-3793/
[settled_only] verdict=NOT_DETECTED  raw/settled_only/N2_then_chain/20261027T025735-3752/
    AWAIT-SYNC mode=settled_only ast=45 line=4 obj=1686 branch=B3_pending
[nonpromise_only] verdict=NOT_DETECTED  raw/nonpromise_only/N2_then_chain/20261027T025815-9700/
    AWAIT-SYNC mode=nonpromise_only ast=45 line=4 obj=1686 branch=B3_b1_disabled
[full] verdict=NOT_DETECTED  raw/full/N2_then_chain/20261027T025311-9759/
    AWAIT-SYNC mode=full ast=45 line=4 obj=1686 branch=B3_pending
```

## N2s_then_chain_safe (N2s_then_chain_safe.js, sink on line 5)
```
[baseline] verdict=NOT_DETECTED  raw/baseline/N2s_then_chain_safe/20261027T025241-5796/
[settled_only] verdict=NOT_DETECTED  raw/settled_only/N2s_then_chain_safe/20261027T025745-5731/
    AWAIT-SYNC mode=settled_only ast=45 line=4 obj=1685 branch=B3_pending
[nonpromise_only] verdict=NOT_DETECTED  raw/nonpromise_only/N2s_then_chain_safe/20261027T025825-11688/
    AWAIT-SYNC mode=nonpromise_only ast=45 line=4 obj=1685 branch=B3_b1_disabled
[full] verdict=NOT_DETECTED  raw/full/N2s_then_chain_safe/20261027T025321-11747/
    AWAIT-SYNC mode=full ast=45 line=4 obj=1685 branch=B3_pending
```

