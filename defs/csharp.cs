// ==== canada-social-insurance-number
private static E? ValidateCompact(string s)
{
    // A SIN is exactly nine digits; anything else is Characters or Length.
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    // nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    return LuhnValid(s) ? null : E.Checksum;
}
// TESTS
/// <summary>Checks luhn digit.</summary>
[Fact]
public void ChecksLuhnDigit()
{
    Assert.Null(Id.Validate("046 454 286"));
    Assert.Equal(E.Checksum, Id.Validate("046 454 287"));
}
