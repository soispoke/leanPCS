// Naive baseline: bit-by-bit carry-less products, bit-by-bit reduction, schoolbook tower formula.

function clmul64(a, b) -> r {
    for { let i := 0 } lt(i, 64) { i := add(i, 1) } {
        if and(shr(i, b), 1) { r := xor(r, shl(i, a)) }
    }
}

// Reduce a product of degree < 127 modulo Y^64 + Y^4 + Y^3 + Y + 1.
function reduce64(p) -> r {
    for { let i := 126 } gt(i, 63) { i := sub(i, 1) } {
        if and(shr(i, p), 1) { p := xor(p, shl(sub(i, 64), 0x1000000000000001b)) }
    }
    r := p
}

function mulk(a, b) -> r {
    r := reduce64(clmul64(a, b))
}

// (a0 + a1 X)(b0 + b1 X) = (a0 b0 + a1 b1) + (a0 b1 + a1 b0 + Y a1 b1) X, since X^2 = YX + 1.
function mulfield(x, y) -> c {
    let m := 0xffffffffffffffff
    let a0 := and(x, m)
    let a1 := and(shr(64, x), m)
    let b0 := and(y, m)
    let b1 := and(shr(64, y), m)
    let t := mulk(a1, b1)
    let c0 := xor(mulk(a0, b0), t)
    let c1 := xor(xor(mulk(a0, b1), mulk(a1, b0)), mulk(2, t))
    c := or(c0, shl(64, c1))
}
