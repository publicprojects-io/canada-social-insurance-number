/**
 * Validate the Social Insurance Number (SIN) of Canada (Numéro d'assurance sociale (NAS)).
 *
 * <p>Nine digits, usually displayed in three groups of three (NNN NNN NNN). The leading digit denotes
 * the region of registration (1 Atlantic, 2-3 Quebec, 4-5 Ontario, 6 Prairies, 7 Pacific, 9
 * temporary residents), the following seven digits are a serial number, and the final digit is a
 * Luhn (Modulus-10) check digit over the first eight.
 *
 * <p>Nine digits passing the Luhn check.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code canada-social-insurance-number}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.canada_social_insurance_number;
