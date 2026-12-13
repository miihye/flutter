import 'package:flutter/material.dart';

import 'screens/menu_roulette_screen.dart';
import 'theme/app_theme.dart';

export 'data/menu_data.dart';
export 'models/meal_record.dart';
export 'models/menu_models.dart';
export 'models/user_preferences.dart';
export 'screens/meal_calendar_screen.dart';
export 'screens/menu_roulette_screen.dart';
export 'screens/preferences_screen.dart';
export 'services/delivery_combo_service.dart';
export 'services/recommendation_service.dart';
export 'services/storage_service.dart';
export 'theme/app_theme.dart';
export 'widgets/menu_image_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '뭐 먹지?',
      theme: AppTheme.buildTheme(),
      home: const MenuRouletteScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
