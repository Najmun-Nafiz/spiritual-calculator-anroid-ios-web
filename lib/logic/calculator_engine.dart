import 'dart:math' as math;

/// Angle unit used for trigonometric scientific functions.
enum AngleMode { deg, rad }

/// Result emitted when a calculation finishes via `=` or a standalone
/// scientific unary evaluation.
class CalculationResultRecord {
  const CalculationResultRecord({
    required this.expression,
    required this.result,
    required this.rawResult,
  });

  final String expression;
  final String result;
  final String rawResult;
}

/// Pure Dart calculator state machine supporting standard & full scientific
/// expressions: parentheses, operator precedence, DEG/RAD trig & hyperbolic
/// functions, combinatorics (nPr/nCr), nth roots, EXP notation, Ans, and memory.
class CalculatorEngine {
  static const int _maxInputDigits = 14;
  static const String divideByZeroMessage = 'Cannot divide by 0';
  static const String errorMessage = 'Error';

  static final math.Random _random = math.Random();

  final List<String> _tokens = [];
  String _currentInput = '0';
  bool _awaitingOperand = false;
  bool _justClosedParen = false;
  bool _justEvaluated = false;
  bool _hasError = false;
  String _evaluatedPreview = '';
  AngleMode _angleMode = AngleMode.deg;
  String _lastAnswer = '0';
  double _memory = 0.0;

  String get displayValue =>
      _hasError ? _currentInput : formatNumberString(_currentInput);

  String get rawDisplayValue => _currentInput;

  String get expressionPreview {
    if (_hasError) return '';
    if (_justEvaluated) return _evaluatedPreview;
    if (_tokens.isEmpty) return '';
    return _formatTokens(_tokens);
  }

  bool get hasError => _hasError;

  AngleMode get angleMode => _angleMode;

  bool get hasMemory => _memory != 0.0;

  String get lastAnswer => formatNumberString(_lastAnswer);

  int get openParenCount {
    var count = 0;
    for (final t in _tokens) {
      if (t == '(') count++;
      if (t == ')') count--;
    }
    return count;
  }

  String? get activeOperator {
    if (_awaitingOperand &&
        !_justEvaluated &&
        _tokens.isNotEmpty &&
        _isBinaryOperator(_tokens.last)) {
      return _tokens.last;
    }
    return null;
  }

  void toggleAngleMode() {
    _angleMode =
        _angleMode == AngleMode.deg ? AngleMode.rad : AngleMode.deg;
  }

  void pressClear() {
    _tokens.clear();
    _currentInput = '0';
    _awaitingOperand = false;
    _justClosedParen = false;
    _justEvaluated = false;
    _hasError = false;
    _evaluatedPreview = '';
  }

  void pressDigit(String digit) {
    if (digit.length != 1 ||
        digit.codeUnitAt(0) < 48 ||
        digit.codeUnitAt(0) > 57) {
      return;
    }

    if (_hasError) {
      pressClear();
    }

    if (_justEvaluated) {
      _tokens.clear();
      _evaluatedPreview = '';
      _justEvaluated = false;
      _justClosedParen = false;
      _currentInput = digit;
      _awaitingOperand = false;
      return;
    }

    if (_justClosedParen) {
      _tokens.add('×');
      _justClosedParen = false;
      _currentInput = digit;
      _awaitingOperand = false;
      return;
    }

    if (_awaitingOperand) {
      _currentInput = digit;
      _awaitingOperand = false;
      return;
    }

    if (_currentInput.contains('e')) {
      final expParts = _currentInput.split('e');
      if (expParts[1].replaceAll('-', '').length >= 3) {
        return;
      }
      _currentInput += digit;
      return;
    }

    final digitCount =
        _currentInput.replaceAll('-', '').replaceAll('.', '').length;
    if (digitCount >= _maxInputDigits) {
      return;
    }

    if (_currentInput == '0') {
      _currentInput = digit;
    } else if (_currentInput == '-0') {
      _currentInput = '-$digit';
    } else {
      _currentInput += digit;
    }
  }

  void pressDecimal() {
    if (_hasError) {
      pressClear();
    }

    if (_justEvaluated) {
      _tokens.clear();
      _evaluatedPreview = '';
      _justEvaluated = false;
      _justClosedParen = false;
      _currentInput = '0.';
      _awaitingOperand = false;
      return;
    }

    if (_justClosedParen) {
      _tokens.add('×');
      _justClosedParen = false;
      _currentInput = '0.';
      _awaitingOperand = false;
      return;
    }

    if (_awaitingOperand) {
      _currentInput = '0.';
      _awaitingOperand = false;
      return;
    }

    if (_currentInput.contains('e')) {
      return;
    }

    if (!_currentInput.contains('.')) {
      _currentInput += '.';
    }
  }

  /// Appends scientific exponent marker (`e`) for EXP entry (e.g. `2 EXP 5` -> `2e5`).
  void pressExp() {
    if (_hasError) {
      pressClear();
    }
    if (_justEvaluated) {
      _tokens.clear();
      _evaluatedPreview = '';
      _justEvaluated = false;
    }
    if (_justClosedParen) {
      _tokens.add('×');
      _justClosedParen = false;
      _currentInput = '1e';
      _awaitingOperand = false;
      return;
    }
    if (_awaitingOperand) {
      _currentInput = '1e';
      _awaitingOperand = false;
      return;
    }
    if (_currentInput.contains('e') || _currentInput.contains('E')) {
      return;
    }
    if (_currentInput == '0' || _currentInput == '-0') {
      _currentInput = _currentInput.startsWith('-') ? '-1e' : '1e';
    } else {
      if (_currentInput.endsWith('.')) {
        _currentInput = _currentInput.substring(0, _currentInput.length - 1);
      }
      _currentInput += 'e';
    }
  }

  void pressBackspace() {
    if (_hasError) {
      pressClear();
      return;
    }

    if (_justEvaluated) {
      _justEvaluated = false;
      _tokens.clear();
      _evaluatedPreview = '';
      _awaitingOperand = false;
      if (_currentInput.contains('e') || _currentInput.contains('E')) {
        _currentInput = '0';
        return;
      }
    }

    // If awaiting next operand or just closed a paren, pop the last token cleanly
    if (_awaitingOperand || _justClosedParen) {
      if (_tokens.isNotEmpty) {
        final removed = _tokens.removeLast();
        _justClosedParen = _tokens.isNotEmpty && _tokens.last == ')';
        if (_isBinaryOperator(removed)) {
          if (_tokens.isNotEmpty && _isNumberToken(_tokens.last)) {
            _currentInput = _tokens.removeLast();
            _awaitingOperand = false;
          } else {
            _awaitingOperand = true;
          }
        } else if (removed == '(') {
          _awaitingOperand = _tokens.isNotEmpty &&
              (_isBinaryOperator(_tokens.last) || _tokens.last == '(');
        } else if (removed == ')') {
          _awaitingOperand = false;
        }
      }
      return;
    }

    if (_currentInput.length <= 1 ||
        (_currentInput.length == 2 && _currentInput.startsWith('-'))) {
      _currentInput = '0';
    } else {
      _currentInput = _currentInput.substring(0, _currentInput.length - 1);
      if (_currentInput == '-') {
        _currentInput = '0';
      }
    }
  }

  void pressToggleSign() {
    if (_hasError) {
      return;
    }

    // If currently typing exponent after 'e', toggle exponent sign (e.g. 2e5 -> 2e-5)
    if (_currentInput.contains('e') && !_justEvaluated && !_awaitingOperand) {
      final idx = _currentInput.indexOf('e');
      final mantissa = _currentInput.substring(0, idx + 1);
      final exp = _currentInput.substring(idx + 1);
      if (exp.startsWith('-')) {
        _currentInput = '$mantissa${exp.substring(1)}';
      } else {
        _currentInput = '$mantissa-$exp';
      }
      return;
    }

    if (_currentInput == '0' || _currentInput == '0.') {
      return;
    }
    if (_currentInput.startsWith('-')) {
      _currentInput = _currentInput.substring(1);
    } else {
      _currentInput = '-$_currentInput';
    }
  }

  void pressPercent() {
    if (_hasError) {
      return;
    }
    final current = _parseActiveNumber();
    if (current == null) {
      return;
    }

    double computed;
    if (_tokens.length >= 2 &&
        (_tokens.last == '+' || _tokens.last == '-')) {
      final leftTokens = _tokens.sublist(0, _tokens.length - 1);
      final leftValue = _evaluateTokens(leftTokens);
      if (leftValue != null) {
        computed = (leftValue * current) / 100.0;
      } else {
        computed = current / 100.0;
      }
    } else {
      computed = current / 100.0;
    }

    _currentInput = _doubleToCleanString(computed);
    _awaitingOperand = false;
    if (_justEvaluated) {
      _tokens.clear();
      _evaluatedPreview = '';
      _justEvaluated = false;
    }
  }

  void pressConstant(String symbol) {
    if (_hasError) {
      pressClear();
    }
    late final double value;
    if (symbol == 'π') {
      value = math.pi;
    } else if (symbol == 'e') {
      value = math.e;
    } else if (symbol == 'rand') {
      value = _random.nextInt(1000) / 1000.0;
    } else {
      return;
    }

    if (_justEvaluated) {
      _tokens.clear();
      _evaluatedPreview = '';
      _justEvaluated = false;
    }
    if (_justClosedParen) {
      _tokens.add('×');
      _justClosedParen = false;
    }
    _currentInput = _doubleToCleanString(value);
    _awaitingOperand = false;
  }

  void pressAns() {
    if (_hasError) {
      pressClear();
    }
    if (_justEvaluated) {
      _tokens.clear();
      _evaluatedPreview = '';
      _justEvaluated = false;
    }
    if (_justClosedParen) {
      _tokens.add('×');
      _justClosedParen = false;
    }
    _currentInput = _lastAnswer;
    _awaitingOperand = false;
  }

  void pressOpenParen() {
    if (_hasError) {
      pressClear();
    }
    if (_justEvaluated) {
      _tokens.clear();
      _evaluatedPreview = '';
      _justEvaluated = false;
      _currentInput = '0';
      _tokens.add('(');
      _awaitingOperand = true;
      return;
    }
    if (_justClosedParen) {
      _tokens.add('×');
      _tokens.add('(');
      _justClosedParen = false;
      _awaitingOperand = true;
      return;
    }
    if (!_awaitingOperand && (_tokens.isNotEmpty || _currentInput != '0')) {
      final numVal = _parseActiveNumber();
      if (numVal == null) {
        _setError(errorMessage);
        return;
      }
      _tokens.add(_doubleToCleanString(numVal));
      _tokens.add('×');
    }
    _tokens.add('(');
    _currentInput = '0';
    _awaitingOperand = true;
  }

  void pressCloseParen() {
    if (_hasError || openParenCount <= 0) {
      return;
    }
    if (_justClosedParen) {
      _tokens.add(')');
    } else {
      if (_awaitingOperand &&
          _tokens.isNotEmpty &&
          _tokens.last == '(') {
        // Empty `()` is ignored unless user enters an operand
        return;
      }
      final numVal = _parseActiveNumber();
      if (numVal == null) {
        _setError(errorMessage);
        return;
      }
      _tokens.add(_doubleToCleanString(numVal));
      _tokens.add(')');
    }

    _justClosedParen = true;
    _awaitingOperand = false;

    // Preview value of innermost balanced sub-expression if possible
    final lastOpen = _findMatchingOpenParen(_tokens, _tokens.length - 1);
    if (lastOpen >= 0) {
      final sub = _tokens.sublist(lastOpen, _tokens.length);
      final subVal = _evaluateTokens(sub);
      if (subVal != null) {
        _currentInput = _doubleToCleanString(subVal);
      }
    }
  }

  /// Memory actions: `MC`, `MR`, `M+`, `M-`.
  void pressMemory(String action) {
    if (_hasError && action != 'MC') {
      return;
    }
    switch (action) {
      case 'MC':
        _memory = 0.0;
        break;
      case 'MR':
        if (_justEvaluated) {
          _tokens.clear();
          _evaluatedPreview = '';
          _justEvaluated = false;
        }
        if (_justClosedParen) {
          _tokens.add('×');
          _justClosedParen = false;
        }
        _currentInput = _doubleToCleanString(_memory);
        _awaitingOperand = false;
        break;
      case 'M+':
      case 'M-':
        final val = _currentEvaluatedOrActiveValue();
        if (val == null) return;
        final delta = action == 'M+' ? val : -val;
        _memory += delta;
        break;
    }
  }

  /// Applies a single-operand scientific function to the active display value.
  /// When no pending expression exists, emits a [CalculationResultRecord]
  /// so the calculation can be saved to history.
  CalculationResultRecord? applyScientificUnary(String fn) {
    if (_hasError) {
      return null;
    }
    final x = _parseActiveNumber();
    if (x == null) {
      _setError(errorMessage);
      return null;
    }

    final inputFormatted = formatNumberString(_doubleToCleanString(x));
    final rad = _angleMode == AngleMode.deg ? x * math.pi / 180.0 : x;
    final degSuffix = _angleMode == AngleMode.deg ? '°' : '';

    double? res;
    late String exprLabel;

    switch (fn) {
      case 'sin':
        exprLabel = 'sin($inputFormatted$degSuffix)';
        res = _snapNearZero(math.sin(rad));
        break;
      case 'cos':
        exprLabel = 'cos($inputFormatted$degSuffix)';
        res = _snapNearZero(math.cos(rad));
        break;
      case 'tan':
        exprLabel = 'tan($inputFormatted$degSuffix)';
        final c = math.cos(rad);
        if (c.abs() < 1e-12) {
          _setError(errorMessage);
          return null;
        }
        res = _snapNearZero(math.sin(rad) / c);
        break;
      case 'asin':
        exprLabel = 'sin⁻¹($inputFormatted)';
        if (x < -1 || x > 1) {
          _setError(errorMessage);
          return null;
        }
        final raw = math.asin(x);
        res = _snapNearZero(
          _angleMode == AngleMode.deg ? raw * 180.0 / math.pi : raw,
        );
        break;
      case 'acos':
        exprLabel = 'cos⁻¹($inputFormatted)';
        if (x < -1 || x > 1) {
          _setError(errorMessage);
          return null;
        }
        final raw = math.acos(x);
        res = _snapNearZero(
          _angleMode == AngleMode.deg ? raw * 180.0 / math.pi : raw,
        );
        break;
      case 'atan':
        exprLabel = 'tan⁻¹($inputFormatted)';
        final raw = math.atan(x);
        res = _snapNearZero(
          _angleMode == AngleMode.deg ? raw * 180.0 / math.pi : raw,
        );
        break;
      case 'sinh':
        exprLabel = 'sinh($inputFormatted)';
        res = (math.exp(x) - math.exp(-x)) / 2.0;
        break;
      case 'cosh':
        exprLabel = 'cosh($inputFormatted)';
        res = (math.exp(x) + math.exp(-x)) / 2.0;
        break;
      case 'tanh':
        exprLabel = 'tanh($inputFormatted)';
        final ex = math.exp(x);
        final enx = math.exp(-x);
        res = (ex - enx) / (ex + enx);
        break;
      case 'asinh':
        exprLabel = 'sinh⁻¹($inputFormatted)';
        res = math.log(x + math.sqrt(x * x + 1.0));
        break;
      case 'acosh':
        exprLabel = 'cosh⁻¹($inputFormatted)';
        if (x < 1) {
          _setError(errorMessage);
          return null;
        }
        res = math.log(x + math.sqrt(x * x - 1.0));
        break;
      case 'atanh':
        exprLabel = 'tanh⁻¹($inputFormatted)';
        if (x <= -1 || x >= 1) {
          _setError(errorMessage);
          return null;
        }
        res = 0.5 * math.log((1.0 + x) / (1.0 - x));
        break;
      case 'sqrt':
        exprLabel = '√($inputFormatted)';
        if (x < 0) {
          _setError(errorMessage);
          return null;
        }
        res = math.sqrt(x);
        break;
      case 'cbrt':
        exprLabel = '∛($inputFormatted)';
        res = x < 0
            ? -math.pow(-x, 1.0 / 3.0).toDouble()
            : math.pow(x, 1.0 / 3.0).toDouble();
        break;
      case 'sq':
        exprLabel = '($inputFormatted)²';
        res = x * x;
        break;
      case 'cube':
        exprLabel = '($inputFormatted)³';
        res = x * x * x;
        break;
      case 'inv':
        exprLabel = '1/($inputFormatted)';
        if (x == 0) {
          _setError(divideByZeroMessage);
          return null;
        }
        res = 1.0 / x;
        break;
      case 'log':
        exprLabel = 'log($inputFormatted)';
        if (x <= 0) {
          _setError(errorMessage);
          return null;
        }
        res = math.log(x) / math.ln10;
        break;
      case 'ln':
        exprLabel = 'ln($inputFormatted)';
        if (x <= 0) {
          _setError(errorMessage);
          return null;
        }
        res = math.log(x);
        break;
      case 'pow10':
        exprLabel = '10^($inputFormatted)';
        res = math.pow(10.0, x).toDouble();
        break;
      case 'exp':
        exprLabel = 'e^($inputFormatted)';
        res = math.exp(x);
        break;
      case 'abs':
        exprLabel = '|$inputFormatted|';
        res = x.abs();
        break;
      case 'fact':
        exprLabel = '($inputFormatted)!';
        if (x < 0 || x > 170 || x != x.truncateToDouble()) {
          _setError(errorMessage);
          return null;
        }
        var acc = 1.0;
        for (var i = 2; i <= x.toInt(); i++) {
          acc *= i;
        }
        res = acc;
        break;
      default:
        return null;
    }

    if (res.isNaN || res.isInfinite) {
      _setError(errorMessage);
      return null;
    }

    final rawResult = _doubleToCleanString(res);
    final formattedResult = formatNumberString(rawResult);
    _currentInput = rawResult;

    // If inside an active multi-token expression, update the current operand in place
    if (_tokens.isNotEmpty && !_justEvaluated) {
      if (_justClosedParen) {
        final openIdx = _findMatchingOpenParen(_tokens, _tokens.length - 1);
        if (openIdx >= 0) {
          _tokens.removeRange(openIdx, _tokens.length);
        }
        _justClosedParen = false;
      }
      _awaitingOperand = false;
      return null;
    }

    _tokens.clear();
    _evaluatedPreview = '$exprLabel =';
    _awaitingOperand = true;
    _justEvaluated = true;
    _lastAnswer = rawResult;

    return CalculationResultRecord(
      expression: exprLabel,
      result: formattedResult,
      rawResult: rawResult,
    );
  }

  void pressOperator(String operatorSymbol) {
    if (_hasError) {
      return;
    }

    if (_justEvaluated) {
      _tokens.clear();
      _evaluatedPreview = '';
      _justEvaluated = false;
      _tokens.add(_currentInput);
      _tokens.add(operatorSymbol);
      _awaitingOperand = true;
      return;
    }

    if (_justClosedParen) {
      _tokens.add(operatorSymbol);
      _justClosedParen = false;
      _awaitingOperand = true;
      return;
    }

    if (_awaitingOperand && _tokens.isNotEmpty) {
      if (_isBinaryOperator(_tokens.last)) {
        _tokens[_tokens.length - 1] = operatorSymbol;
        return;
      }
      if (_tokens.last == '(') {
        _tokens.add('0');
        _tokens.add(operatorSymbol);
        return;
      }
    }

    final currentVal = _parseActiveNumber();
    if (currentVal == null) {
      _setError(errorMessage);
      return;
    }
    _tokens.add(_doubleToCleanString(currentVal));

    // Show intermediate evaluated value when no unclosed parens and operator is lower/equal precedence
    if (openParenCount == 0 && _tokens.length >= 3) {
      final partial = _evaluateTokens(_tokens);
      if (partial != null) {
        _currentInput = _doubleToCleanString(partial);
      }
    }

    _tokens.add(operatorSymbol);
    _awaitingOperand = true;
  }

  CalculationResultRecord? pressEquals() {
    if (_hasError) {
      return null;
    }

    if (_justEvaluated) {
      return null;
    }

    final evalTokens = List<String>.from(_tokens);
    if (!_justClosedParen) {
      if (_awaitingOperand &&
          evalTokens.isNotEmpty &&
          _isBinaryOperator(evalTokens.last)) {
        // Repeat or trailing operator without operand: use active display number
        final val = _parseActiveNumber();
        if (val == null) {
          _setError(errorMessage);
          return null;
        }
        evalTokens.add(_doubleToCleanString(val));
      } else if (_awaitingOperand &&
          evalTokens.isNotEmpty &&
          evalTokens.last == '(') {
        return null;
      } else {
        final val = _parseActiveNumber();
        if (val == null) {
          _setError(errorMessage);
          return null;
        }
        evalTokens.add(_doubleToCleanString(val));
      }
    }

    // Need at least one operator or paren to record an expression
    if (evalTokens.length <= 1) {
      return null;
    }

    // Auto-close any open parentheses cleanly
    var unclosed = 0;
    for (final t in evalTokens) {
      if (t == '(') unclosed++;
      if (t == ')') unclosed--;
    }
    for (var i = 0; i < unclosed; i++) {
      evalTokens.add(')');
    }

    final exprString = _formatTokens(evalTokens);
    final result = _evaluateTokens(evalTokens);
    if (result == null) {
      return null;
    }

    final rawResult = _doubleToCleanString(result);
    final formattedResult = formatNumberString(rawResult);

    _tokens.clear();
    _evaluatedPreview = '$exprString =';
    _currentInput = rawResult;
    _awaitingOperand = true;
    _justClosedParen = false;
    _justEvaluated = true;
    _lastAnswer = rawResult;

    return CalculationResultRecord(
      expression: exprString,
      result: formattedResult,
      rawResult: rawResult,
    );
  }

  void loadValue(String rawValue) {
    pressClear();
    final parsed = double.tryParse(rawValue.replaceAll(',', ''));
    if (parsed != null && parsed.isFinite) {
      _currentInput = _doubleToCleanString(parsed);
    }
  }

  double? _parseActiveNumber() {
    var raw = _currentInput;
    if (raw.endsWith('e') || raw.endsWith('e-')) {
      raw = '${raw}0';
    }
    return double.tryParse(raw);
  }

  double? _currentEvaluatedOrActiveValue() {
    if (_tokens.isEmpty || _justEvaluated) {
      return _parseActiveNumber();
    }
    final evalTokens = List<String>.from(_tokens);
    if (!_justClosedParen) {
      final val = _parseActiveNumber();
      if (val == null) return null;
      evalTokens.add(_doubleToCleanString(val));
    }
    var unclosed = 0;
    for (final t in evalTokens) {
      if (t == '(') unclosed++;
      if (t == ')') unclosed--;
    }
    for (var i = 0; i < unclosed; i++) {
      evalTokens.add(')');
    }
    return _evaluateTokens(evalTokens);
  }

  double? _evaluateTokens(List<String> tokens) {
    final output = <String>[];
    final ops = <String>[];

    for (final token in tokens) {
      if (_isNumberToken(token)) {
        output.add(token);
      } else if (token == '(') {
        ops.add(token);
      } else if (token == ')') {
        while (ops.isNotEmpty && ops.last != '(') {
          output.add(ops.removeLast());
        }
        if (ops.isEmpty || ops.last != '(') {
          _setError(errorMessage);
          return null;
        }
        ops.removeLast();
      } else if (_isBinaryOperator(token)) {
        final p1 = _precedence(token);
        final rightAssoc = token == '^';
        while (ops.isNotEmpty && _isBinaryOperator(ops.last)) {
          final p2 = _precedence(ops.last);
          if ((rightAssoc && p1 < p2) || (!rightAssoc && p1 <= p2)) {
            output.add(ops.removeLast());
          } else {
            break;
          }
        }
        ops.add(token);
      }
    }

    while (ops.isNotEmpty) {
      final op = ops.removeLast();
      if (op == '(' || op == ')') {
        _setError(errorMessage);
        return null;
      }
      output.add(op);
    }

    final stack = <double>[];
    for (final token in output) {
      if (_isNumberToken(token)) {
        final parsed = double.tryParse(token);
        if (parsed == null) {
          _setError(errorMessage);
          return null;
        }
        stack.add(parsed);
      } else if (_isBinaryOperator(token)) {
        if (stack.length < 2) {
          _setError(errorMessage);
          return null;
        }
        final right = stack.removeLast();
        final left = stack.removeLast();
        final res = _applyBinary(left, right, token);
        if (res == null) {
          return null;
        }
        stack.add(res);
      }
    }

    if (stack.length != 1) {
      _setError(errorMessage);
      return null;
    }
    return stack.single;
  }

  double? _applyBinary(double left, double right, String op) {
    double res;
    switch (op) {
      case '+':
        res = left + right;
        break;
      case '-':
        res = left - right;
        break;
      case '×':
      case '*':
        res = left * right;
        break;
      case '÷':
      case '/':
        if (right == 0) {
          _setError(divideByZeroMessage);
          return null;
        }
        res = left / right;
        break;
      case '^':
        res = math.pow(left, right).toDouble();
        break;
      case 'ʸ√':
        if (right == 0) {
          _setError(divideByZeroMessage);
          return null;
        }
        if (left < 0) {
          // Real odd integer root supported (e.g. (-27) ʸ√ 3 = -3)
          if (right != right.truncateToDouble() || right.toInt().isEven) {
            _setError(errorMessage);
            return null;
          }
          res = -math.pow(-left, 1.0 / right).toDouble();
        } else {
          res = math.pow(left, 1.0 / right).toDouble();
        }
        break;
      case 'P':
        final perm = _permutations(left, right);
        if (perm == null) {
          _setError(errorMessage);
          return null;
        }
        res = perm;
        break;
      case 'C':
        final comb = _combinations(left, right);
        if (comb == null) {
          _setError(errorMessage);
          return null;
        }
        res = comb;
        break;
      default:
        return right;
    }

    if (res.isNaN || res.isInfinite) {
      _setError(errorMessage);
      return null;
    }

    return res;
  }

  static double? _permutations(double nVal, double rVal) {
    if (nVal != nVal.truncateToDouble() || rVal != rVal.truncateToDouble()) {
      return null;
    }
    final n = nVal.toInt();
    final r = rVal.toInt();
    if (n < 0 || r < 0 || r > n || n > 170) {
      return null;
    }
    var res = 1.0;
    for (var i = 0; i < r; i++) {
      res *= (n - i);
      if (res.isInfinite) return null;
    }
    return res;
  }

  static double? _combinations(double nVal, double rVal) {
    if (nVal != nVal.truncateToDouble() || rVal != rVal.truncateToDouble()) {
      return null;
    }
    final n = nVal.toInt();
    var r = rVal.toInt();
    if (n < 0 || r < 0 || r > n || n > 170) {
      return null;
    }
    if (r > n - r) {
      r = n - r;
    }
    var res = 1.0;
    for (var i = 1; i <= r; i++) {
      res = (res * (n - r + i)) / i;
      if (res.isInfinite) return null;
    }
    return res.roundToDouble();
  }

  static int _precedence(String op) {
    switch (op) {
      case '+':
      case '-':
        return 1;
      case '×':
      case '*':
      case '÷':
      case '/':
      case 'P':
      case 'C':
        return 2;
      case '^':
      case 'ʸ√':
        return 3;
      default:
        return 0;
    }
  }

  static bool _isBinaryOperator(String token) {
    return const {'+', '-', '×', '*', '÷', '/', '^', 'ʸ√', 'P', 'C'}
        .contains(token);
  }

  static bool _isNumberToken(String token) {
    return !_isBinaryOperator(token) && token != '(' && token != ')';
  }

  static int _findMatchingOpenParen(List<String> tokens, int closeIndex) {
    var depth = 0;
    for (var i = closeIndex; i >= 0; i--) {
      if (tokens[i] == ')') depth++;
      if (tokens[i] == '(') {
        depth--;
        if (depth == 0) return i;
      }
    }
    return -1;
  }

  static String _formatTokens(List<String> tokens) {
    final buf = StringBuffer();
    for (var i = 0; i < tokens.length; i++) {
      final t = tokens[i];
      if (t == '(') {
        buf.write('(');
      } else if (t == ')') {
        buf.write(')');
      } else if (_isBinaryOperator(t)) {
        final displayOp = t == 'P'
            ? ' nPr '
            : t == 'C'
                ? ' nCr '
                : ' $t ';
        buf.write(displayOp);
      } else {
        buf.write(formatNumberString(t));
      }
    }
    return buf.toString().trim();
  }

  void _setError(String message) {
    _hasError = true;
    _currentInput = message;
    _tokens.clear();
    _evaluatedPreview = '';
    _awaitingOperand = true;
    _justClosedParen = false;
    _justEvaluated = false;
  }

  static double _snapNearZero(double value) =>
      value.abs() < 1e-12 ? 0.0 : value;

  static String _doubleToCleanString(double value) {
    if (value == 0 || value == -0) {
      return '0';
    }
    if (value.abs() >= 1e13 || (value.abs() < 1e-9 && value != 0)) {
      return value
          .toStringAsExponential(6)
          .replaceAll(RegExp(r'\.?0+e'), 'e');
    }

    // Round floating point noise to 12 significant digits
    final precisionRounded = double.parse(value.toStringAsPrecision(12));
    if (precisionRounded == precisionRounded.truncateToDouble()) {
      return precisionRounded.toInt().toString();
    }

    var text = precisionRounded.toString();
    if (text.contains('.') && !text.contains('e')) {
      text = text.replaceFirst(RegExp(r'\.?0+$'), '');
    }
    return text;
  }

  /// Adds thousands commas to integer part while preserving active decimal or EXP typing.
  static String formatNumberString(String raw) {
    if (raw == divideByZeroMessage || raw == errorMessage) {
      return raw;
    }
    if (raw.contains('e') || raw.contains('E')) {
      return raw;
    }

    final isNegative = raw.startsWith('-');
    final unsigned = isNegative ? raw.substring(1) : raw;
    final parts = unsigned.split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();

    for (var i = 0; i < intPart.length; i++) {
      final reverseIndex = intPart.length - i;
      if (i > 0 && reverseIndex % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(intPart[i]);
    }

    final formattedInt = buffer.toString();
    final prefix = isNegative ? '-' : '';
    if (parts.length > 1) {
      return '$prefix$formattedInt.${parts[1]}';
    }
    if (raw.endsWith('.')) {
      return '$prefix$formattedInt.';
    }
    return '$prefix$formattedInt';
  }

  /// Exposed for tests when validating exponential thresholds.
  static double pow10(int exp) => math.pow(10, exp).toDouble();
}
