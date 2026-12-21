import 'package:flutter/foundation.dart';

enum GameMode {
  live(
    'Live-Modus',
    'Der Spielemaster zeigt die Fragen. Die Teams antworten vor Ort, der Spielemaster bewertet mit Richtig oder Falsch.',
  ),
  input(
    'Eingabe-Modus',
    'Das Team tippt die Antwort ein. Das Spiel prüft automatisch und vergibt die Punkte.',
  );

  const GameMode(this.label, this.description);

  final String label;
  final String description;
}

class Team {
  Team(this.name);

  String name;
  int score = 0;
}

/// Spielstand einer Sitzung (Modus, Teams, Punkte, bereits gespielte Fragen).
class GameState extends ChangeNotifier {
  GameState._();
  static final GameState instance = GameState._();

  static const int maxTeams = 4;

  GameMode mode = GameMode.live;
  final List<Team> teams = [Team('Team 1'), Team('Team 2')];
  int activeIndex = 0;
  final Set<String> _used = {};

  void setMode(GameMode newMode) {
    mode = newMode;
    notifyListeners();
  }

  bool isUsed(String key) => _used.contains(key);

  Team? get activeTeam {
    if (teams.isEmpty) return null;
    return teams[activeIndex < teams.length ? activeIndex : 0];
  }

  void setActive(int index) {
    activeIndex = index;
    notifyListeners();
  }

  void addTeam() {
    if (teams.length >= maxTeams) return;
    teams.add(Team('Team ${teams.length + 1}'));
    notifyListeners();
  }

  void removeTeam(int index) {
    if (teams.length <= 1) return;
    teams.removeAt(index);
    if (activeIndex >= teams.length) activeIndex = teams.length - 1;
    notifyListeners();
  }

  void rename(int index, String name) {
    teams[index].name = name;
    notifyListeners();
  }

  /// Beendet eine Frage. [correct]: true = Punkte gutschreiben, false = abziehen, null = keine Punkte.
  void finishQuestion(String key, int points, bool? correct) {
    _used.add(key);
    final team = activeTeam;
    if (team != null && correct != null) {
      team.score += correct ? points : -points;
    }
    notifyListeners();
  }

  void resetScores() {
    for (final team in teams) {
      team.score = 0;
    }
    notifyListeners();
  }

  void resetBoard() {
    _used.clear();
    notifyListeners();
  }
}
