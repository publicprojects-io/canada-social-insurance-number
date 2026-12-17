# ==== canada-social-insurance-number
def validate_compact(s)
  # A SIN is exactly nine digits; anything else is Characters or Length.
  shape = check_digits(s, 9)
  return shape if shape

  # The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
  # nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
  luhn_valid(s) ? nil : :checksum
end
# TESTS
def test_checks_luhn_digit
  assert_kind "046 454 286", nil
  assert_kind "046 454 287", :checksum
end
