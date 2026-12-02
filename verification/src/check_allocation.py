"""Exact arithmetic checks for the shared-edge probability allocation."""
from fractions import Fraction
from random import Random


def pure_ray(t):
    return ((1 - t*t) / (1 + t*t), 2*t / (1 + t*t), Fraction(0))


def born(t, axis):
    """Born probabilities for a rational Householder measurement basis."""
    ray = pure_ray(t)
    scale = 2 * sum(a * v for a, v in zip(axis, ray)) / sum(a * a for a in axis)
    return tuple((v - scale * a)**2 for v, a in zip(ray, axis))


def allocate(residual, child, weight):
    common = tuple(min(a, b) for a, b in zip(residual, child))
    capacity = sum(common)
    assert capacity >= weight > 0
    return tuple(weight * a / capacity for a in common)


def check_measurement(probabilities):
    root, *children = probabilities
    residual = root
    contributions = []
    for n, child in enumerate(children, 1):
        weight = Fraction(1, 2**n)
        allocation = allocate(residual, child, weight)
        response = tuple(a / weight for a in allocation)
        assert sum(response) == 1 and min(response) >= 0
        residual = tuple(a - b for a, b in zip(residual, allocation))
        assert sum(residual) == weight and min(residual) >= 0
        child_residual = tuple(a - b for a, b in zip(child, allocation))
        assert sum(child_residual) == 1 - weight and min(child_residual) >= 0
        contributions.append(allocation)
    assert tuple(map(sum, zip(*contributions, residual))) == root


def main():
    rng = Random(309)
    parameters = [Fraction(0)] + [Fraction(1, 2**(n + 3)) for n in range(1, 9)]
    groupings = [((0,), (1,), (2,)), ((0, 1), (2,)), ((0, 2), (1,)),
                 ((0,), (1, 2)), ((0, 1, 2),)]
    count = 0
    for _ in range(120):
        axis = tuple(Fraction(rng.randint(lo, 15)) for lo in (1, -15, -15))
        for groups in groupings:
            probabilities = [
                tuple(sum(p[i] for i in group) for group in groups)
                for p in (born(t, axis) for t in parameters)
            ]
            check_measurement(probabilities)
            count += 1
    print(f'Exact arithmetic passed: {count} qutrit projective measurements, '
          f'{count * (len(parameters) - 1)} shared-edge allocations.')


if __name__ == '__main__':
    main()
