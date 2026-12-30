import 'package:material_ui/material_ui.dart';

import 'pages/home_page.dart';
import 'services/movie_service.dart';

void main() => runApp(const CineClubApp());

class CineClubApp extends StatelessWidget {
  const CineClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ciné-club',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: HomePage(service: MovieService()),
    );
  }
}
