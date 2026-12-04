mod dirty_jobs;

use dirty_jobs::DirtyJobs;
use std::hint::black_box;
use std::time::Instant;

const PAGE: usize = 64 * 1024;
const LIMIT: usize = 8 * PAGE;
const PART: usize = 4096;
const SAMPLES: usize = 3001;
type Range = (usize, usize);

// Wave 14.1's two-stage planner, frozen for the equivalence and timing oracle.
fn reference(taken: &[(usize, usize)]) -> Vec<Vec<Range>> {
    let mut merged: Vec<Range> = Vec::with_capacity(taken.len());
    for &(from, to) in taken {
        if let Some(last) = merged.last_mut()
            && last.1 == from
        {
            last.1 = to;
        } else {
            merged.push((from, to));
        }
    }
    let mut jobs = Vec::new();
    let mut job = Vec::new();
    let mut used = 0usize;
    for (from, to) in merged {
        let mut at = from;
        while at < to {
            let available = (LIMIT.saturating_sub(used) & !(PAGE - 1)).max(PAGE);
            let end = (at + available).min(to);
            job.push((at, end));
            used += end - at;
            at = end;
            if used >= LIMIT {
                jobs.push(std::mem::take(&mut job));
                used = 0;
            }
        }
    }
    if !job.is_empty() {
        jobs.push(job);
    }
    jobs
}

fn verify(taken: &[Range]) {
    let expected = reference(taken);
    let actual = DirtyJobs::new(taken, PAGE, LIMIT);
    assert_eq!(expected.len(), actual.len());
    let mut input = taken.iter();
    let mut current = input.next().copied();
    for (n, expected_job) in expected.iter().enumerate() {
        let ranges = actual.get(n);
        assert_eq!(expected_job, ranges);
        for &(from, to) in ranges {
            let (left, right) = current.expect("job covers an unexpected span");
            assert_eq!(from, left);
            assert!(from < to && to <= right);
            current = if to == right { input.next().copied() } else { Some((to, right)) };
        }
    }
    assert!(current.is_none(), "dirty range was lost");
}

fn churn(mut seed: u64) -> Vec<Range> {
    let mut dirty: Vec<Range> = Vec::new();
    for part in 0..4096 {
        seed = seed.wrapping_mul(6364136223846793005).wrapping_add(1);
        if (seed >> 32) % 7 >= 3 {
            continue;
        }
        let start = 2 * PAGE + part * PART;
        let end = start + PART;
        match dirty.last_mut() {
            Some((_, previous_end)) if *previous_end == start => *previous_end = end,
            _ => dirty.push((start, end)),
        }
    }
    dirty
}

fn benchmark(name: &str, ranges: &[Range]) {
    let mut samples = [Vec::with_capacity(SAMPLES), Vec::with_capacity(SAMPLES)];
    let operations: [&dyn Fn(); 2] = [
        &|| drop(black_box(reference(black_box(ranges)))),
        &|| drop(black_box(DirtyJobs::new(black_box(ranges), PAGE, LIMIT))),
    ];
    for round in 0..=SAMPLES {
        for index in [round % 2, 1 - (round % 2)] {
            let start = Instant::now();
            operations[index]();
            if round > 0 {
                samples[index].push(start.elapsed().as_nanos());
            }
        }
    }
    for (variant, mut values) in ["wave14", "wave15"].into_iter().zip(samples) {
        let elapsed: u128 = values.iter().sum();
        values.sort_unstable();
        let median = values[SAMPLES / 2];
        let p95 = values[(SAMPLES * 95).div_ceil(100) - 1];
        let per_second = SAMPLES as f64 * 1e9 / elapsed as f64;
        println!("{name:8} {variant} ranges={} median_ns={median} p95_ns={p95} plans/s={per_second:.0}", ranges.len());
    }
}

fn main() {
    verify(&[]);
    verify(&[(3 * PAGE + 32, 4 * PAGE)]);
    verify(&[(32, PAGE), (PAGE + PART, 17 * PAGE + 64)]);
    verify(&[(0, LIMIT), (LIMIT + PART, LIMIT + 2 * PART)]);
    for seed in 0..1024 {
        verify(&churn(seed));
    }
    println!("1028 descriptor planner inputs match Wave 14.1");
    if std::env::args().any(|arg| arg == "--benchmark") {
        let sparse: Vec<_> = (0..256).map(|p| (p * PAGE, p * PAGE + PART)).collect();
        let dense = [(0, 64 * 1024 * 1024)];
        for (name, ranges) in [("sparse", sparse.as_slice()), ("dense", &dense), ("churn", &churn(42))] {
            benchmark(name, ranges);
        }
    }
}
