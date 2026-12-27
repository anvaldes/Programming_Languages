const { Worker, isMainThread, parentPort, workerData } = require("node:worker_threads");
const os = require("node:os");

// Adds the terms from start to end (end not included)
function partialSum(start, end, h) {
  let total = 0;
  for (let i = start; i < end; i++) {
    const x = (i + 0.5) * h;
    total += 4 / (1 + x * x);
  }
  return total * h;
}

// This same file runs in two roles: main program or worker
if (!isMainThread) {
  const { start, end, h } = workerData;
  parentPort.postMessage(partialSum(start, end, h));
} else {
  main();
}

// Starts one worker and returns a Promise of its result
function runWorker(start, end, h) {
  return new Promise((resolve, reject) => {
    const worker = new Worker(__filename, { workerData: { start, end, h } });
    worker.once("message", resolve);
    worker.once("error", reject);
  });
}

// Approximates pi by splitting the sum among several workers
async function computePi(n, numWorkers) {
  const h = 1 / n;
  const tasks = [];
  for (let w = 0; w < numWorkers; w++) {
    const start = Math.floor((n * w) / numWorkers);
    const end = Math.floor((n * (w + 1)) / numWorkers);
    tasks.push(runWorker(start, end, h));
  }
  // Wait until every worker has answered
  const parts = await Promise.all(tasks);
  return parts.reduce((sum, part) => sum + part, 0);
}

async function main() {
  const n = 50_000_000;
  console.log(`JavaScript, n = ${n}, cores: ${os.availableParallelism()}`);

  // Baseline: main thread only, no workers
  let best = Infinity;
  let pi = 0;
  for (let r = 0; r < 5; r++) {
    const start = performance.now();
    pi = partialSum(0, n, 1 / n);
    best = Math.min(best, performance.now() - start);
  }
  console.log(`no workers:  pi: ${pi.toFixed(8)}  time: ${(best / 1000).toFixed(4)} s`);

  for (const numWorkers of [1, 2, 4, 8]) {
    best = Infinity;
    for (let r = 0; r < 5; r++) {
      const start = performance.now();
      pi = await computePi(n, numWorkers);
      best = Math.min(best, performance.now() - start);
    }
    console.log(`workers: ${numWorkers}  pi: ${pi.toFixed(8)}  time: ${(best / 1000).toFixed(4)} s`);
  }
}