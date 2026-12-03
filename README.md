# Social Insurance Number (SIN) (Canada)

Validate the **Social Insurance Number (SIN)** of **Canada** — Numéro d'assurance sociale (NAS) (Canada) across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Canada, ISO 3166 code `CA` |
| Identifier | Social Insurance Number (SIN) |
| Native name | Numéro d'assurance sociale (NAS) |
| Example | `046 454 286` (compact form `046454286`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9 temporary residents), the following seven digits are a serial number, and the final digit is a Luhn (Modulus-10) check digit over the first eight.

**Where to find it:** Printed on the paper SIN confirmation letter issued by Service Canada; required for federal benefits, tax filing, and employment records.

## Format and validation rules

**Format:** Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9 temporary residents), the following seven digits are a serial number, and the final digit is a Luhn (Modulus-10) check digit over the first eight.

**Rules:** Nine digits passing the Luhn check.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/canada-social-insurance-number-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/canada-social-insurance-number-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/canada-social-insurance-number-with-specifications/test-vectors.json)
- [Social Insurance Number](https://en.wikipedia.org/wiki/Social_Insurance_Number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`canada-social-insurance-number-c`](canada-social-insurance-number-c/) | [README](canada-social-insurance-number-c/README.md) | [spec](canada-social-insurance-number-c/spec/index.md) |
| C++ | [`canada-social-insurance-number-cpp`](canada-social-insurance-number-cpp/) | [README](canada-social-insurance-number-cpp/README.md) | [spec](canada-social-insurance-number-cpp/spec/index.md) |
| C# | [`canada-social-insurance-number-csharp`](canada-social-insurance-number-csharp/) | [README](canada-social-insurance-number-csharp/README.md) | [spec](canada-social-insurance-number-csharp/spec/index.md) |
| Elixir | [`canada-social-insurance-number-elixir`](canada-social-insurance-number-elixir/) | [README](canada-social-insurance-number-elixir/README.md) | [spec](canada-social-insurance-number-elixir/spec/index.md) |
| Go | [`canada-social-insurance-number-go`](canada-social-insurance-number-go/) | [README](canada-social-insurance-number-go/README.md) | [spec](canada-social-insurance-number-go/spec/index.md) |
| Java | [`canada-social-insurance-number-java`](canada-social-insurance-number-java/) | [README](canada-social-insurance-number-java/README.md) | [spec](canada-social-insurance-number-java/spec/index.md) |
| JavaScript | [`canada-social-insurance-number-javascript`](canada-social-insurance-number-javascript/) | [README](canada-social-insurance-number-javascript/README.md) | [spec](canada-social-insurance-number-javascript/spec/index.md) |
| Kotlin | [`canada-social-insurance-number-kotlin`](canada-social-insurance-number-kotlin/) | [README](canada-social-insurance-number-kotlin/README.md) | [spec](canada-social-insurance-number-kotlin/spec/index.md) |
| PHP | [`canada-social-insurance-number-php`](canada-social-insurance-number-php/) | [README](canada-social-insurance-number-php/README.md) | [spec](canada-social-insurance-number-php/spec/index.md) |
| Python | [`canada-social-insurance-number-python`](canada-social-insurance-number-python/) | [README](canada-social-insurance-number-python/README.md) | [spec](canada-social-insurance-number-python/spec/index.md) |
| Ruby | [`canada-social-insurance-number-ruby`](canada-social-insurance-number-ruby/) | [README](canada-social-insurance-number-ruby/README.md) | [spec](canada-social-insurance-number-ruby/spec/index.md) |
| Rust | [`canada-social-insurance-number-rust`](canada-social-insurance-number-rust/) | [README](canada-social-insurance-number-rust/README.md) | [spec](canada-social-insurance-number-rust/spec/index.md) |
| Swift | [`canada-social-insurance-number-swift`](canada-social-insurance-number-swift/) | [README](canada-social-insurance-number-swift/README.md) | [spec](canada-social-insurance-number-swift/spec/index.md) |
| TypeScript | [`canada-social-insurance-number-typescript`](canada-social-insurance-number-typescript/) | [README](canada-social-insurance-number-typescript/README.md) | [spec](canada-social-insurance-number-typescript/spec/index.md) |
| Zig | [`canada-social-insurance-number-zig`](canada-social-insurance-number-zig/) | [README](canada-social-insurance-number-zig/README.md) | [spec](canada-social-insurance-number-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
