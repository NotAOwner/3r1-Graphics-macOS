import Foundation
import Metal

guard let gpu = MTLCreateSystemDefaultDevice(),
      let queue = gpu.makeCommandQueue()
else {
    fatalError("Metal unavailable")
}

print("===== WAVE 13.2 UINT64 ENGINE =====")
print("GPU:", gpu.name)

let source = """
#include <metal_stdlib>
using namespace metal;

kernel void compat64(
    device const ulong *initial [[buffer(0)]],
    device const uint *offsets [[buffer(1)]],
    device const ulong *ops [[buffer(2)]],
    device ulong *previous [[buffer(3)]],
    device ulong *result [[buffer(4)]],
    constant uint &count [[buffer(5)]],
    uint id [[thread_position_in_grid]]
) {
    if (id >= count) return;

    ulong v = initial[id];
    const ulong sign = 0x8000000000000000ul;

    for (uint i = offsets[id];
         i < offsets[id + 1]; ++i) {

        ulong code = ops[i * 3];
        ulong x = ops[i * 3 + 1];
        ulong cmp = ops[i * 3 + 2];

        previous[i] = v;

        switch (code) {
            case 0: v += x; break;
            case 1: v -= x; break;
            case 2: v &= x; break;
            case 3: v |= x; break;
            case 4: v ^= x; break;

            case 5:
                if ((x ^ sign) < (v ^ sign)) v = x;
                break;

            case 6:
                if ((x ^ sign) > (v ^ sign)) v = x;
                break;

            case 7: v = min(v, x); break;
            case 8: v = max(v, x); break;
            case 9: v = x; break;

            case 10:
                if (v == cmp) v = x;
                break;
        }
    }

    result[id] = v;
}
"""

let library = try gpu.makeLibrary(
    source: source, options: nil
)

let pipeline = try gpu.makeComputePipelineState(
    function: library.makeFunction(name: "compat64")!
)

func reference(
    _ v: UInt64,
    _ code: UInt64,
    _ x: UInt64,
    _ cmp: UInt64
) -> UInt64 {
    switch code {
    case 0: return v &+ x
    case 1: return v &- x
    case 2: return v & x
    case 3: return v | x
    case 4: return v ^ x

    case 5:
        return Int64(bitPattern: x)
             < Int64(bitPattern: v) ? x : v

    case 6:
        return Int64(bitPattern: x)
             > Int64(bitPattern: v) ? x : v

    case 7: return min(v, x)
    case 8: return max(v, x)
    case 9: return x
    case 10: return v == cmp ? x : v

    default: fatalError("Invalid operation")
    }
}

func buffer<T>(_ values: [T]) -> MTLBuffer {
    values.withUnsafeBytes {
        gpu.makeBuffer(
            bytes: $0.baseAddress!,
            length: $0.count,
            options: .storageModeShared
        )!
    }
}

func run(
    _ name: String,
    initial: [UInt64],
    groups: [[UInt64]]
) {
    precondition(initial.count == groups.count)
    precondition(!initial.isEmpty)

    var offsets: [UInt32] = [0]
    var operations: [UInt64] = []
    var expectedOld: [UInt64] = []
    var expectedFinal: [UInt64] = []

    for k in initial.indices {
        var v = initial[k]
        let group = groups[k]

        precondition(group.count % 3 == 0)

        for i in stride(
            from: 0, to: group.count, by: 3
        ) {
            expectedOld.append(v)

            v = reference(
                v, group[i],
                group[i + 1], group[i + 2]
            )
        }

        operations += group
        offsets.append(UInt32(operations.count / 3))
        expectedFinal.append(v)
    }

    let total = operations.count / 3

    let old = gpu.makeBuffer(
        length: total * 8,
        options: .storageModeShared
    )!

    let final = gpu.makeBuffer(
        length: initial.count * 8,
        options: .storageModeShared
    )!

    var count = UInt32(initial.count)

    let cmd = queue.makeCommandBuffer()!
    let enc = cmd.makeComputeCommandEncoder()!

    enc.setComputePipelineState(pipeline)
    enc.setBuffer(buffer(initial), offset: 0, index: 0)
    enc.setBuffer(buffer(offsets), offset: 0, index: 1)
    enc.setBuffer(buffer(operations), offset: 0, index: 2)
    enc.setBuffer(old, offset: 0, index: 3)
    enc.setBuffer(final, offset: 0, index: 4)
    enc.setBytes(&count, length: 4, index: 5)

    enc.dispatchThreads(
        MTLSize(width: initial.count,
                height: 1, depth: 1),
        threadsPerThreadgroup:
            MTLSize(width: 32, height: 1, depth: 1)
    )

    enc.endEncoding()
    cmd.commit()
    cmd.waitUntilCompleted()

    precondition(cmd.status == .completed)

    let oldValues = old.contents()
        .bindMemory(to: UInt64.self, capacity: total)

    let finalValues = final.contents()
        .bindMemory(to: UInt64.self,
                    capacity: initial.count)

    for i in expectedOld.indices {
        precondition(
            oldValues[i] == expectedOld[i],
            "Previous value mismatch"
        )
    }

    for i in expectedFinal.indices {
        precondition(
            finalValues[i] == expectedFinal[i],
            "Final value mismatch"
        )
    }

    print(name, "PASS",
          "addresses=\(initial.count)",
          "operations=\(total)")
}

run("ADD_CARRY",
    initial: [0xFFFFFFFF],
    groups: [[0, 1, 0]])

run("OVERFLOW",
    initial: [UInt64.max],
    groups: [[0, 1, 0]])

run("SUB_BORROW",
    initial: [0x100000000],
    groups: [[1, 1, 0]])

run("CAS_SUCCESS_FAILURE",
    initial: [42],
    groups: [[10, 99, 42, 10, 7, 42]])

run("SIGNED_MIN_MAX",
    initial: [UInt64.max],
    groups: [[5, 0x8000000000000000, 0,
              6, 0x7FFFFFFFFFFFFFFF, 0]])

run("BITWISE_SWAP",
    initial: [0xFFFFFFFF00000000],
    groups: [[2, UInt64.max, 0,
              3, 0xFFFF, 0,
              4, 0x1234, 0,
              9, 0x123456789ABCDEF0, 0]])

var seed: UInt64 = 123456789

func next() -> UInt64 {
    seed ^= seed << 13
    seed ^= seed >> 7
    seed ^= seed << 17
    return seed
}

var initial: [UInt64] = []
var groups: [[UInt64]] = []

for _ in 0..<4096 {
    initial.append(next())

    var ops: [UInt64] = []

    for _ in 0..<256 {
        ops += [next() % 11, next(), next()]
    }

    groups.append(ops)
}

run("PARALLEL_MIXED",
    initial: initial,
    groups: groups)

print("===== WAVE 13.2 VALIDATION PASS =====")
