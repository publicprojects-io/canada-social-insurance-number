# canada-social-insurance-number-with-java

Validate the **Social Insurance Number (SIN)** of **Canada** — Numéro d'assurance sociale (NAS) (Canada) — in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`canada-social-insurance-number`](https://github.com/publicprojects-io/canada-social-insurance-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9 temporary residents), the following seven digits are a serial number, and the final digit is a Luhn (Modulus-10) check digit over the first eight.

**Where to find it:** Printed on the paper SIN confirmation letter issued by Service Canada; required for federal benefits, tax filing, and employment records.

| | |
|---|---|
| Country | Canada, ISO 3166 code `CA` |
| Identifier | Social Insurance Number (SIN) |
| Native name | Numéro d'assurance sociale (NAS) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>canada-social-insurance-number-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:canada-social-insurance-number-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.canada_social_insurance_number` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.canada_social_insurance_number.CanadaSocialInsuranceNumber;

// A well-formed value passes.
CanadaSocialInsuranceNumber.validate("046 454 286"); // Optional.empty
CanadaSocialInsuranceNumber.isValid("046 454 286"); // true

// A malformed value fails with the rule it broke.
CanadaSocialInsuranceNumber.validate("\u00a746 454 286"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.canada_social_insurance_number.CanadaSocialInsuranceNumber;
import io.publicprojects.canada_social_insurance_number.ErrorKind;
import io.publicprojects.canada_social_insurance_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "046 454 286";
if (CanadaSocialInsuranceNumber.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(CanadaSocialInsuranceNumber.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.canada_social_insurance_number.CanadaSocialInsuranceNumber;
import io.publicprojects.canada_social_insurance_number.ErrorKind;
import io.publicprojects.canada_social_insurance_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

java.util.function.Function<ErrorKind, String> message = error -> switch (error) {
        case CHARACTERS -> "This number contains characters that are not allowed.";
        case LENGTH -> "This number has the wrong number of characters.";
        case CHECKSUM -> "This number looks mistyped: its check digit does not match.";
        case DATE -> "The date of birth in this number is not a real date.";
        case STRUCTURE -> "This number does not follow the issuing rules.";
};

Optional<ErrorKind> error = CanadaSocialInsuranceNumber.validate("\u00a746 454 286");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.canada_social_insurance_number.CanadaSocialInsuranceNumber;
import io.publicprojects.canada_social_insurance_number.ErrorKind;
import io.publicprojects.canada_social_insurance_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

CanadaSocialInsuranceNumber id = CanadaSocialInsuranceNumber.parse("046 454 286");
assertEquals("046454286", id.value());
assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.canada_social_insurance_number.CanadaSocialInsuranceNumber;
import io.publicprojects.canada_social_insurance_number.ErrorKind;
import io.publicprojects.canada_social_insurance_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("046454286", CanadaSocialInsuranceNumber.compact("046 454 286"));
```

### 5. Check many values at once

```java
import io.publicprojects.canada_social_insurance_number.CanadaSocialInsuranceNumber;
import io.publicprojects.canada_social_insurance_number.ErrorKind;
import io.publicprojects.canada_social_insurance_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("046 454 286", "\u00a746 454 286", "");
List<String> accepted = inputs.stream().filter(CanadaSocialInsuranceNumber::isValid).toList();
assertEquals(List.of("046 454 286"), accepted);

long problems = inputs.stream().map(CanadaSocialInsuranceNumber::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.canada_social_insurance_number.CanadaSocialInsuranceNumber;
import io.publicprojects.canada_social_insurance_number.ErrorKind;
import io.publicprojects.canada_social_insurance_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> CanadaSocialInsuranceNumber.parse("\u00a746 454 286"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(CanadaSocialInsuranceNumber.tryParse("\u00a746 454 286").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `046 454 286` | `Optional.empty()` |
| `046 454 287` | `Optional.of(ErrorKind.CHECKSUM)` |
| `046 454 28` | `Optional.of(ErrorKind.LENGTH)` |
| `046 454 28A` | `Optional.of(ErrorKind.CHARACTERS)` |
| `§46 454 286` | `Optional.of(ErrorKind.CHARACTERS)` |

## Format

Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9 temporary residents), the following seven digits are a serial number, and the final digit is a Luhn (Modulus-10) check digit over the first eight.

## Validation rules

Nine digits passing the Luhn check.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `046 454 28A` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `046 454 28` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `046 454 287` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `CanadaSocialInsuranceNumber.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `CanadaSocialInsuranceNumber.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `CanadaSocialInsuranceNumber.compact(String) : String` | The normalized form that is validated and stored. |
| `CanadaSocialInsuranceNumber` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description()` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind()` names the rule. Extends `IllegalArgumentException`. |

A null string is a programming error, not invalid data: every method throws `NullPointerException` for it. Full documentation is in the Javadoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Javadoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with `-Xlint:all -Werror`; the class is final and immutable.
- **Same as Rust.** Results match the Rust crate `canada-social-insurance-number` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
mvn verify        # compile with all lint warnings as errors, then run the tests
mvn javadoc:javadoc
```

## References

- [Social Insurance Number](https://en.wikipedia.org/wiki/Social_Insurance_Number)
- [Specification](spec/index.md)
- Lily Design System `canada-social-insurance-number-input` and `canada-social-insurance-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
