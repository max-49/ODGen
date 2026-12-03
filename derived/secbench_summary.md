# SecBench.js: baseline (c5157ee) vs fix (badd818, mode full)

One run per package per config per seed; same PYTHONHASHSEED for both configs; ODGen --timeout 60, wall cap 75 s; flags --nodejs -a -q.
All SecBench.js entries are labelled vulnerable by the benchmark (each has an exploit); exploits were not re-executed here.

## seed0 · code-injection: 40 packages analysed

| | baseline | fix |
|---|---|---|
| detected (of 40) | 14 | 14 |
| timeouts (ODGen or wall cap) | 15 | 15 |
| errors / exceptions | 1 | 1 |
| mean wall s (both ok, n=24) | 3.36 | 3.36 |
| median wall s | 0.67 | 0.67 |
| mean peak RSS MB | 98.4 | 97.8 |

- verdict differs: 0 
- status differs: 0 
- graph size differs (both ok): 0 
- AWAIT-SYNC decisions logged (fix): 0 

## seed0 · command-injection: 96 packages analysed

| | baseline | fix |
|---|---|---|
| detected (of 96) | 72 | 73 |
| timeouts (ODGen or wall cap) | 3 | 4 |
| errors / exceptions | 5 | 4 |
| mean wall s (both ok, n=88) | 0.88 | 0.86 |
| median wall s | 0.41 | 0.37 |
| mean peak RSS MB | 97.2 | 97.4 |

- verdict differs: 1 @thi.ng+egf@0.3.0 (NOT_DETECTED->DETECTED)
- status differs: 1 @thi.ng+egf@0.3.0 (error_rc137->timeout)
- graph size differs (both ok): 2 async-git@1.13.1 (8794->8545), kill-port-process@0.0.1 (6684->6480)
- AWAIT-SYNC decisions logged (fix): 2 async-git@1.13.1 [B2_nonpromise:13], kill-port-process@0.0.1 [B2_nonpromise:9]

Interrupted runs kept (no meta.txt, redone): 2
