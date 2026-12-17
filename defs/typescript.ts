// ==== canada-social-insurance-number
function validateCompact(s: string): ErrorKind | null {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    const e = checkDigits(s, [9]);
    if (e) return e;
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return luhnValid(s) ? null : "Checksum";
}
// TESTS
test("checks luhn digit", () => {
    expect(validate("046 454 286")).toEqual({ valid: true });
    expect(validate("046 454 287")).toEqual({ valid: false, error: "Checksum" });
});
