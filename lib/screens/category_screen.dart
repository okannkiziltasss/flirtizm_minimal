import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import '../data/question_catalog.dart';
import '../favorites/favorites_screen.dart';
import '../language/language_controller.dart';
import '../ui/ui.dart';
import 'question_screen.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  BannerAd? _bannerAd;
  bool _bannerLoaded = false;

  // REKLAM KİMLİĞİNİ BURAYA EKLE
  // Android ve iOS için farklı ID'lerin varsa koda platform kontrolü eklenebilir.
  final String _adUnitId = 'ca-app-pub-8372338461852557/9787855752';

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  void _loadBanner() {
    _bannerAd = BannerAd(
      adUnitId: _adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) return;
          setState(() => _bannerLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('AdMob Hatası: $error');
          ad.dispose();
        },
      ),
    );

    _bannerAd!.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageController>();
    final cats = QuestionCatalog.categories;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: NeonText(lang.isEnglish ? "Categories" : "Kategoriler", fontSize: 18),
        actions: [
          IconButton(
            icon: const NeonIcon(Icons.star),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen()),
              );
            },
          ),
        ],
      ),
      body: AppBg(
        imageOpacity: 0.85,
        darken: 0.12,
        child: Column(
          children: [
            const SizedBox(height: kToolbarHeight + 18),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 18,
                  crossAxisSpacing: 18,
                  childAspectRatio: 1.15,
                ),
                itemCount: cats.length,
                itemBuilder: (context, index) {
                  final c = cats[index];
                  final title = lang.isEnglish ? c.enTitle : c.trTitle;
                  final questions = lang.isEnglish ? c.enQuestions : c.trQuestions;

                  final emoji = switch (c.id) {
                    "flirt" => "💌",
                    "romantic" => "💞",
                    "friendly" => "🥳",
                    "which one?" => "❓",
                    "truth" => "👍",
                    "dare" => "💪 ",
                    "18+" => "🔥",
                    "random" => "🎲",
                    _ => "⭐",
                  };

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuestionScreen(
                            categoryId: c.id,
                            title: title,
                            questions: questions,
                          ),
                        ),
                      );
                    },
                    child: AppGlass(
                      radius: 26,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(emoji, style: const TextStyle(fontSize: 32)),
                          const SizedBox(height: 14),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // EKRANIN EN ALTINDAKİ REKLAM ALANI
            if (_bannerLoaded && _bannerAd != null)
              SafeArea(
                top: false,
                child: Container(
                  width: _bannerAd!.size.width.toDouble(),
                  height: _bannerAd!.size.height.toDouble(),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Colors.white10, width: 0.5)),
                  ),
                  child: AdWidget(ad: _bannerAd!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}