---
title: "Test vectors: Social Insurance Number (SIN) (Canada)"
identifier: canada-social-insurance-number
version: 0.1.1
status: accepted
---

# Test vectors: Social Insurance Number (SIN) (Canada)

Every row is a test that an implementation MUST pass ([REQ-30](requirements.md#req-30),
[REQ-31](requirements.md#req-31)). The same vectors are in
[test-vectors.json](../test-vectors.json). Each comes from the reference implementation's
documentation and tests and is checked against it. Inputs are shown in backticks;
"(empty string)" is the empty string, and `\|` stands for a vertical bar.

## Worked examples

`Expected` is `Ok` (valid) or the error kind `validate(input)` reports. `Compact form` is
`compact(input)`.

| ID | Input | Expected | Compact form |
|---|---|---|---|
| <a id="tv-1"></a>TV-1 | `046 454 286` | `Ok` | `046454286` |
| <a id="tv-2"></a>TV-2 | `046 454 287` | `Checksum` | `046454287` |
| <a id="tv-3"></a>TV-3 | `046 454 28` | `Length` | `04645428` |
| <a id="tv-4"></a>TV-4 | `046 454 28A` | `Characters` | `04645428A` |
| <a id="tv-5"></a>TV-5 | `§46 454 286` | `Characters` | `§46454286` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `046 454 286` | `046454286` |
| <a id="cv-2"></a>CV-2 | `046 454 287` | `046454287` |
| <a id="cv-3"></a>CV-3 | `046 454 28` | `04645428` |
| <a id="cv-4"></a>CV-4 | `046 454 28A` | `04645428A` |
