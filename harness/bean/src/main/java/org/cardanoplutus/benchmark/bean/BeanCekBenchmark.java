package org.cardanoplutus.benchmark.bean;

import com.zw3rk.bean.plutus.uplc.CekMachine;
import com.zw3rk.bean.plutus.uplc.CostModel;
import com.zw3rk.bean.plutus.uplc.ExBudget;
import com.zw3rk.bean.plutus.uplc.UplcAst;
import com.zw3rk.bean.plutus.uplc.UplcFlatDecoder;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.concurrent.TimeUnit;
import org.openjdk.jmh.annotations.Benchmark;
import org.openjdk.jmh.annotations.BenchmarkMode;
import org.openjdk.jmh.annotations.Level;
import org.openjdk.jmh.annotations.Mode;
import org.openjdk.jmh.annotations.OutputTimeUnit;
import org.openjdk.jmh.annotations.Param;
import org.openjdk.jmh.annotations.Scope;
import org.openjdk.jmh.annotations.Setup;
import org.openjdk.jmh.annotations.State;
import org.openjdk.jmh.infra.Blackhole;

/**
 * JMH benchmark for cardano-bean's Plutus CEK machine ({@code plutus-uplc}).
 *
 * Both tiers evaluate every program as Plutus V3 (the warmup the other VMs use) with bean's
 * default variant-E cost model, which is the PV11 PlutusV3 shape: {@link CostModel}'s machine
 * and builtin tables are parsed once from the classpath resources into static fields, so a
 * fresh restricting-mode {@code CostModel(ExBudget)} per evaluation — the phase-2 path in
 * {@code PlutusRules} production evaluation — carries no JSON parsing cost; only the per-eval
 * budget accumulators are new. The ceiling is unbounded ({@code Long.MAX_VALUE} on both axes,
 * charged with saturation) so restricting mode bounds nothing here: it never rejects a script
 * the counting evaluators accept, and any genuine evaluation error still throws out of
 * {@link CekMachine#evaluateWithinBudget}.
 */
@State(Scope.Benchmark)
@BenchmarkMode(Mode.AverageTime)
@OutputTimeUnit(TimeUnit.NANOSECONDS)
public class BeanCekBenchmark {

  private static final ExBudget UNLIMITED = new ExBudget(Long.MAX_VALUE, Long.MAX_VALUE);

  @Param("file")
  public String file;

  private byte[] flatBytes;
  private UplcAst.Term evalTerm;

  @Setup(Level.Trial)
  public void setup() throws Exception {
    Path dataDir = Path.of(System.getProperty("bean.data.dir", "data"));
    flatBytes = Files.readAllBytes(dataDir.resolve(file));
    evalTerm = UplcFlatDecoder.decode(flatBytes).term();
  }

  /** Full tier: decode the whole .flat file and evaluate it in every iteration. */
  @Benchmark
  public void bench(Blackhole bh) throws Exception {
    UplcAst.Program program = UplcFlatDecoder.decode(flatBytes);
    CekMachine.EvalResult result =
        CekMachine.evaluateWithinBudget(program.term(), new CostModel(UNLIMITED));
    bh.consume(result);
  }

  /** Eval tier: evaluate the program decoded in {@link #setup}. */
  @Benchmark
  public void benchEval(Blackhole bh) {
    CekMachine.EvalResult result =
        CekMachine.evaluateWithinBudget(evalTerm, new CostModel(UNLIMITED));
    bh.consume(result);
  }
}
