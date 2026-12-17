# PublicProjects.CanadaSocialInsuranceNumber

Validate the **Social Insurance Number (SIN)** of **Canada** — Numéro d'assurance sociale (NAS) (Canada) — in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`canada-social-insurance-number`](https://github.com/publicprojects-io/canada-social-insurance-number/tree/main/implementations/rust): same rules, same results.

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
dotnet add package PublicProjects.CanadaSocialInsuranceNumber
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
CanadaSocialInsuranceNumber.Validate("046 454 286"); // null
CanadaSocialInsuranceNumber.IsValid("046 454 286"); // true

// A malformed value fails with the rule it broke.
CanadaSocialInsuranceNumber.Validate("\u00a746 454 286"); // CanadaSocialInsuranceNumberError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "046 454 286";
if (CanadaSocialInsuranceNumber.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(CanadaSocialInsuranceNumber.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(CanadaSocialInsuranceNumberError error) => error switch
{
        CanadaSocialInsuranceNumberError.Characters => "This number contains characters that are not allowed.",
        CanadaSocialInsuranceNumberError.Length => "This number has the wrong number of characters.",
        CanadaSocialInsuranceNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
        CanadaSocialInsuranceNumberError.Date => "The date of birth in this number is not a real date.",
        CanadaSocialInsuranceNumberError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = CanadaSocialInsuranceNumber.Validate("\u00a746 454 286");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(CanadaSocialInsuranceNumber id) => $"stored {id.Value.Length} characters";

var id = CanadaSocialInsuranceNumber.Parse("046 454 286");
Assert.Equal("046454286", id.Value);
Assert.Equal("stored 9 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("046454286", CanadaSocialInsuranceNumber.Compact("046 454 286"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["046 454 286", "\u00a746 454 286", ""];
var accepted = inputs.Where(CanadaSocialInsuranceNumber.IsValid).ToArray();
Assert.Equal(new[] { "046 454 286" }, accepted);

var problems = inputs.Select(CanadaSocialInsuranceNumber.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<CanadaSocialInsuranceNumberException>(() => CanadaSocialInsuranceNumber.Parse("\u00a746 454 286"));
Assert.Equal(CanadaSocialInsuranceNumberError.Characters, thrown.Error);
Assert.False(CanadaSocialInsuranceNumber.TryParse("\u00a746 454 286", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `046 454 286` | `null` |
| `046 454 287` | `CanadaSocialInsuranceNumberError.Checksum` |
| `046 454 28` | `CanadaSocialInsuranceNumberError.Length` |
| `046 454 28A` | `CanadaSocialInsuranceNumberError.Characters` |
| `§46 454 286` | `CanadaSocialInsuranceNumberError.Characters` |

## Format

Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9 temporary residents), the following seven digits are a serial number, and the final digit is a Luhn (Modulus-10) check digit over the first eight.

## Validation rules

Nine digits passing the Luhn check.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `CanadaSocialInsuranceNumberError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `046 454 28A` |
| `CanadaSocialInsuranceNumberError.Length` | too few or too many characters once separators are removed | `046 454 28` |
| `CanadaSocialInsuranceNumberError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `046 454 287` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `CanadaSocialInsuranceNumber.Validate(string) : CanadaSocialInsuranceNumberError?` | Check a value; on failure, name the rule it broke. |
| `CanadaSocialInsuranceNumber.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `CanadaSocialInsuranceNumber.Compact(string) : string` | The normalized form that is validated and stored. |
| `CanadaSocialInsuranceNumber` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `CanadaSocialInsuranceNumberError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `CanadaSocialInsuranceNumber.Describe(CanadaSocialInsuranceNumberError) : string` | A fixed description of each error kind. |
| `CanadaSocialInsuranceNumberException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

A null string is a programming error, not invalid data: `Validate`, `Compact` and `Parse` throw `ArgumentNullException`, while `IsValid` and `TryParse` return false. Full documentation is in the XML documentation comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the XML documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Nullable reference types, warnings as errors, and the recommended .NET analyzers; trimming- and AOT-compatible.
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
dotnet test     # unit tests, worked examples and the README examples
dotnet pack -c Release
```

## References

- [Social Insurance Number](https://en.wikipedia.org/wiki/Social_Insurance_Number)
- [Specification](spec/index.md)
- Lily Design System `canada-social-insurance-number-input` and `canada-social-insurance-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
