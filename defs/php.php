// ==== canada-social-insurance-number
private static function validateCompact(string $s): ?ErrorKind
{
    // A SIN is exactly nine digits; anything else is Characters or Length.
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return self::luhnValid($s) ? null : ErrorKind::Checksum;
}
// TESTS
public function testChecksLuhnDigit(): void
{
    $this->expect('046 454 286', null);
    $this->expect('046 454 287', ErrorKind::Checksum);
}
