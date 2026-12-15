import 'package:calculator_app/calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Calculator calculator;
  setUp(() => calculator = Calculator());

  test('chains operations left to right and shows running totals', () {
    calculator.digit(2);
    calculator.selectOperation(Operation.add);
    expect(calculator.display, '2');
    calculator.digit(3);
    expect(calculator.display, '3');
    calculator.selectOperation(Operation.multiply);
    expect(calculator.display, '5');
    expect(calculator.accumulator, 5);
    calculator.digit(4);
    calculator.equals();
    expect(calculator.display, '20');
    expect(calculator.finished, isTrue);
    expect(calculator.pending, isNull);
  });

  test('repeated operator replaces the pending operation', () {
    calculator.digit(9);
    calculator.selectOperation(Operation.add);
    calculator.selectOperation(Operation.multiply);
    expect(calculator.display, '9');
    expect(calculator.pending, Operation.multiply);
    calculator.digit(2);
    calculator.equals();
    expect(calculator.display, '18');
  });

  test('equals while awaiting an operand is ignored', () {
    calculator.digit(7);
    calculator.selectOperation(Operation.add);
    calculator.equals();
    expect(calculator.display, '7');
    expect(calculator.pending, Operation.add);
    expect(calculator.awaitingOperand, isTrue);
    calculator.digit(2);
    calculator.equals();
    expect(calculator.display, '9');
  });

  test('digit after equals starts a new calculation', () {
    calculator.digit(8);
    calculator.selectOperation(Operation.subtract);
    calculator.digit(3);
    calculator.equals();
    expect(calculator.display, '5');
    calculator.digit(4);
    calculator.digit(2);
    expect(calculator.display, '42');
    expect(calculator.accumulator, isNull);
    expect(calculator.pending, isNull);
  });

  test('AC resets every part of a pending calculation', () {
    calculator.digit(8);
    calculator.selectOperation(Operation.multiply);
    calculator.digit(4);
    calculator.clear();
    expect(calculator.display, '0');
    expect(calculator.accumulator, isNull);
    expect(calculator.pending, isNull);
    expect(calculator.awaitingOperand, isFalse);
    expect(calculator.finished, isFalse);
    expect(calculator.error, isNull);
    calculator.digit(2);
    calculator.selectOperation(Operation.add);
    calculator.digit(3);
    calculator.equals();
    expect(calculator.display, '5');
  });

  test(
    'AC prevents a stale accumulator from affecting the next calculation',
    () {
      calculator.digit(1);
      calculator.digit(0);
      calculator.selectOperation(Operation.add);
      calculator.clear();
      calculator.digit(5);
      calculator.selectOperation(Operation.multiply);
      calculator.digit(2);
      calculator.equals();
      expect(calculator.display, '10');
    },
  );

  test('equals after a result leaves the result unchanged', () {
    calculator.digit(6);
    calculator.selectOperation(Operation.add);
    calculator.digit(4);
    calculator.equals();
    calculator.equals();
    expect(calculator.display, '10');
  });

  test('division and subtraction support non-integer and negative results', () {
    calculator.digit(3);
    calculator.selectOperation(Operation.divide);
    calculator.digit(2);
    calculator.equals();
    expect(calculator.display, '1.5');
    calculator.clear();
    calculator.digit(2);
    calculator.selectOperation(Operation.subtract);
    calculator.digit(5);
    calculator.equals();
    expect(calculator.display, '-3');
  });

  test('division by zero explains recovery and a digit clears the error', () {
    calculator.digit(6);
    calculator.selectOperation(Operation.divide);
    calculator.digit(0);
    calculator.equals();
    expect(calculator.display, 'Error');
    expect(calculator.error, contains('zero'));
    expect(calculator.pending, isNull);
    calculator.digit(3);
    expect(calculator.display, '3');
    expect(calculator.error, isNull);
  });

  test('division by zero is also caught when another operator is selected', () {
    calculator.digit(6);
    calculator.selectOperation(Operation.divide);
    calculator.digit(0);
    calculator.selectOperation(Operation.add);
    expect(calculator.error, contains('zero'));
    calculator.clear();
    expect(calculator.display, '0');
  });
}
