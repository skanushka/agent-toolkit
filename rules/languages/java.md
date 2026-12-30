---
name: java
description: Modern Java 21+ LTS engineering standards covering records, sealed types, pattern matching, virtual threads, Lombok hygiene, and JUnit 5 testing.
category: languages
globs:
  - "**/*.java"
alwaysApply: false
tags: [java, jvm, spring, backend]
---

# Java Engineering (Java 21+ LTS)

Write modern, immutable, explicit Java 21+ code that follows Google Java Style and passes Checkstyle, PMD, SpotBugs, and compiler warnings cleanly.

## Modern Language Features

- **Records** for immutable DTOs, API payloads, and value objects. Validate invariants in a compact constructor.
- **Sealed interfaces/classes** for closed domain hierarchies; pair with exhaustive `switch` expressions (no unnecessary `default` branch that hides new variants).
- **Pattern matching** for `instanceof` and `switch` (including record patterns and `when` guards) to replace casting chains.
- **Virtual threads** (`Executors.newVirtualThreadPerTaskExecutor()`) for high-concurrency blocking I/O. Avoid `synchronized` around long blocking I/O in Java 21 (use `ReentrantLock` to prevent carrier-thread pinning) and never pool virtual threads.
- **Local `var`** only when the right-hand side makes the concrete type unmistakable (e.g., `var orders = new ArrayList<Order>();`). Keep explicit types on public APIs, fields, and ambiguous method calls.

## Imports & Code Hygiene

- **No wildcard imports** (`import java.util.*;`). Use explicit, sorted top-level imports.
- **No inline fully qualified class names** (e.g., `java.util.Date`). Import at the top of the file unless two imported classes share the exact simple name.
- **Static imports** only for well-known test/assertion DSLs (e.g., `assertThat`, `when`). Never statically import Lombok or arbitrary project utilities.
- Use **try-with-resources** for every `AutoCloseable` resource (streams, JDBC connections, HTTP clients, executors).
- Return `Optional<T>` from lookup methods that may legitimately be empty; never return `null` collections (return `List.of()` / `Map.of()` / `Set.of()`). Do **not** use `Optional` as fields, method parameters, or record components.
- Use parameterized SLF4J logging (`log.info("Loaded order {}", orderId)`). Never log via `System.out`, string concatenation, or sensitive payloads.

## Lombok & JPA Hygiene

- Prefer Java `record` over `@Value` or `@Data` for pure data carriers.
- When Lombok is needed, prefer `@RequiredArgsConstructor` + `private final` fields for dependency injection and `@Builder(toBuilder = true)` for multi-field builders.
- **Never put `@Data` or default `@EqualsAndHashCode` / `@ToString` on JPA `@Entity` classes.** Use explicit `@Getter`/`@Setter`, exclude lazy relations from `toString`, and implement `equals`/`hashCode` safely around business keys or proxy-aware identity checks.
- Keep methods focused (single responsibility), validate arguments at entry (fail fast with `Objects.requireNonNull` or domain exceptions), and avoid generic `catch (Exception e)` blocks.

## Idiomatic Patterns

```java
public sealed interface PaymentResult permits PaymentApproved, PaymentDeclined {}

public record PaymentApproved(String transactionId, BigDecimal amount) implements PaymentResult {}
public record PaymentDeclined(String reasonCode) implements PaymentResult {}

public String summarize(PaymentResult result) {
  return switch (result) {
    case PaymentApproved(var txId, var amount) -> "Approved %s (%s)".formatted(txId, amount);
    case PaymentDeclined(var reason) -> "Declined: " + reason;
  };
}
```

## Testing (JUnit 5 + AssertJ)

- Name tests descriptively (`methodName_whenCondition_expectedBehavior`) using Arrange-Act-Assert and AssertJ fluent assertions.
- Use `@ParameterizedTest` for boundary and matrix cases and `@Nested` for grouping scenarios.
- Prefer constructor injection in tests over field injection; avoid mocking simple value objects or records.
- Use Testcontainers for repository/SQL/messaging integration tests rather than H2 approximations when SQL dialect behavior matters.

## Anti-Patterns to Avoid

- Using `@Data` on JPA entities (causes `LazyInitializationException`, infinite recursion, broken `Set` keys).
- Calling `Optional.get()` without checking presence, or using `orElse(expensiveCall())` instead of `orElseGet(() -> expensiveCall())`.
- Swallowing checked exceptions or losing root cause when wrapping (`throw new AppException(e.getMessage())` instead of passing `e`).
- Using `double`/`float` for monetary values (always use `BigDecimal` with explicit `RoundingMode` and `compareTo`).
- Pooling virtual threads or holding `synchronized` monitors across blocking network calls on Java 21.

## Verification

1. Run the project build and test suite (`./mvnw test` or `./gradlew test`).
2. Run configured static checks (`checkstyle`, `spotless:check`, `pmd`, `spotbugs`) if present.
3. Confirm zero new compiler warnings, zero wildcard imports, and zero inline FQCNs in the diff.
4. For JPA/SQL changes, run integration tests against the target database engine or Testcontainers.
