/// Operators are applied as soon as the next operator is selected.
enum Operation {
  add('+'),
  subtract('−'),
  multiply('×'),
  divide('÷');

  const Operation(this.symbol);
  final String symbol;
}

/// The input state for a left-to-right calculator.
class Calculator {
  String _input = '0';
  double? _accumulator;
  Operation? _pending;
  bool _awaitingOperand = false;
  bool _finished = false;
  String? _error;

  String get display => _error == null ? _input : 'Error';
  String? get error => _error;
  double? get accumulator => _accumulator;
  Operation? get pending => _pending;
  bool get awaitingOperand => _awaitingOperand;
  bool get finished => _finished;

  String get status {
    if (_error != null) return 'Calculation paused';
    if (_pending != null) {
      final prefix = '${_format(_accumulator!)} ${_pending!.symbol}';
      return _awaitingOperand ? '$prefix  …' : '$prefix $_input';
    }
    return _finished ? 'Result' : 'Ready';
  }

  void clear() {
    _input = '0';
    _accumulator = null;
    _pending = null;
    _awaitingOperand = false;
    _finished = false;
    _error = null;
  }

  void digit(int digit) {
    if (digit < 0 || digit > 9) {
      throw ArgumentError.value(digit, 'digit', 'Must be between 0 and 9');
    }
    if (_error != null || _finished) clear();
    if (_awaitingOperand) {
      _input = '$digit';
      _awaitingOperand = false;
    } else if (_input == '0') {
      _input = '$digit';
    } else if (_input.length < 15) {
      _input += '$digit';
    }
  }

  void selectOperation(Operation operation) {
    if (_error != null) return;
    if (_pending != null && _awaitingOperand) {
      _pending = operation;
      return;
    }
    if (_pending != null) {
      final result = _calculate(_accumulator!, double.parse(_input), _pending!);
      if (result == null) return;
      _accumulator = result;
      _input = _format(result);
    } else {
      _accumulator = double.parse(_input);
    }
    _pending = operation;
    _awaitingOperand = true;
    _finished = false;
  }

  void equals() {
    if (_error != null || _pending == null || _awaitingOperand) return;
    final result = _calculate(_accumulator!, double.parse(_input), _pending!);
    if (result == null) return;
    _input = _format(result);
    _accumulator = result;
    _pending = null;
    _finished = true;
  }

  double? _calculate(double left, double right, Operation operation) {
    if (operation == Operation.divide && right == 0) {
      _fail('Cannot divide by zero. Enter a number to start again.');
      return null;
    }
    final result = switch (operation) {
      Operation.add => left + right,
      Operation.subtract => left - right,
      Operation.multiply => left * right,
      Operation.divide => left / right,
    };
    if (!result.isFinite) {
      _fail('Result is too large. Enter a number to start again.');
      return null;
    }
    return result;
  }

  void _fail(String message) {
    _accumulator = null;
    _pending = null;
    _awaitingOperand = false;
    _finished = false;
    _error = message;
  }

  static String _format(double value) {
    if (value == 0) return '0';
    final text = value.toString();
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }
}
