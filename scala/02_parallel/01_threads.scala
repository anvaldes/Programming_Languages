import java.util.concurrent.Executors
import scala.concurrent.{Await, ExecutionContext, Future}
import scala.concurrent.duration.Duration

// Adds the terms from start to end (end not included).
// A while loop is used because it is the fastest loop on the JVM.
def partialSum(start: Int, end: Int, h: Double): Double =
  var total = 0.0
  var i = start
  while i < end do
    val x = (i + 0.5) * h
    total += 4.0 / (1.0 + x * x)
    i += 1
  total * h

// Approximates pi by splitting the sum among several Futures
def computePi(n: Int, numWorkers: Int)(using ExecutionContext): Double =
  val h = 1.0 / n
  val futures = (0 until numWorkers).map { w =>
    val start = n * w / numWorkers
    val end = n * (w + 1) / numWorkers
    Future(partialSum(start, end, h))
  }
  // Wait for all of them and add the partial results
  Await.result(Future.sequence(futures), Duration.Inf).sum

@main def threads(): Unit =
  val n = 50_000_000
  println(s"Scala, n = $n, processors: ${Runtime.getRuntime.availableProcessors}")

  for numWorkers <- List(1, 2, 4, 8) do
    // A pool with exactly numWorkers threads
    val pool = Executors.newFixedThreadPool(numWorkers)
    given ExecutionContext = ExecutionContext.fromExecutorService(pool)

    // Warm-up: lets the JVM compile the code before measuring
    computePi(1_000_000, numWorkers)

    var pi = 0.0
    var best = Double.MaxValue

    // Repeat and keep the best time to reduce noise
    for _ <- 1 to 5 do
      val start = System.nanoTime()
      pi = computePi(n, numWorkers)
      best = best.min((System.nanoTime() - start) / 1e9)

    println(f"workers: $numWorkers  pi: $pi%.8f  time: $best%.4f s")
    pool.shutdown()