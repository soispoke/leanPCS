// Carry-less products by integer MUL on bit classes (index mod 4), two 128-bit lanes per word.
// Expressions are right-nested chains: Yul evaluates the last argument first, so this keeps one partial pending.
function mulfield(input, y) -> c {
    let packed := or(shl(64, input), and(input, 0xffffffffffffffffffffffffffffffff))
    // classes of [a0 | a1] without the top nibble of each lane (15 bits each), and S = the top nibbles
    let A1 := and(packed, 0x22222222222222200000000000000000222222222222222)
    let A2 := and(packed, 0x44444444444444400000000000000000444444444444444)
    let A3 := and(packed, 0x88888888888888800000000000000000888888888888888)
    let S := and(packed, 0xf0000000000000000000000000000000f000000000000000)
    let x := and(packed, 0x11111111111111100000000000000000111111111111111)
    // c = V = [a0 b1 | a1 b1]
    {
        let b := shr(64, y)
        let b0 := and(b, 0x1111111111111111)
        let b1 := and(b, 0x2222222222222222)
        let b2 := and(b, 0x4444444444444444)
        let b3 := and(b, 0x8888888888888888)
        c := xor(and(0x8888888888888888888888888888888888888888888888888888888888888888, xor(mul(x, b3), xor(mul(A1, b2), xor(mul(A2, b1), mul(A3, b0))))),
             xor(and(0x4444444444444444444444444444444444444444444444444444444444444444, xor(mul(x, b2), xor(mul(A1, b1), xor(mul(A2, b0), mul(A3, b3))))),
             xor(and(0x2222222222222222222222222222222222222222222222222222222222222222, xor(mul(x, b1), xor(mul(A1, b0), xor(mul(A2, b3), mul(A3, b2))))),
             xor(and(0x1111111111111111111111111111111111111111111111111111111111111111, xor(mul(x, b0), xor(mul(A1, b3), xor(mul(A2, b2), mul(A3, b1))))),
                 xor(mul(S, b0), xor(mul(S, b1), xor(mul(S, b2), mul(S, b3))))))))
    }
    // c = U ^ swap(V) ^ (Y a1 b1 in lane 1), U = [a0 b0 | a1 b0]; h ^ (h << 129) = h * (1 + 2^129) (disjoint bits)
    {
        let b0 := and(y, 0x1111111111111111)
        let b1 := and(y, 0x2222222222222222)
        let b2 := and(y, 0x4444444444444444)
        let b3 := and(y, 0x8888888888888888)
        c := xor(and(0x8888888888888888888888888888888888888888888888888888888888888888, xor(mul(x, b3), xor(mul(A1, b2), xor(mul(A2, b1), mul(A3, b0))))),
             xor(and(0x4444444444444444444444444444444444444444444444444444444444444444, xor(mul(x, b2), xor(mul(A1, b1), xor(mul(A2, b0), mul(A3, b3))))),
             xor(and(0x2222222222222222222222222222222222222222222222222222222222222222, xor(mul(x, b1), xor(mul(A1, b0), xor(mul(A2, b3), mul(A3, b2))))),
             xor(and(0x1111111111111111111111111111111111111111111111111111111111111111, xor(mul(x, b0), xor(mul(A1, b3), xor(mul(A2, b2), mul(A3, b1))))),
             xor(mul(S, b0), xor(mul(S, b1), xor(mul(S, b2), xor(mul(S, b3),
             xor(shl(128, c), mul(shr(128, c), 0x200000000000000000000000000000001))))))))))
    }
    let H := and(shr(64, c), 0xffffffffffffffff0000000000000000ffffffffffffffff)
    let g := xor(H, and(shr(60, xor(xor(H, shr(1, H)), shr(3, H))), 0xf0000000000000000000000000000000f))
    let u := xor(g, shl(1, g))
    c := shr(128, mul(and(xor(c, xor(u, shl(3, u))), 0xffffffffffffffff0000000000000000ffffffffffffffff), 0x100000000000000010000000000000000))
}
