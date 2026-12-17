// ==== canada-social-insurance-number
static E validate_compact(const char *s, size_t n) {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    E r = check_digits(s, n, (const size_t[]){9}, 1);
    if (r != E_OK) {
        return r;
    }
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return luhn_valid(s, n) ? E_OK : E_CHECKSUM;
}
// TESTS
static void test_checks_luhn_digit(void) {
    expect("046 454 286", E_OK);
    expect("046 454 287", E_CHECKSUM);
}
