# Contributing

This repository is a machine-checked formalization, so the first rule is that
every change must keep the build green and the audit clean.

## Before you open a pull request

```bash
./scripts/verify.sh
```

The script builds all modules, rejects `sorry`/`admit` and user-declared
axioms, and regenerates `docs/audit.txt`.  A pull request is ready when:

1. `lake build` succeeds with the pinned toolchain in `lean-toolchain`;
2. `./scripts/verify.sh` exits with status 0;
3. new theorems have docstrings and are added to `TwoPlusTwo/Audit.lean` when
   they are part of the public story;
4. the README and thesis remain accurate if the theorem index changes.

## Style

- Follow the existing chapter layout: `Peano/`, `Logic/`, `Church/`, `Binary/`,
  `Algebra/`, `SetModel/`.
- Prefer explicit theorem names (`add_assoc`, `val_add`, `mem_V_iff`) over
  anonymous examples.
- Keep proofs readable: state the central invariant before the induction and
  use `have` steps for the interesting arithmetic.
- Do not introduce Mathlib or any external dependency without discussion.  The
  self-contained kernel-only build is a feature of the project.

## Placeholders

`sorry`, `admit`, and `axiom` declarations are rejected by CI and by
`scripts/verify.sh`.  If a proof is incomplete, open a draft pull request and
describe the remaining goal instead of committing a placeholder.

## Commit messages

Use short imperative subjects, for example:

```text
prove ripple-carry adder correctness
add von Neumann set model
generate thesis PDF
```

## License

By contributing you agree that your contribution is released under the MIT
License.
