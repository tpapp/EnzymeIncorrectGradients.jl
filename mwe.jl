#####
##### move this to integration tests eventually
#####
ENV["JULIA_DEBUG"] = "Enzyme"
using TransformVariables, Enzyme, FiniteDifferences, StaticArrays
import TransformVariables as TV

"sum elements recursively, to test AD."
rsum(x::Real) = x
rsum(x::AbstractArray) = sum(rsum, x)
rsum(x::Union{Tuple,NamedTuple}) = sum(rsum, x)

"a callable that sums after transforming"
struct SumTransformation{T}
    transformation::T
end
function (s::SumTransformation)(x)
    rsum(transform(s.transformation, x))
end

s = SumTransformation(as((a = as(SVector{3}),
                          b = as(SMatrix{3,3}, asℝ₊),
                          c = corr_cholesky_factor(SMatrix{7,7}))))

z = [0.8899605146617445, 1.8417927267554646, 1.3260765844668219, 0.11931096125177958, -0.3969247771209732, -1.110574759491394,
     1.1013581814207432, 0.023716879913391956, -0.8998151940888526, -0.640201478655327, -0.9582440618407043, 0.612075959782626,
     -0.56407894798603, -1.9693898113653414, 1.3112835462720274, -0.5045369327893153, -1.0743325996383517, -0.38403451362759816,
     -0.012174734505502396, 1.0288860233013364, 0.2982703372159993, 1.9301228023825352, -0.42984969227956954, 0.6207124102349515,
     -0.10864457974743957, -0.9555146998279105, -0.2387326410291719, -0.784791900364525, 0.23924382008311987, -1.2235367549033893,
     1.0108405725540093, -0.1662047823661353, -0.028385872675520857]

dF = grad(central_fdm(5, 1), s, z)[1]
global bad_count = 0
for _ in 1:1000
    dE = Enzyme.gradient(Reverse, s, z)[1]
    global Δrel = @.( abs(dF - dE) / max(abs(dF), abs(dE), 1))
    global bad_ix = findall(Δrel .≥ 0.1)
    global bad_count += !isempty(bad_ix)
end
@show bad_count
@show bad_ix
@show Δrel[bad_ix]
