# @publicprojects/canada-social-insurance-number-with-javascript

Validate the **Social Insurance Number (SIN)** of **Canada** — Numéro d'assurance sociale (NAS) (Canada) — in JavaScript.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The JavaScript twin of the Rust crate [`canada-social-insurance-number`](https://github.com/publicprojects-io/canada-social-insurance-number/tree/main/implementations/rust): same rules, same results.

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

```sh
pnpm add @publicprojects/canada-social-insurance-number-with-javascript
```

The package is a plain ES module with JSDoc types and TypeScript declarations, and no build step. It needs Node.js 20 or later, or any modern browser, Deno or Bun.

## Quick start

```js
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/canada-social-insurance-number-with-javascript";

// A well-formed value passes.
assert.deepEqual(validate("046 454 286"), { valid: true });
assert.equal(isValid("046 454 286"), true);

// A malformed value fails with the rule it broke.
assert.deepEqual(validate("§46 454 286"), { valid: false, error: "Characters" });
```

## Tutorial

### 1. Validate what the user typed

```js
import assert from "node:assert/strict";
import { validate } from "@publicprojects/canada-social-insurance-number-with-javascript";

const typed = "046 454 286";
const result = validate(typed);
if (result.valid) {
    // Accept the value.
}
assert.equal(result.valid, true);
```

### 2. Tell the user what is wrong

```js
import assert from "node:assert/strict";
import { validate } from "@publicprojects/canada-social-insurance-number-with-javascript";

/** @typedef {import("@publicprojects/canada-social-insurance-number-with-javascript").ErrorKind} ErrorKind */

/**
 * @param {ErrorKind} error
 * @returns {string}
 */
function message(error) {
    switch (error) {
        case "Characters":
            return "This number contains characters that are not allowed.";
        case "Length":
            return "This number has the wrong number of characters.";
        case "Checksum":
            return "This number looks mistyped: its check digit does not match.";
        case "Date":
            return "The date of birth in this number is not a real date.";
        case "Structure":
            return "This number does not follow the issuing rules.";
    }
}

const result = validate("§46 454 286");
assert.equal(result.valid ? "" : message(result.error), "This number contains characters that are not allowed.");
```

### 3. Keep the validated value

```js
import assert from "node:assert/strict";
import { CanadaSocialInsuranceNumber } from "@publicprojects/canada-social-insurance-number-with-javascript";

/**
 * @param {CanadaSocialInsuranceNumber} id
 * @returns {string}
 */
function record(id) {
    return `stored ${id.value.length} characters`;
}

const id = CanadaSocialInsuranceNumber.parse("046 454 286");
assert.equal(id.value, "046454286");
assert.equal(record(id), "stored 9 characters");
```

### 4. Normalize before storing

```js
import assert from "node:assert/strict";
import { compact } from "@publicprojects/canada-social-insurance-number-with-javascript";

assert.equal(compact("046 454 286"), "046454286");
```

### 5. Check many values at once

```js
import assert from "node:assert/strict";
import { isValid, validate } from "@publicprojects/canada-social-insurance-number-with-javascript";

const inputs = ["046 454 286", "§46 454 286", ""];
const accepted = inputs.filter((value) => isValid(value));
assert.deepEqual(accepted, ["046 454 286"]);

const problems = inputs
    .map((value) => validate(value))
    .filter((result) => !result.valid);
assert.equal(problems.length, 2);
```

### 6. Catch an invalid value

```js
import assert from "node:assert/strict";
import { CanadaSocialInsuranceNumber, IdentifierError } from "@publicprojects/canada-social-insurance-number-with-javascript";

try {
    CanadaSocialInsuranceNumber.parse("§46 454 286");
    assert.fail("expected an IdentifierError");
} catch (error) {
    assert.ok(error instanceof IdentifierError);
    assert.equal(error.kind, "Characters");
}
assert.equal(CanadaSocialInsuranceNumber.tryParse("§46 454 286"), undefined);
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `046 454 286` | `{ valid: true }` |
| `046 454 287` | `{ valid: false, error: "Checksum" }` |
| `046 454 28` | `{ valid: false, error: "Length" }` |
| `046 454 28A` | `{ valid: false, error: "Characters" }` |
| `§46 454 286` | `{ valid: false, error: "Characters" }` |

## Format

Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9 temporary residents), the following seven digits are a serial number, and the final digit is a Luhn (Modulus-10) check digit over the first eight.

## Validation rules

Nine digits passing the Luhn check.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `"Characters"` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `046 454 28A` |
| `"Length"` | too few or too many characters once separators are removed | `046 454 28` |
| `"Checksum"` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `046 454 287` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `validate(value)` | Check a string; return `{ valid: true }` or `{ valid: false, error }` naming the rule it broke. |
| `isValid(value)` | Check a string when only yes or no matters. |
| `compact(value)` | The normalized form that is validated and stored. |
| `CanadaSocialInsuranceNumber` | A validated value: `parse` (throws), `tryParse` (returns `undefined`), `value`, `equals`, `toString`, `toJSON`. |
| `ErrorKind` | `"Characters" \| "Length" \| "Checksum" \| "Date" \| "Structure"` (a JSDoc and TypeScript type). |
| `IdentifierError` | Thrown by `parse`; `kind` names the rule, `message` describes it. |
| `ERROR_MESSAGES` | The description of each `ErrorKind`. |

Every exported function throws a `TypeError` when given something that is not a string: that is a programming error, not invalid data. Full documentation is in the JSDoc comments in [src/index.js](src/index.js); [src/index.d.ts](src/index.d.ts) declares the same API for TypeScript.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the JSDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Vanilla.** Plain JavaScript, no build step, no dependencies of any kind; the tests use only `node:test` and `node:assert`.
- **Typed.** JSDoc types throughout, checked with `tsc --checkJs --strict`, and hand-written TypeScript declarations that the tests are type-checked against.
- **UTF-16 aware.** Character tests match ASCII only, as the Rust crate's byte tests do.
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
pnpm test   # node --test: unit tests, worked examples and the README examples
```

## References

- [Social Insurance Number](https://en.wikipedia.org/wiki/Social_Insurance_Number)
- [Specification](spec/index.md)
- Lily Design System `canada-social-insurance-number-input` and `canada-social-insurance-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
