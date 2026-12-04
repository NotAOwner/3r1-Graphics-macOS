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

// WAVE_13_3_QUEUE

let producerSource = """
#include <metal_stdlib>
using namespace metal;

kernel void produce(
    device atomic_uint *counters [[buffer(0)]],
    device ulong *operations [[buffer(1)]],
    device uint *tickets [[buffer(2)]],
    constant uint &addresses [[buffer(3)]],
    constant uint &perAddress [[buffer(4)]],
    uint id [[thread_position_in_grid]]
) {
    if (id >= addresses * perAddress) return;

    uint address = id % addresses;

    uint ticket = atomic_fetch_add_explicit(
        counters + address,
        1u,
        memory_order_relaxed
    );

    if (ticket >= perAddress) return;

    uint slot = address * perAddress + ticket;

    operations[slot * 3] = 0;
    operations[slot * 3 + 1] = 1;
    operations[slot * 3 + 2] = 0;

    tickets[id] = slot;
}
"""

let producerLibrary = try gpu.makeLibrary(
    source: producerSource,
    options: nil
)

let producerPipeline = try gpu.makeComputePipelineState(
    function: producerLibrary.makeFunction(name: "produce")!
)

func queueTest(_ name: String,
               addresses: Int,
               perAddress: Int) {

    let total = addresses * perAddress

    let counters = buffer(
        [UInt32](repeating: 0, count: addresses)
    )

    let records = gpu.makeBuffer(
        length: total * 24,
        options: .storageModeShared
    )!

    let tickets = gpu.makeBuffer(
        length: total * 4,
        options: .storageModeShared
    )!

    memset(tickets.contents(), 0xFF, total * 4)

    var a = UInt32(addresses)
    var p = UInt32(perAddress)

    let producer = queue.makeCommandBuffer()!
    let enc = producer.makeComputeCommandEncoder()!

    enc.setComputePipelineState(producerPipeline)
    enc.setBuffer(counters, offset: 0, index: 0)
    enc.setBuffer(records, offset: 0, index: 1)
    enc.setBuffer(tickets, offset: 0, index: 2)
    enc.setBytes(&a, length: 4, index: 3)
    enc.setBytes(&p, length: 4, index: 4)

    enc.dispatchThreads(
        MTLSize(width: total, height: 1, depth: 1),
        threadsPerThreadgroup:
            MTLSize(width: 32, height: 1, depth: 1)
    )

    enc.endEncoding()
    producer.commit()
    producer.waitUntilCompleted()

    precondition(producer.status == .completed)

    let counterValues = counters.contents()
        .bindMemory(to: UInt32.self, capacity: addresses)

    for i in 0..<addresses {
        precondition(counterValues[i] == p)
    }

    let ticketValues = tickets.contents()
        .bindMemory(to: UInt32.self, capacity: total)

    var seen = [Bool](repeating: false, count: total)

    for i in 0..<total {
        let slot = Int(ticketValues[i])
        precondition(slot < total)
        precondition(!seen[slot])
        precondition(slot / perAddress == i % addresses)
        seen[slot] = true
    }

    let start: UInt64 = 0xFFFFFFFF

    let input = buffer(
        [UInt64](repeating: start, count: addresses)
    )

    let offsets = buffer(
        (0...addresses).map {
            UInt32($0 * perAddress)
        }
    )

    let previous = gpu.makeBuffer(
        length: total * 8,
        options: .storageModeShared
    )!

    let results = gpu.makeBuffer(
        length: addresses * 8,
        options: .storageModeShared
    )!

    let consumer = queue.makeCommandBuffer()!
    let consume = consumer.makeComputeCommandEncoder()!

    consume.setComputePipelineState(pipeline)
    consume.setBuffer(input, offset: 0, index: 0)
    consume.setBuffer(offsets, offset: 0, index: 1)
    consume.setBuffer(records, offset: 0, index: 2)
    consume.setBuffer(previous, offset: 0, index: 3)
    consume.setBuffer(results, offset: 0, index: 4)
    consume.setBytes(&a, length: 4, index: 5)

    consume.dispatchThreads(
        MTLSize(width: addresses, height: 1, depth: 1),
        threadsPerThreadgroup:
            MTLSize(width: 32, height: 1, depth: 1)
    )

    consume.endEncoding()
    consumer.commit()
    consumer.waitUntilCompleted()

    precondition(consumer.status == .completed)

    let old = previous.contents()
        .bindMemory(to: UInt64.self, capacity: total)

    let final = results.contents()
        .bindMemory(to: UInt64.self, capacity: addresses)

    for i in 0..<total {
        precondition(
            old[i] == start + UInt64(i % perAddress)
        )
    }

    for i in 0..<addresses {
        precondition(
            final[i] == start + UInt64(perAddress)
        )
    }

    let producerMs = (
        producer.gpuEndTime - producer.gpuStartTime
    ) * 1000

    let consumerMs = (
        consumer.gpuEndTime - consumer.gpuStartTime
    ) * 1000

    print(name, "PASS")
    print("Operations:", total)
    print("Producer GPU ms:", producerMs)
    print("Consumer GPU ms:", consumerMs)
}

print("===== WAVE 13.3 GPU QUEUE =====")

queueTest("SAME_ADDRESS_CONTENTION",
          addresses: 1,
          perAddress: 65536)

queueTest("MULTI_ADDRESS_CONTENTION",
          addresses: 1024,
          perAddress: 1024)

print("===== WAVE 13.3 VALIDATION PASS =====")
