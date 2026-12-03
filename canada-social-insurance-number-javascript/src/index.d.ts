/**
 * # Social Insurance Number (SIN) — Canada
 *
 * Validate the Social Insurance Number (SIN) of Canada (Numéro d'assurance sociale (NAS)).
 *
 * Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes
 * the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9
 * temporary residents), the following seven digits are a serial number, and the final digit is a
 * Luhn (Modulus-10) check digit over the first eight.
 *
 * **Where to find it:** Printed on the paper SIN confirmation letter issued by Service Canada;
 * required for federal benefits, tax filing, and employment records.
 *
 * | | |
 * |---|---|
 * | Country | Canada (Canada), ISO 3166 code `CA` |
 * | Identifier | Social Insurance Number (SIN) |
 * | Native name | Numéro d'assurance sociale (NAS) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes
 * the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9
 * temporary residents), the following seven digits are a serial number, and the final digit is a
 * Luhn (Modulus-10) check digit over the first eight.
 *
 * ## Validation rules
 *
 * Nine digits passing the Luhn check.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, CanadaSocialInsuranceNumber } from "@publicprojects/canada-social-insurance-number-with-javascript";
 *
 * validate("046 454 286"); // { valid: true }
 * CanadaSocialInsuranceNumber.parse("046 454 286").value; // "046454286"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `canada-social-insurance-number`: same
 * rules, same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * @packageDocumentation
 */

/**
 * The rule an identifier broke. The kinds are the same in every identifier package of this
 * family, and match the Rust crates' `Error` variants.
 */
export type ErrorKind = "Characters" | "Length" | "Checksum" | "Date" | "Structure";

/** The result of {@link validate}: valid, or invalid with the first rule broken. */
export type ValidationResult =
    | { readonly valid: true }
    | { readonly valid: false; readonly error: ErrorKind };

/**
 * A short lower-case description of each {@link ErrorKind}, the same text as the Rust crate's
 * `Display`. It never contains any part of the input.
 */
export declare const ERROR_MESSAGES: {
    readonly Characters: "characters that cannot appear in this identifier";
    readonly Length: "the wrong number of characters";
    readonly Checksum: "the check digit or check letter does not match";
    readonly Date: "an embedded date that is not a real calendar date";
    readonly Structure: "a structural rule of the scheme is broken";
};

/**
 * Thrown by {@link CanadaSocialInsuranceNumber.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 */
export declare class IdentifierError extends Error {
    /** The rule the value broke. */
    readonly kind: ErrorKind;
    /** @param kind - The rule the value broke. */
    constructor(kind: ErrorKind);
}

/**
 * Validates a Social Insurance Number (SIN) (Canada): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("046 454 286"); // { valid: true }
 * validate("§46 454 286"); // { valid: false, error: "Characters" }
 * ```
 */
export declare function validate(value: string): ValidationResult;

/**
 * True when {@link validate} accepts the identifier.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 */
export declare function isValid(value: string): boolean;

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("046 454 286"); // "046454286"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Social Insurance Number (SIN) (Canada) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link CanadaSocialInsuranceNumber.parse} or {@link CanadaSocialInsuranceNumber.tryParse}.
 */
export declare class CanadaSocialInsuranceNumber {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): CanadaSocialInsuranceNumber;
    /**
     * Like {@link CanadaSocialInsuranceNumber.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): CanadaSocialInsuranceNumber | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
