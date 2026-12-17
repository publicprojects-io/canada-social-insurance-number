// ==== canada-social-insurance-number
private fun validateCompact(s: String): ErrorKind? {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    checkDigits(s, 9)?.let { return it }
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return if (luhnValid(s)) null else ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksLuhnDigit() {
    expect("046 454 286", null)
    expect("046 454 287", ErrorKind.CHECKSUM)
}
