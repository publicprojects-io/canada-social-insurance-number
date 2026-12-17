# Spec: Social Insurance Number (SIN) (Canada) — C#

- **Package**: `PublicProjects.CanadaSocialInsuranceNumber`
- **Source**: [`src/PublicProjects.CanadaSocialInsuranceNumber/CanadaSocialInsuranceNumber.cs`](../src/PublicProjects.CanadaSocialInsuranceNumber/CanadaSocialInsuranceNumber.cs)
- **Status**: implemented
- **Twin**: the Rust crate `canada-social-insurance-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `canada-social-insurance-number` components and validator; [Social Insurance Number](https://en.wikipedia.org/wiki/Social_Insurance_Number)

This file is the contract for the package and the source of truth. Where the code, the
XML documentation, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Canada |
| ISO 3166 code | `CA` |
| Identifier | Social Insurance Number (SIN) |
| Native name | Numéro d'assurance sociale (NAS) |
| Check digit | yes |

Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9 temporary residents), the following seven digits are a serial number, and the final digit is a Luhn (Modulus-10) check digit over the first eight.

Where a person finds it: Printed on the paper SIN confirmation letter issued by Service Canada; required for federal benefits, tax filing, and employment records.

## Format

Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9 temporary residents), the following seven digits are a serial number, and the final digit is a Luhn (Modulus-10) check digit over the first eight.

## Normalization

### `CanadaSocialInsuranceNumber.Compact(string value) : string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; throws `ArgumentNullException` only for null.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `046 454 286` | `046454286` |
| `046 454 287` | `046454287` |
| `046 454 28` | `04645428` |
| `046 454 28A` | `04645428A` |

## Contract

### `CanadaSocialInsuranceNumber.Validate(string value) : CanadaSocialInsuranceNumberError?`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits passing the Luhn check.
- The rules are tried in this order and the first broken is returned:

1. `CanadaSocialInsuranceNumberError.Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `CanadaSocialInsuranceNumberError.Length`: too few or too many characters once separators are removed.
3. `CanadaSocialInsuranceNumberError.Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `null` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `null`, `Err(Error::K)` ↔ `CanadaSocialInsuranceNumberError.K`).

- `CanadaSocialInsuranceNumber.IsValid(x)` is true exactly when `Validate(x)` is null; it is false for null.
- `CanadaSocialInsuranceNumber.Parse(x)` throws `CanadaSocialInsuranceNumberException` with `Error == e` exactly when `Validate(x) == e`; otherwise it holds `Compact(x)`.
- `CanadaSocialInsuranceNumber.TryParse(x, out id)` returns false exactly when `Parse` would throw.
- `Value` and `ToString()` give the compact form; equality and hashing compare it.
- The constructor is private; `default` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `CanadaSocialInsuranceNumberError.Characters` | `characters that cannot appear in this identifier` | yes |
| `CanadaSocialInsuranceNumberError.Length` | `the wrong number of characters` | yes |
| `CanadaSocialInsuranceNumberError.Checksum` | `the check digit or check letter does not match` | yes |
| `CanadaSocialInsuranceNumberError.Date` | `an embedded date that is not a real calendar date` | no |
| `CanadaSocialInsuranceNumberError.Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `046 454 286` | `null` |
| `046 454 287` | `CanadaSocialInsuranceNumberError.Checksum` |
| `046 454 28` | `CanadaSocialInsuranceNumberError.Length` |
| `046 454 28A` | `CanadaSocialInsuranceNumberError.Characters` |
| `§46 454 286` | `CanadaSocialInsuranceNumberError.Characters` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string makes validation fail with anything other than an error kind, including empty
  strings, multi-byte characters at any position and strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `src/PublicProjects.CanadaSocialInsuranceNumber/CanadaSocialInsuranceNumber.cs`, and the Rust twin's;
3. the XML documentation and the README;
4. the tests, including the worked examples table above.

## References

- [Social Insurance Number](https://en.wikipedia.org/wiki/Social_Insurance_Number)
- Lily Design System `canada-social-insurance-number-input` and `canada-social-insurance-number-view` component documentation.
