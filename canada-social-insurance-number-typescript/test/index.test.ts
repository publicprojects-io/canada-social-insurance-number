import { describe, expect, test } from "vitest";

import { compact, ERROR_MESSAGES, IdentifierError, isValid, validate, CanadaSocialInsuranceNumber, type ValidationResult } from "../src/index.js";

/** Every worked example in spec/index.md, with its documented result. */
const WORKED: ReadonlyArray<readonly [string, ValidationResult]> = [
    ["046 454 286", { valid: true }],
    ["046 454 287", { valid: false, error: "Checksum" }],
    ["046 454 28", { valid: false, error: "Length" }],
    ["046 454 28A", { valid: false, error: "Characters" }],
    ["§46 454 286", { valid: false, error: "Characters" }],
];

describe("@publicprojects/canada-social-insurance-number-with-typescript", () => {
    test("the documented example is valid, and every constructor agrees with validate", () => {
        expect(validate("046 454 286")).toEqual({ valid: true });
        expect(isValid("046 454 286")).toBe(true);
        const id = CanadaSocialInsuranceNumber.parse("046 454 286");
        expect(id.value).toBe(compact("046 454 286"));
        expect(id.value).toBe("046454286");
        expect(String(id)).toBe(id.value);
        expect(JSON.parse(JSON.stringify(id))).toBe(id.value);
        expect(CanadaSocialInsuranceNumber.tryParse("046 454 286")?.equals(id)).toBe(true);
        expect(id.equals(id)).toBe(true);
        expect(id.equals(CanadaSocialInsuranceNumber.parse(compact("046 454 286")))).toBe(true);
        expect(id.equals(null)).toBe(false);
        expect(id.equals(undefined)).toBe(false);
        expect(id.equals(id.value)).toBe(false);
        expect(id.equals({})).toBe(false);
    });

    test.each(WORKED)("worked example %j", (value, expected) => {
        expect(validate(value)).toEqual(expected);
        expect(isValid(value)).toBe(expected.valid);
        if (expected.valid) {
            expect(CanadaSocialInsuranceNumber.parse(value).value).toBe(compact(value));
        } else {
            expect(() => CanadaSocialInsuranceNumber.parse(value)).toThrow(IdentifierError);
            try {
                CanadaSocialInsuranceNumber.parse(value);
            } catch (error) {
                expect((error as IdentifierError).kind).toBe(expected.error);
            }
            expect(CanadaSocialInsuranceNumber.tryParse(value)).toBeUndefined();
        }
    });

    test("compact is idempotent, and validating a value or its compact form agrees", () => {
        for (const [value] of WORKED) {
            const once = compact(value);
            expect(compact(once)).toBe(once);
            expect(validate(once)).toEqual(validate(value));
        }
    });

    test("validation is total: no string throws", () => {
        const example = [..."046 454 286"];
        for (let i = 0; i < example.length; i++) {
            for (const replacement of ["é", "€", "𝟘", "\u0000", "a", "Z", "-", " "]) {
                const chars = [...example];
                chars[i] = replacement;
                expect(() => validate(chars.join(""))).not.toThrow();
                expect(() => compact(chars.join(""))).not.toThrow();
            }
        }
        for (let i = 0; i + 1 < example.length; i++) {
            for (const replacement of ["é", "ß", "Ñ"]) {
                const chars = [...example];
                chars.splice(i, 2, replacement);
                expect(() => validate(chars.join(""))).not.toThrow();
            }
        }
        for (let n = 0; n < 40; n++) {
            for (const c of ["0", "9", "A", "é", "€", "§"]) {
                expect(() => validate(c.repeat(n))).not.toThrow();
            }
        }
        expect(() => validate("\ud800" + "046 454 286")).not.toThrow();
    });

    test("errors name the rule and never echo the input", () => {
        const result = validate("§46 454 286");
        expect(result).toEqual({ valid: false, error: "Characters" });
        expect(() => CanadaSocialInsuranceNumber.parse("§46 454 286")).toThrow(IdentifierError);
        try {
            CanadaSocialInsuranceNumber.parse("§46 454 286");
        } catch (error) {
            expect(error).toBeInstanceOf(IdentifierError);
            expect((error as IdentifierError).kind).toBe("Characters");
            expect((error as IdentifierError).message).toBe(ERROR_MESSAGES.Characters);
            expect((error as IdentifierError).message).not.toContain("§");
        }
        expect(CanadaSocialInsuranceNumber.tryParse("§46 454 286")).toBeUndefined();
        expect(ERROR_MESSAGES.Checksum).toBe("the check digit or check letter does not match");
        expect(Object.isFrozen(ERROR_MESSAGES)).toBe(true);
    });

    test("a value that is not a string is a programming error", () => {
        expect(() => validate(42 as unknown as string)).toThrow(/^validate:/);
        expect(() => isValid(42 as unknown as string)).toThrow(/^isValid:/);
        expect(() => compact(null as unknown as string)).toThrow(/^compact:/);
        expect(() => CanadaSocialInsuranceNumber.parse(undefined as unknown as string)).toThrow(/^CanadaSocialInsuranceNumber\.parse:/);
        expect(() => CanadaSocialInsuranceNumber.tryParse(undefined as unknown as string)).toThrow(/^CanadaSocialInsuranceNumber\.tryParse:/);
    });
});

describe("@publicprojects/canada-social-insurance-number-with-typescript: scheme-specific cases", () => {
    test("checks luhn digit", () => {
        expect(validate("046 454 286")).toEqual({ valid: true });
        expect(validate("046 454 287")).toEqual({ valid: false, error: "Checksum" });
    });
});
