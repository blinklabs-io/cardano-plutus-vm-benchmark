package org.cardanoplutus.benchmark.bean;

import com.zw3rk.bean.plutus.uplc.CekMachine;
import com.zw3rk.bean.plutus.uplc.CostModel;
import com.zw3rk.bean.plutus.uplc.ExBudget;
import com.zw3rk.bean.plutus.uplc.UplcAst;
import com.zw3rk.bean.plutus.uplc.UplcFlatDecoder;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.stream.Stream;

/**
 * Evaluates each .flat script once with the arguments {@link BeanCekBenchmark} uses and prints
 * "EVAL_FAIL: {@code <script>} {@code <reason>}" for every script that does not evaluate
 * successfully, so {@code fill_failures.py} records {@code -1} rows for them. JMH times a
 * throwing evaluation as a failure without a usable score; without this pass such scripts would
 * silently carry a timing.
 */
public final class BeanVerify {

  private static final ExBudget UNLIMITED = new ExBudget(Long.MAX_VALUE, Long.MAX_VALUE);

  private BeanVerify() {}

  public static void main(String[] args) throws Exception {
    try (Stream<Path> files = Files.list(Path.of(args[0]))) {
      for (Path file : files.filter(p -> p.toString().endsWith(".flat")).sorted().toList()) {
        String name = file.getFileName().toString().replaceFirst("\\.flat$", "");
        try {
          UplcAst.Program program = UplcFlatDecoder.decode(Files.readAllBytes(file));
          CekMachine.evaluateWithinBudget(program.term(), new CostModel(UNLIMITED));
        } catch (Throwable e) {
          System.out.println("EVAL_FAIL: " + name + " " + e);
        }
      }
    }
  }
}
