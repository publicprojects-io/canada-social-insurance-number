// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.canada_social_insurance_number;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class CanadaSocialInsuranceNumberReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "046 454 286";
        if (CanadaSocialInsuranceNumber.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(CanadaSocialInsuranceNumber.isValid(typed));
    }

    /** README: 2. Tell the user what is wrong */
    @Test
    void tutorial2() {
        java.util.function.Function<ErrorKind, String> message = error -> switch (error) {
                case CHARACTERS -> "This number contains characters that are not allowed.";
                case LENGTH -> "This number has the wrong number of characters.";
                case CHECKSUM -> "This number looks mistyped: its check digit does not match.";
                case DATE -> "The date of birth in this number is not a real date.";
                case STRUCTURE -> "This number does not follow the issuing rules.";
        };

        Optional<ErrorKind> error = CanadaSocialInsuranceNumber.validate("\u00a746 454 286");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        CanadaSocialInsuranceNumber id = CanadaSocialInsuranceNumber.parse("046 454 286");
        assertEquals("046454286", id.value());
        assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("046454286", CanadaSocialInsuranceNumber.compact("046 454 286"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("046 454 286", "\u00a746 454 286", "");
        List<String> accepted = inputs.stream().filter(CanadaSocialInsuranceNumber::isValid).toList();
        assertEquals(List.of("046 454 286"), accepted);

        long problems = inputs.stream().map(CanadaSocialInsuranceNumber::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> CanadaSocialInsuranceNumber.parse("\u00a746 454 286"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(CanadaSocialInsuranceNumber.tryParse("\u00a746 454 286").isEmpty());
    }
}
