# Reproduce the checks

From the repository root, using existing dependencies:

```sh
python3 scripts/verify_repository.py
python3 verification/src/check_allocation.py
(cd formalization && ./verify.sh)
```

Rebuild the paper using [paper/BUILD.md](paper/BUILD.md). Open [visualization/index.html](visualization/index.html) in a browser to explore the proof locally. The checks cover artifact integrity, arithmetic examples, and [the scope listed for Lean](formalization/README.md). The manuscript contains the full analytic argument.
