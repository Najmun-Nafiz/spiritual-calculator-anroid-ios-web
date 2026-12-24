import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'logic/calculator_engine.dart';
import 'models/calculation_entry.dart';
import 'models/religion_theme.dart';
import 'screens/calculator_screen.dart';
import 'screens/history_screen.dart';
import 'screens/more_screen.dart';
import 'screens/themes_screen.dart';
import 'services/storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SpiritualCalculatorApp());
}

class SpiritualCalculatorApp extends StatelessWidget {
  const SpiritualCalculatorApp({super.key, this.storageService});

  final StorageService? storageService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SoulCalc',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: CalculatorHomeShell(
        storageService: storageService ?? StorageService(),
      ),
    );
  }
}

class CalculatorHomeShell extends StatefulWidget {
  const CalculatorHomeShell({
    super.key,
    required this.storageService,
  });

  final StorageService storageService;

  @override
  State<CalculatorHomeShell> createState() => _CalculatorHomeShellState();
}

class _CalculatorHomeShellState extends State<CalculatorHomeShell> {
  final CalculatorEngine _engine = CalculatorEngine();
  final FocusNode _keyboardFocusNode = FocusNode();

  ReligionType _selectedReligion = ReligionType.islamic;
  bool _autoTheme = true;
  bool _hapticsEnabled = true;
  bool _isScientific = false;
  bool _isSecondFn = false;
  bool _isHyperbolic = false;
  int _tabIndex = 0;
  List<CalculationEntry> _history = [];

  ReligionThemeData get _activeTheme =>
      ReligionThemeData.fromType(_selectedReligion);

  @override
  void initState() {
    super.initState();
    _loadSavedState();
  }

  @override
  void dispose() {
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadSavedState() async {
    final religion = await widget.storageService.loadReligion();
    final autoTheme = await widget.storageService.loadAutoTheme();
    final haptics = await widget.storageService.loadHapticsEnabled();
    final scientific = await widget.storageService.loadScientificMode();
    final history = await widget.storageService.loadHistory();
    if (!mounted) return;
    setState(() {
      _autoTheme = autoTheme;
      _hapticsEnabled = haptics;
      _isScientific = scientific;
      _selectedReligion = autoTheme ? religion : ReligionType.islamic;
      _history = history;
    });
  }

  void _triggerFeedback() {
    if (_hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
  }

  void _handleDigit(String digit) {
    _triggerFeedback();
    setState(() => _engine.pressDigit(digit));
  }

  void _handleDecimal() {
    _triggerFeedback();
    setState(() => _engine.pressDecimal());
  }

  void _handleOperator(String op) {
    _triggerFeedback();
    setState(() => _engine.pressOperator(op));
  }

  void _handleClear() {
    _triggerFeedback();
    setState(() => _engine.pressClear());
  }

  void _handleBackspace() {
    _triggerFeedback();
    setState(() => _engine.pressBackspace());
  }

  void _handleToggleSign() {
    _triggerFeedback();
    setState(() => _engine.pressToggleSign());
  }

  void _handlePercent() {
    _triggerFeedback();
    setState(() => _engine.pressPercent());
  }

  Future<void> _toggleScientificMode() async {
    _triggerFeedback();
    final next = !_isScientific;
    setState(() => _isScientific = next);
    await widget.storageService.saveScientificMode(next);
  }

  void _toggleSecondFn() {
    _triggerFeedback();
    setState(() => _isSecondFn = !_isSecondFn);
  }

  void _toggleHyperbolic() {
    _triggerFeedback();
    setState(() => _isHyperbolic = !_isHyperbolic);
  }

  void _toggleAngleMode() {
    _triggerFeedback();
    setState(() => _engine.toggleAngleMode());
  }

  void _handleConstant(String symbol) {
    _triggerFeedback();
    setState(() => _engine.pressConstant(symbol));
  }

  void _handleOpenParen() {
    _triggerFeedback();
    setState(() => _engine.pressOpenParen());
  }

  void _handleCloseParen() {
    _triggerFeedback();
    setState(() => _engine.pressCloseParen());
  }

  void _handleAns() {
    _triggerFeedback();
    setState(() => _engine.pressAns());
  }

  void _handleExp() {
    _triggerFeedback();
    setState(() => _engine.pressExp());
  }

  void _handleMemory(String action) {
    _triggerFeedback();
    setState(() => _engine.pressMemory(action));
  }

  Future<void> _handleScientificUnary(String fn) async {
    _triggerFeedback();
    CalculationResultRecord? record;
    setState(() {
      record = _engine.applyScientificUnary(fn);
    });
    if (record != null) {
      await _appendHistoryRecord(record!);
    }
  }

  Future<void> _appendHistoryRecord(CalculationResultRecord record) async {
    final entry = CalculationEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      expression: record.expression,
      result: record.result,
      timestamp: DateTime.now(),
      themeAtTime: _selectedReligion,
    );
    setState(() {
      _history = [entry, ..._history].take(100).toList();
    });
    await widget.storageService.saveHistory(_history);
  }

  Future<void> _handleEquals() async {
    _triggerFeedback();
    CalculationResultRecord? record;
    setState(() {
      record = _engine.pressEquals();
    });
    if (record != null) {
      await _appendHistoryRecord(record!);
    }
  }

  Future<void> _selectReligion(ReligionType religion) async {
    _triggerFeedback();
    setState(() {
      _selectedReligion = religion;
    });
    await widget.storageService.saveReligion(religion);
  }

  Future<void> _toggleAutoTheme(bool enabled) async {
    setState(() => _autoTheme = enabled);
    await widget.storageService.saveAutoTheme(enabled);
  }

  Future<void> _toggleHaptics(bool enabled) async {
    setState(() => _hapticsEnabled = enabled);
    await widget.storageService.saveHapticsEnabled(enabled);
  }

  Future<void> _deleteHistoryEntry(String id) async {
    setState(() {
      _history = _history.where((e) => e.id != id).toList();
    });
    await widget.storageService.saveHistory(_history);
  }

  Future<void> _clearHistory() async {
    setState(() => _history = []);
    await widget.storageService.saveHistory([]);
  }

  void _useHistoryEntry(CalculationEntry entry) {
    setState(() {
      _engine.loadValue(entry.result);
      _tabIndex = 0;
    });
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || _tabIndex != 0) {
      return KeyEventResult.ignored;
    }
    final char = event.character;
    if (char != null && RegExp(r'^[0-9]$').hasMatch(char)) {
      _handleDigit(char);
      return KeyEventResult.handled;
    }
    if (char == '.') {
      _handleDecimal();
      return KeyEventResult.handled;
    }
    if (char == '+') {
      _handleOperator('+');
      return KeyEventResult.handled;
    }
    if (char == '-') {
      _handleOperator('-');
      return KeyEventResult.handled;
    }
    if (char == '*') {
      _handleOperator('×');
      return KeyEventResult.handled;
    }
    if (char == '/') {
      _handleOperator('÷');
      return KeyEventResult.handled;
    }
    if (char == '%') {
      _handlePercent();
      return KeyEventResult.handled;
    }
    if (char == '^') {
      _handleOperator('^');
      return KeyEventResult.handled;
    }
    if (char == '(') {
      _handleOpenParen();
      return KeyEventResult.handled;
    }
    if (char == ')') {
      _handleCloseParen();
      return KeyEventResult.handled;
    }
    if (char == '=' ||
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter) {
      _handleEquals();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _handleBackspace();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _handleClear();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = _activeTheme;

    return Focus(
      focusNode: _keyboardFocusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWideDesktop = kIsWeb && constraints.maxWidth > 520;
          final appContent = _buildAppScaffold(theme);

          if (!isWideDesktop) {
            return appContent;
          }

          // Center a sleek mobile preview frame on desktop browsers while
          // keeping native full-screen layout on real mobile devices.
          return Scaffold(
            backgroundColor: const Color(0xFF050A0E),
            body: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.0,
                  colors: [
                    theme.backgroundMid.withValues(alpha: 0.75),
                    const Color(0xFF04070A),
                  ],
                ),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 18,
                    horizontal: 16,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _PhonePreviewFrame(
                        accentColor: theme.accentColor,
                        child: appContent,
                      ),
                      if (constraints.maxWidth > 860) ...[
                        const SizedBox(width: 28),
                        _DesktopQuickThemePanel(
                          activeTheme: theme,
                          onSelectReligion: _selectReligion,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppScaffold(ReligionThemeData theme) {
    return Scaffold(
      backgroundColor: theme.backgroundDark,
      body: IndexedStack(
        index: _tabIndex,
        children: [
          CalculatorScreen(
            theme: theme,
            engine: _engine,
            isScientific: _isScientific,
            isSecondFn: _isSecondFn,
            isHyperbolic: _isHyperbolic,
            onDigit: _handleDigit,
            onDecimal: _handleDecimal,
            onOperator: _handleOperator,
            onEquals: _handleEquals,
            onClear: _handleClear,
            onBackspace: _handleBackspace,
            onToggleSign: _handleToggleSign,
            onPercent: _handlePercent,
            onToggleScientific: _toggleScientificMode,
            onToggleSecondFn: _toggleSecondFn,
            onToggleHyperbolic: _toggleHyperbolic,
            onToggleAngleMode: _toggleAngleMode,
            onScientificUnary: _handleScientificUnary,
            onConstant: _handleConstant,
            onOpenParen: _handleOpenParen,
            onCloseParen: _handleCloseParen,
            onAns: _handleAns,
            onExp: _handleExp,
            onMemory: _handleMemory,
            onOpenThemes: () => setState(() => _tabIndex = 2),
            onOpenHistory: () => setState(() => _tabIndex = 1),
            onOpenSettings: () => setState(() => _tabIndex = 3),
          ),
          HistoryScreen(
            currentTheme: theme,
            entries: _history,
            onUseResult: _useHistoryEntry,
            onDeleteEntry: _deleteHistoryEntry,
            onClearAll: _clearHistory,
          ),
          ThemesScreen(
            currentTheme: theme,
            autoTheme: _autoTheme,
            onSelectReligion: _selectReligion,
            onToggleAutoTheme: _toggleAutoTheme,
          ),
          MoreScreen(
            currentTheme: theme,
            autoTheme: _autoTheme,
            hapticsEnabled: _hapticsEnabled,
            historyCount: _history.length,
            onSelectReligion: _selectReligion,
            onToggleAutoTheme: _toggleAutoTheme,
            onToggleHaptics: _toggleHaptics,
            onClearHistory: _clearHistory,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.navBarColor,
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Calculator',
                  selected: _tabIndex == 0,
                  activeColor: theme.equalsButtonColor,
                  onTap: () => setState(() => _tabIndex = 0),
                ),
                _NavItem(
                  icon: Icons.history_rounded,
                  label: 'History',
                  selected: _tabIndex == 1,
                  activeColor: theme.equalsButtonColor,
                  onTap: () => setState(() => _tabIndex = 1),
                ),
                _NavItem(
                  icon: Icons.palette_outlined,
                  label: 'Themes',
                  selected: _tabIndex == 2,
                  activeColor: theme.equalsButtonColor,
                  onTap: () => setState(() => _tabIndex = 2),
                ),
                _NavItem(
                  icon: Icons.more_horiz_rounded,
                  label: 'More',
                  selected: _tabIndex == 3,
                  activeColor: theme.equalsButtonColor,
                  onTap: () => setState(() => _tabIndex = 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? activeColor : Colors.white.withValues(alpha: 0.62);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhonePreviewFrame extends StatelessWidget {
  const _PhonePreviewFrame({
    required this.accentColor,
    required this.child,
  });

  final Color accentColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 392,
      height: 820,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height - 36,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(42),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 4,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.22),
            blurRadius: 42,
            spreadRadius: 2,
          ),
          const BoxShadow(
            color: Colors.black87,
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(38),
        child: child,
      ),
    );
  }
}

class _DesktopQuickThemePanel extends StatelessWidget {
  const _DesktopQuickThemePanel({
    required this.activeTheme,
    required this.onSelectReligion,
  });

  final ReligionThemeData activeTheme;
  final ValueChanged<ReligionType> onSelectReligion;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mobile Preview',
            style: TextStyle(
              color: activeTheme.quoteColor,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Switch religion theme live or use your keyboard to calculate.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 14),
          ...ReligionThemeData.all.map((t) {
            final selected = t.id == activeTheme.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: selected
                    ? t.equalsButtonColor.withValues(alpha: 0.22)
                    : Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onSelectReligion(t.id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? t.accentColor
                            : Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(t.badgeIcon, size: 18, color: t.quoteColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            t.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (selected)
                          Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: t.accentColor,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
