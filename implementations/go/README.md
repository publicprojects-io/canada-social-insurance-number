# canada-social-insurance-number-with-go

Validate the **Social Insurance Number (SIN)** of **Canada** — Numéro d'assurance sociale (NAS) (Canada) — in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`canada-social-insurance-number`](https://github.com/publicprojects-io/canada-social-insurance-number/tree/main/implementations/rust): same rules, same results.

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
go get github.com/publicprojects-io/canada-social-insurance-number/implementations/go
```

The module needs Go 1.22 or later. Import it as `canada_social_insurance_number "github.com/publicprojects-io/canada-social-insurance-number/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
canada_social_insurance_number.Validate("046 454 286") // nil
canada_social_insurance_number.IsValid("046 454 286") // true

// A malformed value fails with the rule it broke.
errors.Is(canada_social_insurance_number.Validate("§46 454 286"), canada_social_insurance_number.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	canada_social_insurance_number "github.com/publicprojects-io/canada-social-insurance-number/implementations/go"
)

func main() {
	typed := "046 454 286"
	if err := canada_social_insurance_number.Validate(typed); err == nil {
		// Accept the value.
		fmt.Println("accepted")
	}
	// Output:
	// accepted
}
```

### 2. Tell the user what is wrong

```go
package main

import (
	"errors"
	"fmt"

	canada_social_insurance_number "github.com/publicprojects-io/canada-social-insurance-number/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, canada_social_insurance_number.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, canada_social_insurance_number.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, canada_social_insurance_number.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, canada_social_insurance_number.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, canada_social_insurance_number.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(canada_social_insurance_number.Validate("§46 454 286")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	canada_social_insurance_number "github.com/publicprojects-io/canada-social-insurance-number/implementations/go"
)

func main() {
	id, err := canada_social_insurance_number.Parse("046 454 286")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 046454286
	// stored 9 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	canada_social_insurance_number "github.com/publicprojects-io/canada-social-insurance-number/implementations/go"
)

func main() {
	fmt.Println(canada_social_insurance_number.Compact("046 454 286"))
	// Output:
	// 046454286
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	canada_social_insurance_number "github.com/publicprojects-io/canada-social-insurance-number/implementations/go"
)

func main() {
	inputs := []string{"046 454 286", "§46 454 286", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if canada_social_insurance_number.IsValid(value) {
			accepted = append(accepted, value)
		} else {
			problems++
		}
	}
	fmt.Println(len(accepted), problems)
	// Output:
	// 1 2
}
```

### 6. Catch an invalid value

```go
package main

import (
	"errors"
	"fmt"

	canada_social_insurance_number "github.com/publicprojects-io/canada-social-insurance-number/implementations/go"
)

func main() {
	_, err := canada_social_insurance_number.Parse("§46 454 286")
	var kind canada_social_insurance_number.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == canada_social_insurance_number.Characters)
	fmt.Println(err)
	// Output:
	// true true
	// characters that cannot appear in this identifier
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `046 454 286` | `nil` |
| `046 454 287` | `canada_social_insurance_number.Checksum` |
| `046 454 28` | `canada_social_insurance_number.Length` |
| `046 454 28A` | `canada_social_insurance_number.Characters` |
| `§46 454 286` | `canada_social_insurance_number.Characters` |

## Format

Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9 temporary residents), the following seven digits are a serial number, and the final digit is a Luhn (Modulus-10) check digit over the first eight.

## Validation rules

Nine digits passing the Luhn check.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `046 454 28A` |
| `Length` | too few or too many characters once separators are removed | `046 454 28` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `046 454 287` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `CanadaSocialInsuranceNumber` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
| `ErrorKind` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; implements `error`, so `errors.Is` and `errors.As` work. |

Every exported function is total over strings: none panics. Full documentation is in the Go doc comments (`go doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Go doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `go vet` clean; byte-level ASCII tests, as the Rust crate's.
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
go test ./...   # unit tests, worked examples and the README examples
go vet ./...
```

## References

- [Social Insurance Number](https://en.wikipedia.org/wiki/Social_Insurance_Number)
- [Specification](spec/index.md)
- Lily Design System `canada-social-insurance-number-input` and `canada-social-insurance-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
