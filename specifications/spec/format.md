---
title: "Format: Social Insurance Number (SIN) (Canada)"
identifier: canada-social-insurance-number
version: 0.1.1
status: accepted
---

# Format: Social Insurance Number (SIN) (Canada)

## Written format

Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9 temporary residents), the following seven digits are a serial number, and the final digit is a Luhn (Modulus-10) check digit over the first eight.

## Rules in brief

Nine digits passing the Luhn check.

The rules are defined exactly, and in order, in [algorithm.md](algorithm.md).

## Normalization

`compact(value)` returns the form that is validated and stored.

The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

Precisely: every space (U+0020), full stop `.`, hyphen-minus `-` and solidus `/` is removed, wherever it appears; every other character, including other whitespace, letters of any case and non-ASCII characters, is kept in order. See [`strip_separators`](algorithm.md#strip_separators).

`compact` is total (it returns for every string and never fails) and idempotent
(`compact(compact(x)) == compact(x)`). It decides nothing: whether the value is acceptable is
decided by `validate`, which reads `compact(value)`.

| Example | Input | `compact(input)` |
|---|---|---|
| [CV-1](test-vectors.md#cv-1) | `046 454 286` | `046454286` |
| [CV-2](test-vectors.md#cv-2) | `046 454 287` | `046454287` |
| [CV-3](test-vectors.md#cv-3) | `046 454 28` | `04645428` |
| [CV-4](test-vectors.md#cv-4) | `046 454 28A` | `04645428A` |

## Example

`046 454 286` is valid; its compact form is `046454286`.
