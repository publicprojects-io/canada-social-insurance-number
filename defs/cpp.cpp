// ==== canada-social-insurance-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    if (luhn_valid(s)) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_luhn_digit() {
    expect("046 454 286", std::nullopt);
    expect("046 454 287", error_kind::checksum);
}
