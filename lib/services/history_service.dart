import 'package:shared_preferences/shared_preferences.dart';

class HistoryService {
  static const String _key = 'search_history';

  Future<List<String>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  Future<void> addToHistory(String query) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = await getHistory();
    history.remove(query);
    history.insert(0, query);
    if (history.length > 5) {
      history = history.sublist(0, 5);
    }
    await prefs.setStringList(_key, history);
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}