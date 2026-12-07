import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stars the child collects for finishing stories and quizzes.
///
/// Kept on the device, so they are still there the next time she opens the
/// app. Storage failures only cost the memory of the stars; nothing breaks.
class Rewards extends ChangeNotifier {
  static const _kStars = 'rewards_stars';
  static const _kStories = 'rewards_stories';
  static const _kBest = 'rewards_best_scores';

  int stars = 0;
  final Set<String> stories = <String>{};
  final Map<String, int> bestScores = <String, int>{};

  static Future<Rewards> load() async {
    final rewards = Rewards();
    try {
      final sp = await SharedPreferences.getInstance();
      rewards.stars = sp.getInt(_kStars) ?? 0;
      rewards.stories.addAll(sp.getStringList(_kStories) ?? const <String>[]);
      for (final entry in sp.getStringList(_kBest) ?? const <String>[]) {
        final cut = entry.lastIndexOf(':');
        if (cut <= 0) continue;
        final score = int.tryParse(entry.substring(cut + 1));
        if (score != null) rewards.bestScores[entry.substring(0, cut)] = score;
      }
    } catch (_) {
      // A browser that blocks storage still gets a working app.
    }
    return rewards;
  }

  bool hasRead(String storyId) => stories.contains(storyId);

  /// One star the first time she reaches the end of a story.
  Future<bool> finishStory(String storyId) async {
    if (!stories.add(storyId)) return false;
    stars += 1;
    notifyListeners();
    await _write((sp) async {
      await sp.setInt(_kStars, stars);
      await sp.setStringList(_kStories, stories.toList());
    });
    return true;
  }

  /// Stars equal to the answers she got right, counting only the ones that
  /// beat her best run on that surah, so replaying an easy surah is worth
  /// practising but cannot pile up stars.
  Future<int> finishQuiz(String surahKey, int score) async {
    final best = bestScores[surahKey] ?? 0;
    final gained = score > best ? score - best : 0;
    if (score > best) {
      bestScores[surahKey] = score;
      await _write((sp) async {
        await sp.setStringList(
          _kBest,
          bestScores.entries.map((e) => '${e.key}:${e.value}').toList(),
        );
      });
    }
    if (gained > 0) {
      stars += gained;
      notifyListeners();
      await _write((sp) => sp.setInt(_kStars, stars));
    }
    return gained;
  }

  Future<void> _write(Future<void> Function(SharedPreferences) action) async {
    try {
      final sp = await SharedPreferences.getInstance();
      await action(sp);
    } catch (_) {
      // Ignore storage failures; the session still works.
    }
  }
}
