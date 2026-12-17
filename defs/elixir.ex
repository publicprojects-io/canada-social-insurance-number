# ==== canada-social-insurance-number
defp validate_compact(s) do
  # A SIN is exactly nine digits; anything else is Characters or Length.
  with :ok <- check_digits(s, [9]) do
    # The ninth digit is a Luhn (ISO/IEC 7812-1) check over the whole number, so the full
    # nine-digit string must pass; a mismatch means a mistyped digit, reported as Checksum.
    if luhn_valid(s), do: :ok, else: {:error, :checksum}
  end
end
# TESTS
test "checks luhn digit" do
  expect("046 454 286", :ok)
  expect("046 454 287", :checksum)
end
