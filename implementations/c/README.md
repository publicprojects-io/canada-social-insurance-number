# canada-social-insurance-number-with-c

Validate the **Social Insurance Number (SIN)** of **Canada** — Numéro d'assurance sociale (NAS) (Canada) — in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`canada-social-insurance-number`](https://github.com/publicprojects-io/canada-social-insurance-number/tree/main/implementations/rust): same rules, same results.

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

Copy `include/canada_social_insurance_number.h` and `src/canada_social_insurance_number.c` into your project, or build the static library:

```sh
make            # build/libcanada_social_insurance_number.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "canada_social_insurance_number.h"`.

## Quick start

```c
#include "canada_social_insurance_number.h"

/* A well-formed value passes. */
canada_social_insurance_number_validate("046 454 286"); /* CANADA_SOCIAL_INSURANCE_NUMBER_OK */
canada_social_insurance_number_is_valid("046 454 286"); /* true */

/* A malformed value fails with the rule it broke. */
canada_social_insurance_number_validate("§46 454 286"); /* CANADA_SOCIAL_INSURANCE_NUMBER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "canada_social_insurance_number.h"

void example_validate(void) {
    const char *typed = "046 454 286";
    if (canada_social_insurance_number_validate(typed) == CANADA_SOCIAL_INSURANCE_NUMBER_OK) {
        /* Accept the value. */
    }
    assert(canada_social_insurance_number_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "canada_social_insurance_number.h"

static const char *message(canada_social_insurance_number_result result) {
    switch (result) {
    case CANADA_SOCIAL_INSURANCE_NUMBER_OK:
        return "";
    case CANADA_SOCIAL_INSURANCE_NUMBER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case CANADA_SOCIAL_INSURANCE_NUMBER_LENGTH:
        return "This number has the wrong number of characters.";
    case CANADA_SOCIAL_INSURANCE_NUMBER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case CANADA_SOCIAL_INSURANCE_NUMBER_DATE:
        return "The date of birth in this number is not a real date.";
    case CANADA_SOCIAL_INSURANCE_NUMBER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(canada_social_insurance_number_validate("§46 454 286")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "canada_social_insurance_number.h"

void example_parse(void) {
    canada_social_insurance_number_value id;
    if (canada_social_insurance_number_parse("046 454 286", &id) == CANADA_SOCIAL_INSURANCE_NUMBER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "046454286") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "canada_social_insurance_number.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = canada_social_insurance_number_compact("046 454 286", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "046454286") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "canada_social_insurance_number.h"

void example_many(void) {
    const char *inputs[] = {"046 454 286", "§46 454 286", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (canada_social_insurance_number_is_valid(inputs[i])) {
            accepted++;
        } else {
            problems++;
        }
    }
    assert(accepted == 1 && problems == 2);
}
```

### 6. Describe an invalid value

```c
#include <assert.h>
#include <string.h>
#include "canada_social_insurance_number.h"

void example_describe(void) {
    canada_social_insurance_number_result result = canada_social_insurance_number_validate("§46 454 286");
    assert(result == CANADA_SOCIAL_INSURANCE_NUMBER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(canada_social_insurance_number_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `046 454 286` | `CANADA_SOCIAL_INSURANCE_NUMBER_OK` |
| `046 454 287` | `CANADA_SOCIAL_INSURANCE_NUMBER_CHECKSUM` |
| `046 454 28` | `CANADA_SOCIAL_INSURANCE_NUMBER_LENGTH` |
| `046 454 28A` | `CANADA_SOCIAL_INSURANCE_NUMBER_CHARACTERS` |
| `§46 454 286` | `CANADA_SOCIAL_INSURANCE_NUMBER_CHARACTERS` |

## Format

Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9 temporary residents), the following seven digits are a serial number, and the final digit is a Luhn (Modulus-10) check digit over the first eight.

## Validation rules

Nine digits passing the Luhn check.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `CANADA_SOCIAL_INSURANCE_NUMBER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `046 454 28A` |
| `CANADA_SOCIAL_INSURANCE_NUMBER_LENGTH` | too few or too many characters once separators are removed | `046 454 28` |
| `CANADA_SOCIAL_INSURANCE_NUMBER_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `046 454 287` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `canada_social_insurance_number_result canada_social_insurance_number_validate(const char *value)` | Check a value: `CANADA_SOCIAL_INSURANCE_NUMBER_OK`, or the kind of the first rule it broke. |
| `bool canada_social_insurance_number_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t canada_social_insurance_number_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `canada_social_insurance_number_validate_n`, `canada_social_insurance_number_is_valid_n`, `canada_social_insurance_number_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `canada_social_insurance_number_result canada_social_insurance_number_parse(const char *value, canada_social_insurance_number_value *out)` | Validate and keep the compact form in a `canada_social_insurance_number_value`. |
| `const char *canada_social_insurance_number_describe(canada_social_insurance_number_result result)` | A short description of the rule, which never contains any part of the input. |
| `canada_social_insurance_number_result` | `CANADA_SOCIAL_INSURANCE_NUMBER_OK` (0), `CANADA_SOCIAL_INSURANCE_NUMBER_CHARACTERS`, `CANADA_SOCIAL_INSURANCE_NUMBER_LENGTH`, `CANADA_SOCIAL_INSURANCE_NUMBER_CHECKSUM`, `CANADA_SOCIAL_INSURANCE_NUMBER_DATE`, `CANADA_SOCIAL_INSURANCE_NUMBER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `CANADA_SOCIAL_INSURANCE_NUMBER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `canada_social_insurance_number_` or `CANADA_SOCIAL_INSURANCE_NUMBER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/canada_social_insurance_number.h`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Doxygen comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Built with `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion`, and tested under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests, as the Rust crate's.
- **No allocation in the common case.** The compact form is built in a 256-byte stack buffer; only a compact form longer than that (far beyond any identifier) is built on the heap, so even a very long string gets exactly the Rust crate's answer.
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
make test    # unit tests, worked examples, README examples, sanitizer run
make clean
```

## References

- [Social Insurance Number](https://en.wikipedia.org/wiki/Social_Insurance_Number)
- [Specification](spec/index.md)
- Lily Design System `canada-social-insurance-number-input` and `canada-social-insurance-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
