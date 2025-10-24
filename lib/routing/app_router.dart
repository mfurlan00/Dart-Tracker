import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import '../features/analytics/analytics_page.dart';
import '../features/home/home_page.dart';
import '../features/home/matches_history_page.dart';
import '../features/new_match/new_match_wizard_page.dart';
import '../features/players/player_detail_page.dart';
import '../features/players/player_form_page.dart';
import '../features/players/players_page.dart';
import '../features/scoring/scoring_page.dart';
import '../features/settings/settings_page.dart';

final appRouterProvider = Provider<AppRouter>((ref) => AppRouter());

class AppRouter {
  AppRouter();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case HomePage.routeName:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case PlayersPage.routeName:
        return MaterialPageRoute(builder: (_) => const PlayersPage());
      case PlayerFormPage.routeName:
        final args = settings.arguments as PlayerFormPageArgs?;
        return MaterialPageRoute(builder: (_) => PlayerFormPage(args: args));
      case PlayerDetailPage.routeName:
        final args = settings.arguments as PlayerDetailPageArgs;
        return MaterialPageRoute(builder: (_) => PlayerDetailPage(args: args));
      case NewMatchWizardPage.routeName:
        return MaterialPageRoute(builder: (_) => const NewMatchWizardPage());
      case ScoringPage.routeName:
        final args = settings.arguments as ScoringPageArgs;
        return MaterialPageRoute(builder: (_) => ScoringPage(args: args));
      case AnalyticsPage.routeName:
        return MaterialPageRoute(builder: (_) => const AnalyticsPage());
      case SettingsPage.routeName:
        return MaterialPageRoute(builder: (_) => const SettingsPage());
      case MatchesHistoryPage.routeName:
        return MaterialPageRoute(builder: (_) => const MatchesHistoryPage());
    }
    return null;
  }
}