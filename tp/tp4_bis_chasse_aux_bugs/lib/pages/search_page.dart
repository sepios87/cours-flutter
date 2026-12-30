import 'dart:async';

import 'package:material_ui/material_ui.dart';

class SearchPage extends StatefulWidget {
  final Future<List<String>> Function(String query) search;

  const SearchPage({super.key, required this.search});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final controller = TextEditingController();
  Timer? timer;
  List<String> results = [];
  bool isLoading = false;

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  // Attend 300 ms après la dernière frappe avant de chercher
  void onChanged(String text) {
    timer = Timer(const Duration(milliseconds: 300), () => runSearch(text));
  }

  Future<void> runSearch(String query) async {
    setState(() => isLoading = true);
    final found = await widget.search(query);
    // La page est fermée, ou le texte a changé entre-temps
    if (!mounted || query != controller.text) return;
    setState(() {
      results = found;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recherche')),
      body: Column(
        children: [
          TextField(controller: controller, onChanged: onChanged),
          if (isLoading) const LinearProgressIndicator(),
          Expanded(
            child: ListView(
              children: [for (final title in results) ListTile(title: Text(title))],
            ),
          ),
        ],
      ),
    );
  }
}
