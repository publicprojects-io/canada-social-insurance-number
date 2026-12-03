# Spec: Social Insurance Number (SIN) (Canada) — C

- **Package**: `canada-social-insurance-number-with-c`
- **Source**: [`src/canada_social_insurance_number.c`](../src/canada_social_insurance_number.c)
- **Status**: implemented
- **Twin**: the Rust crate `canada-social-insurance-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `canada-social-insurance-number` components and validator; [Social Insurance Number](https://en.wikipedia.org/wiki/Social_Insurance_Number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `size_t canada_social_insurance_number_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `046 454 286` | `046454286` |
| `046 454 287` | `046454287` |
| `046 454 28` | `04645428` |
| `046 454 28A` | `04645428A` |

## Contract

### `canada_social_insurance_number_result canada_social_insurance_number_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits passing the Luhn check.
- The rules are tried in this order and the first broken is returned:

1. `CANADA_SOCIAL_INSURANCE_NUMBER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `CANADA_SOCIAL_INSURANCE_NUMBER_LENGTH`: too few or too many characters once separators are removed.
3. `CANADA_SOCIAL_INSURANCE_NUMBER_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `CANADA_SOCIAL_INSURANCE_NUMBER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `CANADA_SOCIAL_INSURANCE_NUMBER_OK`, `Err(Error::K)` ↔ `CANADA_SOCIAL_INSURANCE_NUMBER_K`).

- `canada_social_insurance_number_validate` returns `CANADA_SOCIAL_INSURANCE_NUMBER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `CANADA_SOCIAL_INSURANCE_NUMBER_CHARACTERS`.
- `canada_social_insurance_number_is_valid(x)` is true exactly when `canada_social_insurance_number_validate(x)` is `CANADA_SOCIAL_INSURANCE_NUMBER_OK`.
- `canada_social_insurance_number_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `canada_social_insurance_number_parse(x, &v)` returns what `canada_social_insurance_number_validate(x)` returns; on `CANADA_SOCIAL_INSURANCE_NUMBER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `canada_social_insurance_number_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `CANADA_SOCIAL_INSURANCE_NUMBER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `CANADA_SOCIAL_INSURANCE_NUMBER_LENGTH` | `the wrong number of characters` | yes |
| `CANADA_SOCIAL_INSURANCE_NUMBER_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `CANADA_SOCIAL_INSURANCE_NUMBER_DATE` | `an embedded date that is not a real calendar date` | no |
| `CANADA_SOCIAL_INSURANCE_NUMBER_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `046 454 286` | `CANADA_SOCIAL_INSURANCE_NUMBER_OK` |
| `046 454 287` | `CANADA_SOCIAL_INSURANCE_NUMBER_CHECKSUM` |
| `046 454 28` | `CANADA_SOCIAL_INSURANCE_NUMBER_LENGTH` |
| `046 454 28A` | `CANADA_SOCIAL_INSURANCE_NUMBER_CHARACTERS` |
| `§46 454 286` | `CANADA_SOCIAL_INSURANCE_NUMBER_CHARACTERS` |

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
2. the code in `src/canada_social_insurance_number.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Social Insurance Number](https://en.wikipedia.org/wiki/Social_Insurance_Number)
- Lily Design System `canada-social-insurance-number-input` and `canada-social-insurance-number-view` component documentation.
