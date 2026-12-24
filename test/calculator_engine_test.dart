import 'package:flutter_test/flutter_test.dart';
import 'package:spiritual_calculator/logic/calculator_engine.dart';

void main() {
  group('CalculatorEngine', () {
    test('handles basic arithmetic operations', () {
      final engine = CalculatorEngine();
      engine.pressDigit('1');
      engine.pressDigit('2');
      engine.pressOperator('+');
      engine.pressDigit('8');
      final record = engine.pressEquals();

      expect(record, isNotNull);
      expect(record!.expression, '12 + 8');
      expect(record.result, '20');
      expect(engine.displayValue, '20');
    });

    test('respects operator precedence and parentheses', () {
      final engine = CalculatorEngine();
      // 2 + 3 × 4 = 14
      engine.pressDigit('2');
      engine.pressOperator('+');
      engine.pressDigit('3');
      engine.pressOperator('×');
      engine.pressDigit('4');
      final rec1 = engine.pressEquals();
      expect(rec1!.result, '14');

      // (2 + 3) × 4 = 20
      engine.pressClear();
      engine.pressOpenParen();
      engine.pressDigit('2');
      engine.pressOperator('+');
      engine.pressDigit('3');
      engine.pressCloseParen();
      expect(engine.displayValue, '5');
      engine.pressOperator('×');
      engine.pressDigit('4');
      final rec2 = engine.pressEquals();
      expect(rec2!.result, '20');

      // Ans + 5 = 25
      engine.pressAns();
      engine.pressOperator('+');
      engine.pressDigit('5');
      final rec3 = engine.pressEquals();
      expect(rec3!.result, '25');
    });

    test('handles chained operations and floating point cleanup', () {
      final engine = CalculatorEngine();
      engine.pressDigit('0');
      engine.pressDecimal();
      engine.pressDigit('1');
      engine.pressOperator('+');
      engine.pressDigit('0');
      engine.pressDecimal();
      engine.pressDigit('2');
      final record = engine.pressEquals();

      expect(record!.result, '0.3');
      expect(engine.displayValue, '0.3');

      engine.pressOperator('×');
      engine.pressDigit('1');
      engine.pressDigit('0');
      final record2 = engine.pressEquals();
      expect(record2!.result, '3');
    });

    test('handles division by zero safely and recovers on next digit', () {
      final engine = CalculatorEngine();
      engine.pressDigit('9');
      engine.pressOperator('÷');
      engine.pressDigit('0');
      final record = engine.pressEquals();

      expect(record, isNull);
      expect(engine.hasError, isTrue);
      expect(engine.displayValue, CalculatorEngine.divideByZeroMessage);

      engine.pressDigit('5');
      expect(engine.hasError, isFalse);
      expect(engine.displayValue, '5');
    });

    test('handles toggle sign, percent, and digit-by-digit backspace', () {
      final engine = CalculatorEngine();
      engine.pressDigit('2');
      engine.pressDigit('0');
      engine.pressDigit('0');
      engine.pressOperator('+');
      engine.pressDigit('1');
      engine.pressDigit('0');
      engine.pressPercent();
      expect(engine.displayValue, '20');

      final record = engine.pressEquals();
      expect(record!.result, '220');

      engine.pressToggleSign();
      expect(engine.displayValue, '-220');

      engine.pressClear();
      engine.pressDigit('4');
      engine.pressDigit('5');
      engine.pressDigit('6');
      engine.pressBackspace();
      expect(engine.displayValue, '45');
      engine.pressBackspace();
      expect(engine.displayValue, '4');
      engine.pressBackspace();
      expect(engine.displayValue, '0');
    });

    test('handles scientific functions in DEG and RAD modes', () {
      final engine = CalculatorEngine();

      // sin(30°) = 0.5
      engine.pressDigit('3');
      engine.pressDigit('0');
      final sinRecord = engine.applyScientificUnary('sin');
      expect(sinRecord, isNotNull);
      expect(sinRecord!.result, '0.5');
      expect(engine.displayValue, '0.5');

      // cos(90°) = 0 (snapped cleanly)
      engine.pressClear();
      engine.pressDigit('9');
      engine.pressDigit('0');
      final cosRecord = engine.applyScientificUnary('cos');
      expect(cosRecord!.result, '0');

      // √(144) = 12
      engine.pressClear();
      engine.pressDigit('1');
      engine.pressDigit('4');
      engine.pressDigit('4');
      final sqrtRecord = engine.applyScientificUnary('sqrt');
      expect(sqrtRecord!.result, '12');

      // 2 ^ 8 = 256
      engine.pressClear();
      engine.pressDigit('2');
      engine.pressOperator('^');
      engine.pressDigit('8');
      final powRecord = engine.pressEquals();
      expect(powRecord!.result, '256');

      // 5! = 120
      engine.pressClear();
      engine.pressDigit('5');
      final factRecord = engine.applyScientificUnary('fact');
      expect(factRecord!.result, '120');

      // log(100) = 2
      engine.pressClear();
      engine.pressDigit('1');
      engine.pressDigit('0');
      engine.pressDigit('0');
      final logRecord = engine.applyScientificUnary('log');
      expect(logRecord!.result, '2');

      // Switch to RAD: cos(π) = -1
      engine.toggleAngleMode();
      expect(engine.angleMode, AngleMode.rad);
      engine.pressConstant('π');
      final radCos = engine.applyScientificUnary('cos');
      expect(radCos!.result, '-1');
    });

    test('handles Casio/Google scientific extensions: hyp, nCr, nPr, nth root, EXP, abs, rand, memory', () {
      final engine = CalculatorEngine();

      // Hyperbolic: cosh(0) = 1, sinh(0) = 0
      engine.applyScientificUnary('cosh');
      expect(engine.displayValue, '1');
      engine.pressClear();
      engine.applyScientificUnary('sinh');
      expect(engine.displayValue, '0');

      // Combinatorics: 5 nCr 2 = 10, 5 nPr 2 = 20
      engine.pressClear();
      engine.pressDigit('5');
      engine.pressOperator('C');
      engine.pressDigit('2');
      expect(engine.pressEquals()!.result, '10');

      engine.pressClear();
      engine.pressDigit('5');
      engine.pressOperator('P');
      engine.pressDigit('2');
      expect(engine.pressEquals()!.result, '20');

      // nth root: 27 ʸ√ 3 = 3
      engine.pressClear();
      engine.pressDigit('2');
      engine.pressDigit('7');
      engine.pressOperator('ʸ√');
      engine.pressDigit('3');
      expect(engine.pressEquals()!.result, '3');

      // EXP: 2 EXP 5 + 1 = 200001
      engine.pressClear();
      engine.pressDigit('2');
      engine.pressExp();
      engine.pressDigit('5');
      engine.pressOperator('+');
      engine.pressDigit('1');
      expect(engine.pressEquals()!.result, '200,001');

      // Abs: |-15| = 15
      engine.pressClear();
      engine.pressDigit('1');
      engine.pressDigit('5');
      engine.pressToggleSign();
      expect(engine.applyScientificUnary('abs')!.result, '15');

      // Memory: M+ 10, M- 3, MR -> 7, MC -> hasMemory false
      engine.pressClear();
      engine.pressDigit('1');
      engine.pressDigit('0');
      engine.pressMemory('M+');
      expect(engine.hasMemory, isTrue);
      engine.pressClear();
      engine.pressDigit('3');
      engine.pressMemory('M-');
      engine.pressClear();
      engine.pressMemory('MR');
      expect(engine.displayValue, '7');
      engine.pressMemory('MC');
      expect(engine.hasMemory, isFalse);

      // Random number in [0, 1)
      engine.pressConstant('rand');
      final randVal = double.parse(engine.rawDisplayValue);
      expect(randVal, greaterThanOrEqualTo(0.0));
      expect(randVal, lessThan(1.0));
    });

    test('handles scientific domain errors safely', () {
      final engine = CalculatorEngine();

      // √(-4) -> Error
      engine.pressDigit('4');
      engine.pressToggleSign();
      engine.applyScientificUnary('sqrt');
      expect(engine.hasError, isTrue);

      // log(0) -> Error
      engine.pressClear();
      engine.applyScientificUnary('log');
      expect(engine.hasError, isTrue);

      // 1/0 -> divideByZeroMessage
      engine.pressClear();
      engine.applyScientificUnary('inv');
      expect(engine.hasError, isTrue);
      expect(engine.displayValue, CalculatorEngine.divideByZeroMessage);

      // acosh(0.5) -> Error
      engine.pressClear();
      engine.pressDigit('0');
      engine.pressDecimal();
      engine.pressDigit('5');
      engine.applyScientificUnary('acosh');
      expect(engine.hasError, isTrue);
    });
  });
}
