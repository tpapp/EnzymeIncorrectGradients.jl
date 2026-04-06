This is a self-contained example of a correctness bug in Enzymem, reported as https://github.com/EnzymeAD/Enzyme.jl/issues/3035.

Run the script, failures should be zero. It tests gradients against FiniteDifferences.jl, replace with ForwardDiff.jl if desired.

On Julia v1.12.5, **fails** at Enzyme version 0.13.138.

On Julia v1.11.9, **works** up to 0.13.111, **breaks** at 0.13.112.

The incorrectness is not deterministic (see the `failures` results, which details the positions and the differences).
