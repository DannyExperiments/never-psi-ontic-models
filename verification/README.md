# Exact arithmetic replay

Run `python3 verification/src/check_allocation.py` from the repository root. It uses only the Python standard library. With a fixed seed it checks 600 qutrit projective measurements, including every two-block coarsening and the trivial measurement. Exact fractions verify normalizations, positivity, residual masses, and the telescoping identity for 4,800 allocations. These checks corroborate the analytic theorem.
