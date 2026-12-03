# Spec: Social Insurance Number (SIN) (Canada) — Python

- **Package**: `publicprojects-canada-social-insurance-number`
- **Source**: [`src/publicprojects_canada_social_insurance_number/__init__.py`](../src/publicprojects_canada_social_insurance_number/__init__.py)
- **Status**: implemented
- **Twin**: the Rust crate `canada-social-insurance-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `canada-social-insurance-number` components and validator; [Social Insurance Number](https://en.wikipedia.org/wiki/Social_Insurance_Number)

This file is the contract for the package and the source of truth. Where the code, the
docstrings, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `compact(value: str) -> str`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; raises `TypeError` only for a value that is not a `str`.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `046 454 286` | `046454286` |
| `046 454 287` | `046454287` |
| `046 454 28` | `04645428` |
| `046 454 28A` | `04645428A` |

## Contract

### `validate(value: str) -> ErrorKind | None`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits passing the Luhn check.
- The rules are tried in this order and the first broken is returned:

1. `ErrorKind.CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `ErrorKind.LENGTH`: too few or too many characters once separators are removed.
3. `ErrorKind.CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `None` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `None`, `Err(Error::Checksum)` ↔ `ErrorKind.CHECKSUM`, and likewise for each kind).

- `is_valid(x)` is true exactly when `validate(x)` is `None`.
- `CanadaSocialInsuranceNumber.parse(x)` (and `CanadaSocialInsuranceNumber(x)`) raises `IdentifierError` with `.kind is e` exactly when `validate(x)` is `e`; otherwise it holds `compact(x)`.
- `CanadaSocialInsuranceNumber.try_parse(x)` is `None` exactly when `parse` would raise.
- `.value` and `str()` give the compact form; `==`, `hash` and ordering use it. Instances are immutable.
- A value that is not a `str` raises `TypeError` from every function.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `ErrorKind.CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `ErrorKind.LENGTH` | `the wrong number of characters` | yes |
| `ErrorKind.CHECKSUM` | `the check digit or check letter does not match` | yes |
| `ErrorKind.DATE` | `an embedded date that is not a real calendar date` | no |
| `ErrorKind.STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `046 454 286` | `None` |
| `046 454 287` | `ErrorKind.CHECKSUM` |
| `046 454 28` | `ErrorKind.LENGTH` |
| `046 454 28A` | `ErrorKind.CHARACTERS` |
| `§46 454 286` | `ErrorKind.CHARACTERS` |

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
2. the code in `src/publicprojects_canada_social_insurance_number/__init__.py`, and the Rust twin's;
3. the docstrings and the README;
4. the tests, including the worked examples table above.

## References

- [Social Insurance Number](https://en.wikipedia.org/wiki/Social_Insurance_Number)
- Lily Design System `canada-social-insurance-number-input` and `canada-social-insurance-number-view` component documentation.
