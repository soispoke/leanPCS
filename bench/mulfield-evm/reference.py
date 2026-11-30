"""Reference MULFIELD (eip-draft-mulfield.md): multiplication in E = K[X]/(X^2 + YX + 1),
K = GF(2)[Y]/(Y^64 + Y^4 + Y^3 + Y + 1), an element a + bX encoded as a | (b << 64)."""

M64 = (1 << 64) - 1
M128 = (1 << 128) - 1
K_MODULUS = (1 << 64) | 0x1B


def clmul(a: int, b: int) -> int:
    r = 0
    while b:
        if b & 1:
            r ^= a
        a <<= 1
        b >>= 1
    return r


def reduce_k(p: int) -> int:
    for i in range(p.bit_length() - 1, 63, -1):
        if p >> i & 1:
            p ^= K_MODULUS << (i - 64)
    return p


def mul_k(a: int, b: int) -> int:
    return reduce_k(clmul(a, b))


def mul_e(x: int, y: int) -> int:
    a0, a1 = x & M64, x >> 64 & M64
    b0, b1 = y & M64, y >> 64 & M64
    t = mul_k(a1, b1)
    c0 = mul_k(a0, b0) ^ t
    c1 = mul_k(a0, b1) ^ mul_k(a1, b0) ^ mul_k(2, t)  # X^2 = YX + 1, and Y is 2
    return c0 | c1 << 64


def pow_e(x: int, n: int) -> int:
    r = 1
    while n:
        if n & 1:
            r = mul_e(r, x)
        x = mul_e(x, x)
        n >>= 1
    return r


# The EIP's test cases (eip-draft-mulfield.md, Test Cases): (a, b, MULFIELD(a, b)).
EIP_VECTORS = [
    (0, M128, 0),
    (1, 0x0123456789ABCDEFFEDCBA9876543210, 0x0123456789ABCDEFFEDCBA9876543210),
    (1 << 63, 2, 0x1B),
    (1 << 64, 1 << 64, (2 << 64) | 1),
    (1 << 64, (2 << 64) | 1, (5 << 64) | 2),
    (0xDEADBEEFCAFEBABE0123456789ABCDEF << 128 | 3, M128 << 128 | 5, 0xF),
    (0x0123456789ABCDEF1122334455667788, 0xFEDCBA98765432108877665544332211, 0x6BFE016ED9BC44D6F9B43E74DDD05CD0),
    (0x0123456789ABCDEF1122334455667788, 0x4E2D41E3694F04A51009195A7455A396, 1),
    (1 << 127, 1 << 127, 0x80000000000000AFC00000000000005A),  # from the leanPCS PR #6 review
]


def self_test() -> None:
    import secrets

    for a, b, c in EIP_VECTORS:
        assert mul_e(a, b) == c
    for _ in range(20):
        x, y, z = (secrets.randbits(128) for _ in range(3))
        assert mul_e(x, y) == mul_e(y, x)
        assert mul_e(mul_e(x, y), z) == mul_e(x, mul_e(y, z))
        assert mul_e(x, y ^ z) == mul_e(x, y) ^ mul_e(x, z)
        if x:
            assert pow_e(x, M128) == 1  # every nonzero element has order dividing 2^128 - 1: E is a field


if __name__ == "__main__":
    self_test()
    print("reference ok")
