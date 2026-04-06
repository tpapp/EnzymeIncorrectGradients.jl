#####
##### move this to integration tests eventually
#####

using TransformVariables, Enzyme, FiniteDifferences, StaticArrays

"sum elements recursively, to test AD."
rsum(x::Real) = x
rsum(x::AbstractArray) = sum(rsum, x)
rsum(x::Union{Tuple,NamedTuple}) = sum(rsum, x)

"a callable that sums after transforming"
struct SumTransformation{T}
    transformation::T
end
(s::SumTransformation)(x) = rsum(transform(s.transformation, x))

function stresstest_gradient(s, K = 100; fdm = central_fdm(5, 1))
    N = dimension(s.transformation)
    failures = []
    for _ in 1:K
        z = randn(N)
        # note: ForwardDiff.gradient(s, z) also works
        dA = grad(fdm, s, z)[1]
        dB = Enzyme.gradient(Reverse, s, z)[1]
        Δrel = @.( abs(dA - dB) / max(abs(dA), abs(dB), 1))
        bad = findall(Δrel .≥ 0.1)
        if !isempty(bad)
            push!(failures, (; bad, Δrel_bad = Δrel[bad], dA_bad = dA[bad], dB_bad = dB[bad]))
        end
    end
    failures
end

s = SumTransformation(as((a = as(SVector{3}),
                          b = as(SMatrix{3,3}, asℝ₊),
                          c = corr_cholesky_factor(SMatrix{7,7}))))
failures = stresstest_gradient(s)
@show length(failures)
