# MULFIELD in plain EVM

What a $\mathrm{GF}(2^{128})$ multiplication costs without [`MULFIELD`](../../eip-draft-mulfield.md) (10 gas): the same
product, in the same encoding, written in Yul and measured on Osaka.

- `candidate.yul` defines `function mulfield(a, b) -> c`, plus any helpers. Like `MULFIELD`, it must ignore the top
  128 bits of each input and return a product whose top 128 bits are zero.
- `reference.py` is the product as the EIP defines it, checked against the EIP's test cases and the field axioms.
- `./check.py [candidate.yul]` (Python 3.9+, Foundry) checks the candidate on the EIP's cases, structured operands
  (limb edges, masks, squares) and fresh random pairs (half with dirty top bits), then reports the gas of one internal
  call: `gas_max`, the maximum over these pairs, is the number that counts. It prints one JSON line and exits 0 only on
  a pass. `--seed` fixes the pairs, to compare candidates on the same ones.

The candidate may only define functions (no code outside the measured call) and may not use `return`, `revert`,
`stop`, `invalid`, `gas`, calls, creates, storage, transient storage, logs or other accounts' code. The measured call
runs in a fresh frame in which Solidity has already expanded memory to 96 bytes; any memory beyond that pays its
expansion. Measured with Foundry 1.7.1, solc 0.8.31, optimizer on (200 runs), Osaka rules.

## Results

| Implementation | Gas per multiplication |
|---|---|
| `MULFIELD` | 10 |
| `best.yul`: carry-less products by integer `MUL` on bit classes, two 128-bit lanes per word | 997 |
| `candidate.yul`: naive bit loops | 58,353 |

`best.yul` costs the same on every input (min = median = max over 20,130 pairs). It came out of an optimization loop
(several models, each change judged by `check.py`), which plateaued around 1,000 gas.
