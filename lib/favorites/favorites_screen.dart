import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/question_catalog.dart';
import '../language/language_controller.dart';
import '../ui/ui.dart';
import 'favorites_controller.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<FavoritesController>();
    final lang = context.watch<LanguageController>();

    final Map<String, List<int>> grouped = {};

    for (final key in fav.keys) {
      final parts = key.split('#');
      if (parts.length != 2) continue;

      final catId = parts[0];
      final idx = int.tryParse(parts[1]);
      if (idx == null) continue;

      grouped.putIfAbsent(catId, () => []).add(idx);
    }

    final catIds = grouped.keys.toList()..sort();

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.white, // 👈 Geri ok beyaz oldu
        ),
        title: NeonText(
          lang.isEnglish ? "Favorites" : "Favoriler",
          fontSize: 18,
        ),
      ),
      body: AppBg(
        child: catIds.isEmpty
            ? Center(
          child: NeonText(
            lang.isEnglish ? "No favorites yet." : "Henüz favori soru yok.",
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, kToolbarHeight + 30, 16, 16),
          itemCount: catIds.length,
          itemBuilder: (context, i) {
            final catId = catIds[i];
            final catList = QuestionCatalog.categories.where((c) => c.id == catId);

            if (catList.isEmpty) return const SizedBox();

            final cat = catList.first;
            final title = lang.isEnglish ? cat.enTitle : cat.trTitle;
            final questions = lang.isEnglish ? cat.enQuestions : cat.trQuestions;
            final indexes = List<int>.from(grouped[catId]!)..sort();

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  ...indexes.map((idx) {
                    if (idx < 0 || idx >= questions.length) return const SizedBox();

                    final q = questions[idx];
                    final key = '$catId#$idx';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Dismissible(
                        key: ValueKey(key),
                        direction: DismissDirection.horizontal,

                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            await Share.share(q);
                            return false;
                          }
                          return true;
                        },

                        onDismissed: (_) {
                          fav.toggleKey(key);
                        },

                        background: Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: const Icon(Icons.share, color: Colors.white),
                        ),

                        secondaryBackground: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),

                        child: ListTile(
                          title: Text(
                            q,
                            style: const TextStyle(color: Colors.white),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.star, color: Colors.yellow),
                            onPressed: () => fav.toggleKey(key),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}