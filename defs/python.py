# ==== canada-social-insurance-number
def _validate_compact(s: str) -> ErrorKind | None:
    # A SIN is exactly nine digits; anything else is Characters or Length.
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    # nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return None if _luhn_valid(s) else ErrorKind.CHECKSUM
# TESTS
def test_checks_luhn_digit() -> None:
    expect("046 454 286", None)
    expect("046 454 287", ErrorKind.CHECKSUM)
