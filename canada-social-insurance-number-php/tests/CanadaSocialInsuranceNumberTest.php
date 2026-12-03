<?php

declare(strict_types=1);

namespace PublicProjects\CanadaSocialInsuranceNumber\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\CanadaSocialInsuranceNumber\ErrorKind;
use PublicProjects\CanadaSocialInsuranceNumber\IdentifierException;
use PublicProjects\CanadaSocialInsuranceNumber\CanadaSocialInsuranceNumber;

final class CanadaSocialInsuranceNumberTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['046 454 286', null],
            ['046 454 287', ErrorKind::Checksum],
            ['046 454 28', ErrorKind::Length],
            ['046 454 28A', ErrorKind::Characters],
            ['§46 454 286', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, CanadaSocialInsuranceNumber::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('046 454 286', null);
        self::assertTrue(CanadaSocialInsuranceNumber::isValid('046 454 286'));
        $id = CanadaSocialInsuranceNumber::parse('046 454 286');
        self::assertSame(CanadaSocialInsuranceNumber::compact('046 454 286'), $id->value());
        self::assertSame('046454286', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = CanadaSocialInsuranceNumber::tryParse('046 454 286');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(CanadaSocialInsuranceNumber::parse(CanadaSocialInsuranceNumber::compact('046 454 286'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"046454286"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, CanadaSocialInsuranceNumber::isValid($value));
        if ($expected === null) {
            self::assertSame(CanadaSocialInsuranceNumber::compact($value), CanadaSocialInsuranceNumber::parse($value)->value());
        } else {
            try {
                CanadaSocialInsuranceNumber::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(CanadaSocialInsuranceNumber::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = CanadaSocialInsuranceNumber::compact($value);
        self::assertSame($once, CanadaSocialInsuranceNumber::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '046 454 286', -1, PREG_SPLIT_NO_EMPTY);
        self::assertIsArray($chars);
        $n = count($chars);
        $values = [];
        for ($i = 0; $i < $n; $i++) {
            foreach (['é', '€', '𝟘', "\0", 'a', 'Z', '-', ' '] as $replacement) {
                $copy = $chars;
                $copy[$i] = $replacement;
                $values[] = implode('', $copy);
            }
        }
        for ($i = 0; $i + 1 < $n; $i++) {
            foreach (['é', 'ß', 'Ñ', '𝟘'] as $replacement) {
                $values[] = implode('', array_slice($chars, 0, $i)) . $replacement . implode('', array_slice($chars, $i + 2));
            }
        }
        for ($k = 0; $k < 40; $k++) {
            foreach (['0', '9', 'A', 'é', '€', '§'] as $c) {
                $values[] = str_repeat($c, $k);
            }
        }
        // Invalid UTF-8 is a PHP string too.
        $values[] = "\xff\xfe";
        foreach ($values as $value) {
            $result = CanadaSocialInsuranceNumber::validate($value);
            self::assertSame($result === null, CanadaSocialInsuranceNumber::isValid($value));
            $once = CanadaSocialInsuranceNumber::compact($value);
            self::assertSame($once, CanadaSocialInsuranceNumber::compact($once));
            self::assertSame($result, CanadaSocialInsuranceNumber::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§46 454 286', ErrorKind::Characters);
        try {
            CanadaSocialInsuranceNumber::parse('§46 454 286');
            self::fail('parse accepted an invalid value');
        } catch (IdentifierException $e) {
            self::assertSame(ErrorKind::Characters, $e->kind());
            self::assertSame(ErrorKind::Characters->description(), $e->getMessage());
            self::assertStringNotContainsString('§', $e->getMessage());
        }
        self::assertSame('the check digit or check letter does not match', ErrorKind::Checksum->description());
        self::assertSame(
            [ErrorKind::Characters, ErrorKind::Length, ErrorKind::Checksum, ErrorKind::Date, ErrorKind::Structure],
            ErrorKind::cases(),
        );
        foreach (ErrorKind::cases() as $kind) {
            self::assertSame($kind->name, $kind->value);
        }
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    public function testChecksLuhnDigit(): void
    {
        $this->expect('046 454 286', null);
        $this->expect('046 454 287', ErrorKind::Checksum);
    }
}
