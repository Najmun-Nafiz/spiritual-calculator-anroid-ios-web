import 'package:material_ui/material_ui.dart';

import '../logic/calculator_engine.dart';
import '../models/religion_theme.dart';
import '../widgets/calc_button.dart';
import '../widgets/theme_backdrop.dart';

class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({
    super.key,
    required this.theme,
    required this.engine,
    required this.isScientific,
    required this.isSecondFn,
    required this.isHyperbolic,
    required this.onDigit,
    required this.onDecimal,
    required this.onOperator,
    required this.onEquals,
    required this.onClear,
    required this.onBackspace,
    required this.onToggleSign,
    required this.onPercent,
    required this.onToggleScientific,
    required this.onToggleSecondFn,
    required this.onToggleHyperbolic,
    required this.onToggleAngleMode,
    required this.onScientificUnary,
    required this.onConstant,
    required this.onOpenParen,
    required this.onCloseParen,
    required this.onAns,
    required this.onExp,
    required this.onMemory,
    required this.onOpenThemes,
    required this.onOpenHistory,
    required this.onOpenSettings,
  });

  final ReligionThemeData theme;
  final CalculatorEngine engine;
  final bool isScientific;
  final bool isSecondFn;
  final bool isHyperbolic;
  final ValueChanged<String> onDigit;
  final VoidCallback onDecimal;
  final ValueChanged<String> onOperator;
  final VoidCallback onEquals;
  final VoidCallback onClear;
  final VoidCallback onBackspace;
  final VoidCallback onToggleSign;
  final VoidCallback onPercent;
  final VoidCallback onToggleScientific;
  final VoidCallback onToggleSecondFn;
  final VoidCallback onToggleHyperbolic;
  final VoidCallback onToggleAngleMode;
  final ValueChanged<String> onScientificUnary;
  final ValueChanged<String> onConstant;
  final VoidCallback onOpenParen;
  final VoidCallback onCloseParen;
  final VoidCallback onAns;
  final VoidCallback onExp;
  final ValueChanged<String> onMemory;
  final VoidCallback onOpenThemes;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final activeOp = engine.activeOperator;

    final sinLabel = isHyperbolic
        ? (isSecondFn ? 'sinh⁻¹' : 'sinh')
        : (isSecondFn ? 'sin⁻¹' : 'sin');
    final sinFn = isHyperbolic
        ? (isSecondFn ? 'asinh' : 'sinh')
        : (isSecondFn ? 'asin' : 'sin');

    final cosLabel = isHyperbolic
        ? (isSecondFn ? 'cosh⁻¹' : 'cosh')
        : (isSecondFn ? 'cos⁻¹' : 'cos');
    final cosFn = isHyperbolic
        ? (isSecondFn ? 'acosh' : 'cosh')
        : (isSecondFn ? 'acos' : 'cos');

    final tanLabel = isHyperbolic
        ? (isSecondFn ? 'tanh⁻¹' : 'tanh')
        : (isSecondFn ? 'tan⁻¹' : 'tan');
    final tanFn = isHyperbolic
        ? (isSecondFn ? 'atanh' : 'tanh')
        : (isSecondFn ? 'atan' : 'tan');

    return Stack(
      children: [
        Positioned.fill(child: ThemeBackdrop(theme: theme)),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: Column(
              children: [
                // Top quick bar: Settings, active theme badge, Sci toggle, History
                Row(
                  children: [
                    _TopCircleAction(
                      icon: Icons.settings_outlined,
                      tooltip: 'Settings',
                      onTap: onOpenSettings,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Align(
                        alignment: Alignment.center,
                        child: GestureDetector(
                          onTap: onOpenThemes,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.42),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: theme.quoteColor.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  theme.badgeIcon,
                                  size: 14,
                                  color: theme.quoteColor,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    theme.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: theme.quoteColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 15,
                                  color:
                                      theme.quoteColor.withValues(alpha: 0.85),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _ScientificTogglePill(
                      isActive: isScientific,
                      activeColor: theme.equalsButtonColor,
                      accentColor: theme.quoteColor,
                      onTap: onToggleScientific,
                    ),
                    const SizedBox(width: 6),
                    _TopCircleAction(
                      icon: Icons.history_rounded,
                      tooltip: 'History',
                      onTap: onOpenHistory,
                    ),
                  ],
                ),

                // Upper artwork showcase space (compresses smoothly in Scientific mode)
                Expanded(
                  flex: isScientific ? 6 : 25,
                  child: const SizedBox.expand(),
                ),

                // Spiritual banner + numeric display row
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (engine.expressionPreview.isNotEmpty || engine.hasMemory)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (engine.hasMemory)
                              Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.accentColor.withValues(alpha: 0.22),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color:
                                        theme.accentColor.withValues(alpha: 0.6),
                                  ),
                                ),
                                child: Text(
                                  'M',
                                  style: TextStyle(
                                    color: theme.accentColor,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            Expanded(
                              child: Text(
                                engine.expressionPreview,
                                textAlign: TextAlign.right,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.74),
                                  fontSize: isScientific ? 13 : 15,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: _QuoteBanner(
                              theme: theme,
                              compact: isScientific,
                            ),
                          ),
                          const SizedBox(width: 10),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 195),
                            child: GestureDetector(
                              onHorizontalDragEnd: (_) => onBackspace(),
                              onTap: onBackspace,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  engine.displayValue,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: engine.hasError
                                        ? const Color(0xFFFF8A80)
                                        : Colors.white,
                                    fontSize: engine.hasError
                                        ? 22
                                        : (isScientific ? 38 : 46),
                                    fontWeight: FontWeight.w600,
                                    height: 1.05,
                                    shadows: const [
                                      Shadow(
                                        color: Colors.black54,
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 4),

                // Full Scientific Function Drawer (4x6 3D keys matching Google + Casio fx-100MS)
                if (isScientific) ...[
                  Expanded(
                    flex: 28,
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              _sciButton(
                                'Inv',
                                isHighlighted: isSecondFn,
                                textColor: theme.quoteColor,
                                onTap: onToggleSecondFn,
                              ),
                              _sciButton(
                                'hyp',
                                isHighlighted: isHyperbolic,
                                textColor: theme.quoteColor,
                                onTap: onToggleHyperbolic,
                              ),
                              _sciButton(
                                engine.angleMode == AngleMode.deg
                                    ? 'DEG'
                                    : 'RAD',
                                textColor: theme.accentColor,
                                onTap: onToggleAngleMode,
                              ),
                              _sciButton('(', onTap: onOpenParen),
                              _sciButton(')', onTap: onCloseParen),
                              _sciButton(
                                'Ans',
                                textColor: theme.quoteColor,
                                onTap: onAns,
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Row(
                            children: [
                              _sciButton('MC', onTap: () => onMemory('MC')),
                              _sciButton(
                                'MR',
                                isHighlighted: engine.hasMemory,
                                onTap: () => onMemory('MR'),
                              ),
                              _sciButton('M+', onTap: () => onMemory('M+')),
                              _sciButton('M-', onTap: () => onMemory('M-')),
                              _sciButton(
                                isSecondFn ? 'nCr' : 'nPr',
                                isHighlighted:
                                    activeOp == (isSecondFn ? 'C' : 'P'),
                                onTap: () =>
                                    onOperator(isSecondFn ? 'C' : 'P'),
                              ),
                              _sciButton(
                                isSecondFn ? 'Ran#' : '|x|',
                                onTap: () => isSecondFn
                                    ? onConstant('rand')
                                    : onScientificUnary('abs'),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Row(
                            children: [
                              _sciButton(
                                sinLabel,
                                onTap: () => onScientificUnary(sinFn),
                              ),
                              _sciButton(
                                cosLabel,
                                onTap: () => onScientificUnary(cosFn),
                              ),
                              _sciButton(
                                tanLabel,
                                onTap: () => onScientificUnary(tanFn),
                              ),
                              _sciButton(
                                isSecondFn ? 'eˣ' : 'ln',
                                onTap: () => onScientificUnary(
                                  isSecondFn ? 'exp' : 'ln',
                                ),
                              ),
                              _sciButton(
                                isSecondFn ? '10ˣ' : 'log',
                                onTap: () => onScientificUnary(
                                  isSecondFn ? 'pow10' : 'log',
                                ),
                              ),
                              _sciButton(
                                isSecondFn ? 'e' : 'π',
                                onTap: () =>
                                    onConstant(isSecondFn ? 'e' : 'π'),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Row(
                            children: [
                              _sciButton(
                                isSecondFn ? 'x³' : 'x²',
                                onTap: () => onScientificUnary(
                                  isSecondFn ? 'cube' : 'sq',
                                ),
                              ),
                              _sciButton(
                                isSecondFn ? '∛' : '√',
                                onTap: () => onScientificUnary(
                                  isSecondFn ? 'cbrt' : 'sqrt',
                                ),
                              ),
                              _sciButton(
                                isSecondFn ? 'ʸ√x' : 'xʸ',
                                isHighlighted:
                                    activeOp == (isSecondFn ? 'ʸ√' : '^'),
                                onTap: () =>
                                    onOperator(isSecondFn ? 'ʸ√' : '^'),
                              ),
                              _sciButton(
                                'x!',
                                onTap: () => onScientificUnary('fact'),
                              ),
                              _sciButton(
                                '1/x',
                                onTap: () => onScientificUnary('inv'),
                              ),
                              _sciButton('EXP', onTap: onExp),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 3),
                ],

                // Main 4x5 Calculator Keypad (includes visible Backspace button)
                Expanded(
                  flex: isScientific ? 42 : 53,
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            _fnButton('AC', onClear),
                            _fnButton('+/-', onToggleSign),
                            _fnButton('%', onPercent),
                            _opButton('÷', activeOp == '÷', () => onOperator('÷')),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            _digitButton('7'),
                            _digitButton('8'),
                            _digitButton('9'),
                            _opButton('×', activeOp == '×', () => onOperator('×')),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            _digitButton('4'),
                            _digitButton('5'),
                            _digitButton('6'),
                            _opButton('-', activeOp == '-', () => onOperator('-')),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            _digitButton('1'),
                            _digitButton('2'),
                            _digitButton('3'),
                            _opButton('+', activeOp == '+', () => onOperator('+')),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            _digitButton('0'),
                            _digitButton('.', onCustomTap: onDecimal),
                            CalcButton(
                              label: '⌫',
                              icon: Icons.backspace_outlined,
                              iconSize: isScientific ? 19 : 21,
                              tooltip: 'Delete last digit',
                              backgroundColor: theme.functionButtonColor,
                              borderColor: theme.functionButtonBorder,
                              textColor: theme.quoteColor,
                              cellPadding: EdgeInsets.all(isScientific ? 3.5 : 4.5),
                              onTap: onBackspace,
                            ),
                            CalcButton(
                              label: '=',
                              backgroundColor: theme.equalsButtonColor,
                              borderColor: Colors.white.withValues(alpha: 0.35),
                              textColor: theme.equalsTextColor,
                              glowColor: theme.equalsGlowColor,
                              fontSize: isScientific ? 25 : 28,
                              fontWeight: FontWeight.w700,
                              cellPadding: EdgeInsets.all(isScientific ? 3.5 : 4.5),
                              onTap: onEquals,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _digitButton(
    String label, {
    VoidCallback? onCustomTap,
  }) {
    return CalcButton(
      label: label,
      backgroundColor: theme.digitButtonColor,
      borderColor: theme.digitButtonBorder,
      textColor: Colors.white,
      fontSize: isScientific ? 20 : 24,
      fontWeight: FontWeight.w500,
      cellPadding: EdgeInsets.all(isScientific ? 3.5 : 4.5),
      depth: isScientific ? 4.0 : 5.0,
      onTap: onCustomTap ?? () => onDigit(label),
    );
  }

  Widget _fnButton(String label, VoidCallback onTap) {
    return CalcButton(
      label: label,
      backgroundColor: theme.functionButtonColor,
      borderColor: theme.functionButtonBorder,
      textColor: Colors.white.withValues(alpha: 0.94),
      fontSize: isScientific ? 17 : 20,
      fontWeight: FontWeight.w600,
      cellPadding: EdgeInsets.all(isScientific ? 3.5 : 4.5),
      depth: isScientific ? 4.0 : 5.0,
      onTap: onTap,
    );
  }

  Widget _opButton(String label, bool isActive, VoidCallback onTap) {
    return CalcButton(
      label: label,
      backgroundColor: theme.operatorButtonColor,
      borderColor: theme.operatorButtonBorder,
      textColor: Colors.white,
      isHighlighted: isActive,
      fontSize: isScientific ? 22 : 26,
      fontWeight: FontWeight.w600,
      cellPadding: EdgeInsets.all(isScientific ? 3.5 : 4.5),
      depth: isScientific ? 4.0 : 5.0,
      onTap: onTap,
    );
  }

  Widget _sciButton(
    String label, {
    required VoidCallback onTap,
    bool isHighlighted = false,
    Color? textColor,
  }) {
    return CalcButton(
      label: label,
      backgroundColor: theme.functionButtonColor,
      borderColor: theme.functionButtonBorder,
      textColor: textColor ?? Colors.white.withValues(alpha: 0.95),
      isHighlighted: isHighlighted,
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      borderRadius: 12,
      depth: 3.0,
      cellPadding: const EdgeInsets.all(2.0),
      onTap: onTap,
    );
  }
}

class _ScientificTogglePill extends StatelessWidget {
  const _ScientificTogglePill({
    required this.isActive,
    required this.activeColor,
    required this.accentColor,
    required this.onTap,
  });

  final bool isActive;
  final Color activeColor;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: isActive ? 'Switch to Standard' : 'Switch to Scientific',
      child: Material(
        color: isActive
            ? activeColor.withValues(alpha: 0.92)
            : Colors.black.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isActive
                    ? Colors.white.withValues(alpha: 0.55)
                    : accentColor.withValues(alpha: 0.42),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.functions_rounded,
                  size: 15,
                  color: isActive ? Colors.black : accentColor,
                ),
                const SizedBox(width: 4),
                Text(
                  'Sci',
                  style: TextStyle(
                    color: isActive ? Colors.black : Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuoteBanner extends StatelessWidget {
  const _QuoteBanner({
    required this.theme,
    this.compact = false,
  });

  final ReligionThemeData theme;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          theme.headline,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: theme.quoteColor,
            fontSize: compact
                ? (theme.headlineIsScript ? 18 : 13.5)
                : (theme.headlineIsScript ? 22 : 16),
            fontStyle:
                theme.headlineIsScript ? FontStyle.italic : FontStyle.normal,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            shadows: const [
              Shadow(color: Colors.black87, blurRadius: 8),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Container(
              width: 14,
              height: 1,
              color: theme.quoteColor.withValues(alpha: 0.5),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                theme.subheadline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: compact ? 10 : 11.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TopCircleAction extends StatelessWidget {
  const _TopCircleAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: 0.42),
        shape: CircleBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Icon(icon, size: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
