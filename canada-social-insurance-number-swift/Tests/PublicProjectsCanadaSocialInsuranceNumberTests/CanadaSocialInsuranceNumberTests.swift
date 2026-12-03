import Foundation
import XCTest
import PublicProjectsCanadaSocialInsuranceNumber

final class CanadaSocialInsuranceNumberTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("046 454 286", nil),
        ("046 454 287", .checksum),
        ("046 454 28", .length),
        ("046 454 28A", .characters),
        ("§46 454 286", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(CanadaSocialInsuranceNumber.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("046 454 286", nil)
        XCTAssertTrue(CanadaSocialInsuranceNumber.isValid("046 454 286"))
        let id = try CanadaSocialInsuranceNumber.parse("046 454 286")
        sameBytes(id.value, CanadaSocialInsuranceNumber.compact("046 454 286"))
        sameBytes(id.value, "046454286")
        sameBytes(id.description, id.value)
        XCTAssertEqual(CanadaSocialInsuranceNumber("046 454 286"), id)
        XCTAssertEqual(CanadaSocialInsuranceNumber(id.description), id)
        XCTAssertEqual(try CanadaSocialInsuranceNumber.parse(CanadaSocialInsuranceNumber.compact("046 454 286")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try CanadaSocialInsuranceNumber.parse(CanadaSocialInsuranceNumber.compact("046 454 286"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"046454286\"]")
        XCTAssertEqual(try JSONDecoder().decode([CanadaSocialInsuranceNumber].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([CanadaSocialInsuranceNumber].self, from: Data("[\"§46 454 286\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(CanadaSocialInsuranceNumber.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(CanadaSocialInsuranceNumber(value) == nil, want != nil)
            do {
                let id = try CanadaSocialInsuranceNumber.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, CanadaSocialInsuranceNumber.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = CanadaSocialInsuranceNumber.compact(value)
            sameBytes(CanadaSocialInsuranceNumber.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("046 454 286".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = CanadaSocialInsuranceNumber.validate(value)
                _ = CanadaSocialInsuranceNumber.compact(value)
                _ = CanadaSocialInsuranceNumber(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = CanadaSocialInsuranceNumber.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = CanadaSocialInsuranceNumber.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = CanadaSocialInsuranceNumber.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = CanadaSocialInsuranceNumber.validate("§46 454 286")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksLuhnDigit() {
        expect("046 454 286", nil)
        expect("046 454 287", .checksum)
    }
}
