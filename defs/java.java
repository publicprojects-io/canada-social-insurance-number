// ==== canada-social-insurance-number
private static ErrorKind validateCompact(String s) {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    ErrorKind shape = checkDigits(s, 9);
    if (shape != null) {
        return shape;
    }
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return luhnValid(s) ? null : ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksLuhnDigit() {
    expect("046 454 286", null);
    expect("046 454 287", ErrorKind.CHECKSUM);
}
