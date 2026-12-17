# canada-social-insurance-number-with-swift

Validate the **Social Insurance Number (SIN)** of **Canada** — Numéro d'assurance sociale (NAS) (Canada) — in Swift.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Swift twin of the Rust crate [`canada-social-insurance-number`](https://github.com/publicprojects-io/canada-social-insurance-number/tree/main/implementations/rust): same rules, same results.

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

Swift Package Manager, in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/publicprojects-io/canada-social-insurance-number.git", from: "0.1.1"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PublicProjectsCanadaSocialInsuranceNumber", package: "canada-social-insurance-number-with-swift"),
    ]),
]
```

The package needs Swift 5.9 or later and imports nothing, not even Foundation, so it builds on macOS 10.15+, iOS 13+, tvOS 13+, watchOS 6+, Linux and Windows. Import it as `import PublicProjectsCanadaSocialInsuranceNumber`; the module is named `PublicProjectsCanadaSocialInsuranceNumber` and the type `CanadaSocialInsuranceNumber`, so they never shadow each other, and it can be used alongside the other identifier packages of this family.

## Quick start

```swift
import PublicProjectsCanadaSocialInsuranceNumber

// A well-formed value passes.
CanadaSocialInsuranceNumber.validate("046 454 286") // nil
CanadaSocialInsuranceNumber.isValid("046 454 286") // true

// A malformed value fails with the rule it broke.
CanadaSocialInsuranceNumber.validate("§46 454 286") == .characters // true
```

## Tutorial

### 1. Validate what the user typed

```swift
import PublicProjectsCanadaSocialInsuranceNumber

let typed = "046 454 286"
if CanadaSocialInsuranceNumber.validate(typed) == nil {
    // Accept the value.
    print("accepted")
}
// Prints:
// accepted
```

### 2. Tell the user what is wrong

```swift
import PublicProjectsCanadaSocialInsuranceNumber

func message(_ error: ErrorKind) -> String {
    switch error {
    case .characters:
        return "This number contains characters that are not allowed."
    case .length:
        return "This number has the wrong number of characters."
    case .checksum:
        return "This number looks mistyped: its check digit does not match."
    case .date:
        return "The date of birth in this number is not a real date."
    case .structure:
        return "This number does not follow the issuing rules."
    }
}

if let error = CanadaSocialInsuranceNumber.validate("§46 454 286") {
    print(message(error))
}
// Prints:
// This number contains characters that are not allowed.
```

### 3. Keep the validated value

```swift
import PublicProjectsCanadaSocialInsuranceNumber

let id = try CanadaSocialInsuranceNumber.parse("046 454 286")
print(id)
print("stored \(id.value.count) characters")
// Prints:
// 046454286
// stored 9 characters
```

### 4. Normalize before storing

```swift
import PublicProjectsCanadaSocialInsuranceNumber

print(CanadaSocialInsuranceNumber.compact("046 454 286"))
// Prints:
// 046454286
```

### 5. Check many values at once

```swift
import PublicProjectsCanadaSocialInsuranceNumber

let inputs = ["046 454 286", "§46 454 286", ""]
let accepted = inputs.filter { CanadaSocialInsuranceNumber.isValid($0) }
print(accepted.count, inputs.count - accepted.count)
// Prints:
// 1 2
```

### 6. Catch an invalid value

```swift
import PublicProjectsCanadaSocialInsuranceNumber

do {
    _ = try CanadaSocialInsuranceNumber.parse("§46 454 286")
} catch {
    print(error as? ErrorKind == .characters)
    print(error)
}
// Prints:
// true
// characters that cannot appear in this identifier
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `046 454 286` | `nil` |
| `046 454 287` | `.checksum` |
| `046 454 28` | `.length` |
| `046 454 28A` | `.characters` |
| `§46 454 286` | `.characters` |

## Format

Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9 temporary residents), the following seven digits are a serial number, and the final digit is a Luhn (Modulus-10) check digit over the first eight.

## Validation rules

Nine digits passing the Luhn check.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `.characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `046 454 28A` |
| `.length` | too few or too many characters once separators are removed | `046 454 28` |
| `.checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `046 454 287` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `CanadaSocialInsuranceNumber.validate(_ value: String) -> ErrorKind?` | Check a value; `nil` when valid, otherwise the rule it broke. |
| `CanadaSocialInsuranceNumber.isValid(_ value: String) -> Bool` | Check a value when only yes or no matters. |
| `CanadaSocialInsuranceNumber.compact(_ value: String) -> String` | The normalized form that is validated and stored. |
| `CanadaSocialInsuranceNumber.parse(_ value: String) throws -> CanadaSocialInsuranceNumber` | Validate and keep the value; throws the `ErrorKind`. |
| `CanadaSocialInsuranceNumber.init?(_ description: String)` | Validate and keep the value, or `nil` (`LosslessStringConvertible`). |
| `CanadaSocialInsuranceNumber` | A validated value: `value` and `description` give the compact form; `Hashable`, `Comparable`, `Sendable`, `Codable` (a single string, validated when decoded). |
| `ErrorKind` | `.characters`, `.length`, `.checksum`, `.date`, `.structure`; an `Error`, `CaseIterable` and `Sendable` enum whose `rawValue` is the Rust variant name and whose `description` is the fixed message. |

Every function is total over strings: none traps or throws anything but an `ErrorKind`. Full documentation is in the Swift doc comments (Quick Help, DocC).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Swift doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Builds with `-warnings-as-errors`; no Foundation, no dependencies.
- **Bytes, not grapheme clusters.** Rules run on the UTF-8 bytes of the string, exactly as the Rust crate's do, so canonical equivalence and grapheme clustering never change a result; equality, hashing and ordering of values compare bytes too.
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
swift build -Xswiftc -warnings-as-errors
swift test   # unit tests, worked examples and the README examples
```

## References

- [Social Insurance Number](https://en.wikipedia.org/wiki/Social_Insurance_Number)
- [Specification](spec/index.md)
- Lily Design System `canada-social-insurance-number-input` and `canada-social-insurance-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
