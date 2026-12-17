// ==== canada-social-insurance-number
// EXAMPLE: "046 454 286"
/// Nine digits passing the Luhn check.
fn validate_compact(s: &str) -> Result<(), E> {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    check_digits(s, &[9])?;
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    if luhn_valid(s) { Ok(()) } else { Err(E::Checksum) }
}
// TESTS
#[test]
fn checks_luhn_digit() {
    assert_eq!(validate("046 454 286"), Ok(()));
    assert_eq!(validate("046 454 287"), Err(E::Checksum));
}
