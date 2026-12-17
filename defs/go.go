// ==== canada-social-insurance-number
func validateCompact(s string) ErrorKind {
	// A SIN is exactly nine digits; anything else is Characters or Length.
	if e := checkDigits(s, 9); e != none {
		return e
	}
	// The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
	// nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
	if luhnValid(s) {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksLuhnDigit(t *testing.T) {
	expect(t, "046 454 286", none)
	expect(t, "046 454 287", Checksum)
}
