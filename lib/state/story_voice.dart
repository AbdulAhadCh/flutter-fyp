import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Who is talking, so each one can get its own voice.
enum VoiceRole { guide, narrator, adult, child }

/// One piece of text to read with one voice.
@immutable
class VoiceLine {
  const VoiceLine(this.text, this.role);
  final String text;
  final VoiceRole role;

  @override
  bool operator ==(Object other) =>
      other is VoiceLine && other.text == text && other.role == role;

  @override
  int get hashCode => Object.hash(text, role);

  @override
  String toString() => 'VoiceLine($role, $text)';
}

const _adultWords = [
  'uncle',
  'aunty',
  'auntie',
  'ammi',
  'abbu',
  'baba',
  'mama',
  'papa',
  'father',
  'mother',
  'dad',
  'mum',
  'mom',
  'miss ',
  'sir',
  'mr ',
  'mrs ',
  'teacher',
  'principal',
  'guard',
  'officer',
  'police',
  'man',
  'woman',
  'lady',
  'driver',
  'shopkeeper',
  'doctor',
  'nurse',
  'grandma',
  'grandpa',
  'nani',
  'nana',
  'dada',
  'dadi',
  'chacha',
  'khala',
  'mamu',
  'phupho',
  'انکل',
  'امی',
  'ابو',
  'بابا',
  'استاد',
  'مس',
  'آنٹی',
  'خالہ',
  'چچا',
  'ماموں',
  'دادی',
  'نانی',
  'ڈرائیور',
  'گارڈ',
  'پولیس',
  'آدمی',
  'عورت',
];

/// Splits story text so words inside quotation marks are read in the voice
/// of whoever says them, and the rest in the [base] voice.
///
/// For "Uncle Hamza says, “This is our secret.” What do you do?" the quote
/// is read in a grown-up's voice and the rest by Dost.
List<VoiceLine> splitVoiceLines(String text, VoiceRole base) {
  final lines = <VoiceLine>[];
  final quote = RegExp(r'[“"]([^”"]+)[”"]');
  var last = 0;
  for (final match in quote.allMatches(text)) {
    final before = text.substring(last, match.start).trim();
    if (before.isNotEmpty) lines.add(VoiceLine(before, base));
    final said = match.group(1)!.trim();
    if (said.isNotEmpty) {
      // Look at the words just before the quote to guess who says it.
      final lead = text
          .substring(match.start < 60 ? 0 : match.start - 60, match.start)
          .toLowerCase();
      final adult = _adultWords.any(lead.contains);
      lines.add(VoiceLine(said, adult ? VoiceRole.adult : VoiceRole.child));
    }
    last = match.end;
  }
  final rest = text.substring(last).trim();
  if (rest.isNotEmpty) lines.add(VoiceLine(rest, base));
  return lines;
}

/// Reads story text aloud with the phone's own text-to-speech voice.
///
/// Works offline with the voices installed on the phone. Every call is
/// safe to make even where speech is not available (for example in tests):
/// errors are swallowed and the app simply stays quiet.
class StoryVoice {
  StoryVoice._();

  static final StoryVoice instance = StoryVoice._();

  FlutterTts? _tts;
  bool _ready = false;
  bool? _urduSet;
  int _generation = 0;

  /// False when the phone has no voice for the chosen language.
  final ValueNotifier<bool> available = ValueNotifier(true);

  /// True while something is being read.
  final ValueNotifier<bool> speaking = ValueNotifier(false);

  /// Can be switched off, for example in tests.
  static bool enabled = true;

  Future<bool> _prepare(bool urdu) async {
    if (!enabled) return false;
    try {
      final tts = _tts ??= FlutterTts();
      if (!_ready) {
        await tts.awaitSpeakCompletion(true);
        _ready = true;
      }
      if (_urduSet != urdu) {
        _urduSet = urdu;
        final options = urdu
            ? const ['ur-PK', 'ur-IN', 'ur']
            : const ['en-IN', 'en-GB', 'en-US'];
        var found = false;
        for (final language in options) {
          final ok = await tts.isLanguageAvailable(language);
          if (ok == true) {
            await tts.setLanguage(language);
            found = true;
            break;
          }
        }
        available.value = found;
      }
      return available.value;
    } catch (_) {
      available.value = false;
      return false;
    }
  }

  /// Reads [lines] one after another. A newer call to [speak] or [stop]
  /// cuts this one off.
  Future<void> speak(List<VoiceLine> lines, {required bool urdu}) async {
    final generation = ++_generation;
    await _stopEngine();
    if (lines.isEmpty || !await _prepare(urdu)) return;
    final tts = _tts!;
    speaking.value = true;
    try {
      for (final line in lines) {
        if (generation != _generation) return;
        final (pitch, rate) = switch (line.role) {
          // Dost: bright and friendly.
          VoiceRole.guide => (1.3, .46),
          // The storyteller: calm and clear.
          VoiceRole.narrator => (1.0, .44),
          // Grown-ups in the story: deeper and slower.
          VoiceRole.adult => (.78, .42),
          // Children in the story: higher.
          VoiceRole.child => (1.5, .48),
        };
        await tts.setPitch(pitch);
        await tts.setSpeechRate(rate);
        await tts.speak(line.text);
      }
    } catch (_) {
      // Speech is a nice extra; never let it break the story.
    } finally {
      if (generation == _generation) speaking.value = false;
    }
  }

  /// Stops reading straight away.
  Future<void> stop() async {
    _generation++;
    speaking.value = false;
    await _stopEngine();
  }

  Future<void> _stopEngine() async {
    final tts = _tts;
    if (tts == null) return;
    try {
      await tts.stop();
    } catch (_) {}
  }
}
