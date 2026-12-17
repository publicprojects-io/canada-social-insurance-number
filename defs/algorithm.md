## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [9])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 9, else report
   `Length`.
2. **Luhn check.** The whole nine-digit string, the ninth digit being the check digit, must pass
   `luhn_valid(s)` (ISO/IEC 7812-1), else report `Checksum`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [9])                       # Characters, Length
    if not luhn_valid(s):
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`, whatever the length.
- There is no rule on the first digit; any nine digits passing Luhn are accepted (for example
  `000000000`).
