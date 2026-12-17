// ==== canada-social-insurance-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // A SIN is exactly nine digits; anything else is Characters or Length.
    if (checkDigits(s, &.{9})) |e| return e;
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    if (luhnValid(s)) return null;
    return .checksum;
}
// TESTS
test "checks_luhn_digit" {
    try expect("046 454 286", null);
    try expect("046 454 287", .checksum);
}
