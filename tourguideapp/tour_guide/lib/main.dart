import 'package:flutter/material.dart';

import 'app.dart';
import 'core/firebase/firebase_setup.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repositories = await setUpFirebaseBackend();
  runApp(TourGuideApp(repositories: repositories));
}
