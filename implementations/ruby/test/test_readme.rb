# frozen_string_literal: true

# The README's code examples, run as tests so that the README cannot drift from the code. Each
# line "expression # => value" in the README is an assertion here. Generated from the same
# snippets as the README.

require "minitest/autorun"
require "publicprojects/canada_social_insurance_number"

class TestCanadaSocialInsuranceNumberReadme < Minitest::Test
  # README: Quick start.
  def test_quick_start
    # A well-formed value passes.
    assert_nil(PublicProjects::CanadaSocialInsuranceNumber.validate("046 454 286"))
    assert_equal(true, PublicProjects::CanadaSocialInsuranceNumber.valid?("046 454 286"))

    # A malformed value fails with the rule it broke.
    assert_equal(:characters, PublicProjects::CanadaSocialInsuranceNumber.validate("\u{a7}46 454 286"))
  end

  # README: 1. Validate what the user typed.
  def test_tutorial_1
    typed = "046 454 286"
    assert_nil(PublicProjects::CanadaSocialInsuranceNumber.validate(typed))
    assert_equal(true, PublicProjects::CanadaSocialInsuranceNumber.valid?(typed))
  end

  # README: 2. Tell the user what is wrong.
  def test_tutorial_2
    messages = {
      characters: "This number contains characters that are not allowed.",
      length: "This number has the wrong number of characters.",
      checksum: "This number looks mistyped: its check digit does not match.",
      date: "The date of birth in this number is not a real date.",
      structure: "This number does not follow the issuing rules."
    }

    error = PublicProjects::CanadaSocialInsuranceNumber.validate("\u{a7}46 454 286")
    assert_equal(:characters, error)
    assert_equal("This number contains characters that are not allowed.", messages.fetch(error))
  end

  # README: 3. Keep the validated value.
  def test_tutorial_3
    number = PublicProjects::CanadaSocialInsuranceNumber::Identifier.parse("046 454 286")
    assert_equal("046454286", number.value)
    assert_equal("046454286", number.to_s)
    assert_equal("stored 9 characters", "stored #{number.value.length} characters")
  end

  # README: 4. Normalize before storing.
  def test_tutorial_4
    assert_equal("046454286", PublicProjects::CanadaSocialInsuranceNumber.compact("046 454 286"))
  end

  # README: 5. Check many values at once.
  def test_tutorial_5
    inputs = ["046 454 286", "\u{a7}46 454 286", ""]
    assert_equal(["046 454 286"], inputs.select { |value| PublicProjects::CanadaSocialInsuranceNumber.valid?(value) })
    assert_equal(2, inputs.count { |value| PublicProjects::CanadaSocialInsuranceNumber.validate(value) })
  end

  # README: 6. Catch an invalid value.
  def test_tutorial_6
    error =
      begin
        PublicProjects::CanadaSocialInsuranceNumber::Identifier.parse("\u{a7}46 454 286")
      rescue PublicProjects::CanadaSocialInsuranceNumber::Error => e
        e
      end
    assert_equal(:characters, error.kind)
    assert_equal("characters that cannot appear in this identifier", error.message)
    assert_equal("characters that cannot appear in this identifier", PublicProjects::CanadaSocialInsuranceNumber.describe(:characters))

    assert_nil(PublicProjects::CanadaSocialInsuranceNumber::Identifier.try_parse("\u{a7}46 454 286"))
  end
end
