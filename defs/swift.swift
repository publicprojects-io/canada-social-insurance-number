// ==== canada-social-insurance-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    if let e = checkDigits(s, 9) {
        return e
    }
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return luhnValid(s) ? nil : .checksum
}
// TESTS
func testChecksLuhnDigit() {
    expect("046 454 286", nil)
    expect("046 454 287", .checksum)
}
