import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'services/app_state.dart';
import 'services/local_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  final storage = await LocalStorage.create();
  final appState = AppState(storage);
  await appState.init();
  if (kShots && !appState.isLoggedIn) {
    await appState.login(email: 'meifta@flowtask.app', password: 'password123', keepFocused: false);
  }
  runApp(FlowTaskApp(appState: appState));
}
