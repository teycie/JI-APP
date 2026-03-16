import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = DiaryAppState();
  await appState.initialize();
  runApp(DiaryApp(appState: appState));
}

const List<MoodOption> moodOptions = <MoodOption>[
  MoodOption(key: 'great', label: 'Great', emoji: '😊'),
  MoodOption(key: 'good', label: 'Good', emoji: '🙂'),
  MoodOption(key: 'excited', label: 'Excited', emoji: '🤩'),
  MoodOption(key: 'love', label: 'Loved', emoji: '🥰'),
  MoodOption(key: 'neutral', label: 'Neutral', emoji: '😐'),
  MoodOption(key: 'tired', label: 'Tired', emoji: '🥱'),
  MoodOption(key: 'bad', label: 'Bad', emoji: '😞'),
  MoodOption(key: 'angry', label: 'Angry', emoji: '😠'),
  MoodOption(key: 'terrible', label: 'Terrible', emoji: '😢'),
];

class DiaryApp extends StatelessWidget {
  const DiaryApp({super.key, required this.appState});

  final DiaryAppState appState;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          title: 'My Diary',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: appState.isUnlocked
              ? HomeScreen(appState: appState)
              : LockScreen(appState: appState),
        );
      },
    );
  }
}

ThemeData buildTheme(Brightness brightness) {
  final bool isDark = brightness == Brightness.dark;
  const Color accent = Color(0xFFFF7AA2);
  final Color background = isDark
      ? const Color(0xFF1E1E2E)
      : const Color(0xFFFFF8F6);
  final Color card = isDark ? const Color(0xFF2A2A3B) : Colors.white;
  final Color text = isDark ? const Color(0xFFF1F1F1) : const Color(0xFF333333);
  final Color muted = isDark
      ? const Color(0xFFB8B9C9)
      : const Color(0xFF7A6F75);
  final ColorScheme colorScheme = ColorScheme(
    brightness: brightness,
    primary: accent,
    onPrimary: Colors.white,
    secondary: accent,
    onSecondary: Colors.white,
    error: const Color(0xFFB3261E),
    onError: Colors.white,
    surface: card,
    onSurface: text,
    surfaceContainerHighest: isDark
        ? const Color(0xFF34344A)
        : const Color(0xFFFFEEF2),
    onSurfaceVariant: muted,
    outline: isDark ? const Color(0xFF52536A) : const Color(0xFFE3CDD4),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: text,
      elevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: text,
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardColor: card,
    dividerColor: colorScheme.outline,
    textTheme: Typography.blackMountainView.apply(
      bodyColor: text,
      displayColor: text,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: colorScheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: colorScheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: accent, width: 1.5),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: accent,
      foregroundColor: Colors.white,
    ),
  );
}

class DiaryAppState extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _entriesKey = 'entries';
  static const String _passcodeKey = 'passcode';

  late final SharedPreferences _preferences;
  bool _isDarkMode = false;
  bool _isUnlocked = false;
  String? _passcode;
  List<DiaryEntry> _entries = <DiaryEntry>[];

  bool get isDarkMode => _isDarkMode;
  bool get isUnlocked => _isUnlocked;
  String? get passcode => _passcode;
  List<DiaryEntry> get entries => List<DiaryEntry>.unmodifiable(_entries);

  Future<void> initialize() async {
    _preferences = await SharedPreferences.getInstance();
    _isDarkMode = _preferences.getString(_themeKey) == 'dark';
    _passcode = _preferences.getString(_passcodeKey);
    final String? rawEntries = _preferences.getString(_entriesKey);
    if (rawEntries != null && rawEntries.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(rawEntries) as List<dynamic>;
      _entries =
          decoded
              .map(
                (dynamic item) =>
                    DiaryEntry.fromJson(item as Map<String, dynamic>),
              )
              .toList()
            ..sort((DiaryEntry a, DiaryEntry b) => b.date.compareTo(a.date));
    }
    _isUnlocked = false;
  }

  Future<bool> submitPasscode(String value) async {
    final String trimmed = value.trim();
    if (trimmed.length < 4) {
      return false;
    }

    if (_passcode == null) {
      _passcode = trimmed;
      await _preferences.setString(_passcodeKey, trimmed);
      _isUnlocked = true;
      notifyListeners();
      return true;
    }

    if (trimmed == _passcode) {
      _isUnlocked = true;
      notifyListeners();
      return true;
    }

    return false;
  }

  void lock() {
    if (_passcode == null) {
      return;
    }
    _isUnlocked = false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await _preferences.setString(_themeKey, _isDarkMode ? 'dark' : 'light');
    notifyListeners();
  }

  DiaryEntry? entryById(String id) {
    for (final DiaryEntry entry in _entries) {
      if (entry.id == id) {
        return entry;
      }
    }
    return null;
  }

  List<DiaryEntry> entriesForDay(DateTime day) {
    return _entries
        .where((DiaryEntry entry) => isSameDay(entry.date, day))
        .toList();
  }

  Future<void> saveEntry(DiaryEntry entry) async {
    final int existingIndex = _entries.indexWhere(
      (DiaryEntry item) => item.id == entry.id,
    );
    if (existingIndex >= 0) {
      _entries[existingIndex] = entry;
    } else {
      _entries.add(entry);
    }
    _entries.sort((DiaryEntry a, DiaryEntry b) => b.date.compareTo(a.date));
    await _persistEntries();
    notifyListeners();
  }

  Future<void> deleteEntry(String id) async {
    _entries.removeWhere((DiaryEntry entry) => entry.id == id);
    await _persistEntries();
    notifyListeners();
  }

  Future<void> _persistEntries() async {
    final String payload = jsonEncode(
      _entries.map((DiaryEntry entry) => entry.toJson()).toList(),
    );
    await _preferences.setString(_entriesKey, payload);
  }
}

class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.appState});

  final DiaryAppState appState;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final TextEditingController _controller = TextEditingController();
  String? _error;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final bool success = await widget.appState.submitPasscode(_controller.text);

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
      _error = success
          ? null
          : 'Enter at least 4 digits and use the saved lock code.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool hasPasscode = widget.appState.passcode != null;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(
                    height: 88,
                    width: 88,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    alignment: Alignment.center,
                    child: Text('📔', style: theme.textTheme.displaySmall),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    hasPasscode ? 'Unlock My Diary' : 'Create Your Diary Lock',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    hasPasscode
                        ? 'Use your saved code to open your entries.'
                        : 'Set a simple 4-digit code for this starter Flutter version.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _controller,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 8,
                    decoration: const InputDecoration(
                      labelText: 'Passcode',
                      counterText: '',
                    ),
                    onSubmitted: (_) => _submit(),
                  ),
                  if (_error != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      _isSubmitting
                          ? 'Please wait...'
                          : hasPasscode
                          ? 'Unlock'
                          : 'Save Lock',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.appState});

  final DiaryAppState appState;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (BuildContext context, Widget? child) {
        final List<DiaryEntry> entries = appState.entries;
        final ThemeData theme = Theme.of(context);
        final ColorScheme colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Diary'),
            actions: <Widget>[
              IconButton(
                tooltip: 'Toggle theme',
                onPressed: appState.toggleTheme,
                icon: Icon(
                  appState.isDarkMode
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
              ),
              IconButton(
                tooltip: 'Calendar',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          CalendarScreen(appState: appState),
                    ),
                  );
                },
                icon: const Icon(Icons.calendar_month_outlined),
              ),
              if (appState.passcode != null)
                IconButton(
                  tooltip: 'Lock diary',
                  onPressed: appState.lock,
                  icon: const Icon(Icons.lock_outline),
                ),
            ],
          ),
          body: CustomScrollView(
            slivers: <Widget>[
              if (entries.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No entries yet. Tap the + button to write your first note.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                )
              else
                SliverList.separated(
                  itemCount: entries.length,
                  itemBuilder: (BuildContext context, int index) {
                    final DiaryEntry entry = entries[index];
                    return EntryCard(
                      entry: entry,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext context) =>
                                EntryDetailScreen(
                                  appState: appState,
                                  entryId: entry.id,
                                ),
                          ),
                        );
                      },
                      onDelete: () => appState.deleteEntry(entry.id),
                    );
                  },
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 12),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      WriteEntryScreen(appState: appState),
                ),
              );
            },
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}

class WriteEntryScreen extends StatefulWidget {
  const WriteEntryScreen({super.key, required this.appState, this.entryId});

  final DiaryAppState appState;
  final String? entryId;

  @override
  State<WriteEntryScreen> createState() => _WriteEntryScreenState();
}

class _WriteEntryScreenState extends State<WriteEntryScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  String _selectedMood = moodOptions.first.key;

  Future<void> _openMoodPicker() async {
    final String? chosenMood = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        final ThemeData theme = Theme.of(context);
        final List<MoodOption> otherMoods = moodOptions
            .where((MoodOption mood) => mood.key != _selectedMood)
            .toList();

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: otherMoods.map((MoodOption mood) {
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.of(context).pop(mood.key),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      mood.emoji,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );

    if (!mounted || chosenMood == null) {
      return;
    }

    setState(() {
      _selectedMood = chosenMood;
    });
  }

  @override
  void initState() {
    super.initState();
    final DiaryEntry? existingEntry = widget.entryId == null
        ? null
        : widget.appState.entryById(widget.entryId!);
    _titleController = TextEditingController(text: existingEntry?.title ?? '');
    _contentController = TextEditingController(
      text: existingEntry?.content ?? '',
    );
    _selectedMood = existingEntry?.mood ?? moodOptions.first.key;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final DateTime now = DateTime.now();
    final DiaryEntry entry = DiaryEntry(
      id: widget.entryId ?? now.microsecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      mood: _selectedMood,
      date: now,
    );

    await widget.appState.saveEntry(entry);

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.entryId != null;
    final ThemeData theme = Theme.of(context);
    final MoodOption selectedMood = moodForKey(_selectedMood);
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Entry' : 'New Entry')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: TextFormField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(labelText: 'Title'),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter a title.';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      InkWell(
                        onTap: _openMoodPicker,
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          width: 56,
                          height: 56,
                          child: Center(
                            child: Text(
                              selectedMood.emoji,
                              style: theme.textTheme.headlineSmall,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contentController,
                minLines: 10,
                maxLines: 14,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'What happened today?',
                  alignLabelWithHint: true,
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Write something before saving.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(isEditing ? 'Update Entry' : 'Save Entry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EntryDetailScreen extends StatelessWidget {
  const EntryDetailScreen({
    super.key,
    required this.appState,
    required this.entryId,
  });

  final DiaryAppState appState;
  final String entryId;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (BuildContext context, Widget? child) {
        final DiaryEntry? entry = appState.entryById(entryId);
        if (entry == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Entry')),
            body: const Center(child: Text('This entry no longer exists.')),
          );
        }

        final MoodOption mood = moodForKey(entry.mood);
        final ThemeData theme = Theme.of(context);
        final ColorScheme colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Entry'),
            actions: <Widget>[
              IconButton(
                tooltip: 'Edit entry',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) => WriteEntryScreen(
                        appState: appState,
                        entryId: entry.id,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete entry',
                onPressed: () async {
                  final bool? shouldDelete = await showDialog<bool>(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text('Delete entry?'),
                        content: const Text('This action cannot be undone.'),
                        actions: <Widget>[
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text('Delete'),
                          ),
                        ],
                      );
                    },
                  );
                  if (shouldDelete == true) {
                    await appState.deleteEntry(entry.id);
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  }
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            entry.title,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(mood.emoji, style: theme.textTheme.headlineMedium),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${mood.label} • ${formatEntryTimestamp(entry.date)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      entry.content,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.appState});

  final DiaryAppState appState;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (BuildContext context, Widget? child) {
        final List<DiaryEntry> dayEntries = widget.appState.entriesForDay(
          _selectedDay,
        );
        final ThemeData theme = Theme.of(context);
        final ColorScheme colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Calendar')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(28),
                ),
                padding: const EdgeInsets.all(12),
                child: CalendarDatePicker(
                  initialDate: _selectedDay,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                  onDateChanged: (DateTime value) {
                    setState(() {
                      _selectedDay = value;
                    });
                  },
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Entries on ${formatEntryDate(_selectedDay)}',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (dayEntries.isEmpty)
                Text(
                  'No entries for this day.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                )
              else
                ...dayEntries.map(
                  (DiaryEntry entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: EntryCard(
                      entry: entry,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext context) =>
                                EntryDetailScreen(
                                  appState: widget.appState,
                                  entryId: entry.id,
                                ),
                          ),
                        );
                      },
                      onDelete: () => widget.appState.deleteEntry(entry.id),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class EntryCard extends StatelessWidget {
  const EntryCard({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  final DiaryEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final MoodOption mood = moodForKey(entry.mood);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              entry.title,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        formatEntryTimestamp(entry.date),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        entry.preview,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(mood.emoji, style: theme.textTheme.titleLarge),
                    IconButton(
                      tooltip: 'Delete entry',
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DiaryEntry {
  const DiaryEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.mood,
    required this.date,
  });

  final String id;
  final String title;
  final String content;
  final String mood;
  final DateTime date;

  String get preview {
    final String compact = content.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (compact.length <= 120) {
      return compact;
    }
    return '${compact.substring(0, 117)}...';
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'content': content,
      'mood': mood,
      'date': date.toIso8601String(),
    };
  }

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      mood: json['mood'] as String,
      date: DateTime.parse(json['date'] as String),
    );
  }
}

class MoodOption {
  const MoodOption({
    required this.key,
    required this.label,
    required this.emoji,
  });

  final String key;
  final String label;
  final String emoji;
}

MoodOption moodForKey(String key) {
  for (final MoodOption option in moodOptions) {
    if (option.key == key) {
      return option;
    }
  }
  return moodOptions.first;
}

bool isSameDay(DateTime first, DateTime second) {
  return first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

String formatEntryDate(DateTime date) {
  const List<String> months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

String formatEntryTimestamp(DateTime date) {
  final int rawHour = date.hour % 12;
  final int hour = rawHour == 0 ? 12 : rawHour;
  final String minute = date.minute.toString().padLeft(2, '0');
  final String suffix = date.hour >= 12 ? 'PM' : 'AM';
  return '${formatEntryDate(date)} at $hour:$minute $suffix';
}
