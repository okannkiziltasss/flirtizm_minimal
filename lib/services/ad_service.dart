import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../favorites/favorites_controller.dart';
import '../data/question_catalog.dart';
import '../ui/ui.dart';

class QuestionScreen extends StatefulWidget {
  final String categoryId;
  final String title;
  final List<String> questions;

  const QuestionScreen({
    super.key,
    required this.categoryId,
    required this.title,
    required this.questions,
  });

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  int index = 0;
  int seen = 0;

  static const int kInterstitialEvery = 4;

  BannerAd? _bannerAd;
  bool _bannerLoaded = false;

  // ✅ GEÇİŞ REKLAMI İÇİN DEĞİŞKEN
  InterstitialAd? _interstitialAd;

  // ✅ Kendi ID’lerinizi buraya yazın
  final String myBannerId = 'ca-app-pub-8372338461852557/9787855752';
  final String myInterstitialId = 'ca-app-pub-8372338461852557/5848610744';

  @override
  void initState() {
    super.initState();
    _loadBanner();
    _loadInterstitial(); // Geçiş reklamını önceden hazırla
  }

  // --- REKLAM YÜKLEME FONKSİYONLARI ---

  void _loadBanner() {
    final banner = BannerAd(
      adUnitId: myBannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (!mounted) return;
          setState(() => _bannerLoaded = true);
        },
        onAdFailedToLoad: (ad, error) => ad.dispose(),
      ),
    );

    banner.load();
    _bannerAd = banner;
  }

  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: myInterstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) => _interstitialAd = null,
      ),
    );
  }

  void _showInterstitial() {
    if (_interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _loadInterstitial(); // Reklam kapanınca yenisini yükle
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _loadInterstitial();
        },
      );
      _interstitialAd!.show();
      _interstitialAd = null;
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose(); // Bellek sızıntısını önlemek için önemli
    super.dispose();
  }

  void next() {
    setState(() {
      index = (index + 1) % widget.questions.length;
      seen++;
    });

    // ✅ Her 4 soruda bir reklam göster
    if (seen % kInterstitialEvery == 0) {
      _showInterstitial();
    }
  }

  void shareQuestion() {
    final question = widget.questions[index];
    Share.share(question);
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.questions[index];
    final fav = context.watch<FavoritesController>();
    final favKey = QuestionCatalog.keyOf(categoryId: widget.categoryId, index: index);
    final isFav = fav.isFavoriteKey(favKey);

    final double bannerH =
    (_bannerLoaded && _bannerAd != null) ? _bannerAd!.size.height.toDouble() : 0.0;

    const double buttonLift = 60;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: NeonText(widget.title, fontSize: 18),
        actions: [
          IconButton(
            icon: const NeonIcon(Icons.share),
            onPressed: shareQuestion,
          ),
        ],
      ),
      body: AppBg(
        imageOpacity: 0.85,
        darken: 0.12,
        child: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  children: [
                    const SizedBox(height: kToolbarHeight + 12),
                    const SizedBox(height: 25),
                    AppGlass(
                      radius: 22,
                      padding: const EdgeInsets.all(18),
                      child: SizedBox(
                        height: 175,
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 360),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, anim) {
                              final fade = anim;
                              final slide = Tween<Offset>(
                                begin: const Offset(0, 0.06),
                                end: Offset.zero,
                              ).animate(anim);

                              final rotate = Tween<double>(
                                begin: -0.055,
                                end: 0.0,
                              ).animate(anim);

                              return FadeTransition(
                                opacity: fade,
                                child: SlideTransition(
                                  position: slide,
                                  child: AnimatedBuilder(
                                    animation: rotate,
                                    builder: (_, __) => Transform.rotate(
                                      angle: rotate.value,
                                      child: child,
                                    ),
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              q,
                              key: ValueKey(q),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    IconButton(
                      icon: Icon(isFav ? Icons.star : Icons.star_border),
                      color: Colors.white,
                      onPressed: () => fav.toggleKey(favKey),
                    ),
                    const Spacer(),
                    SizedBox(height: bannerH + 120 + buttonLift),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: bannerH + 22 + buttonLift,
              child: Center(
                child: GlowPulseButton(
                  icon: Icons.arrow_forward_ios_rounded,
                  iconSize: 40,
                  onTap: next,
                ),
              ),
            ),
            if (_bannerLoaded && _bannerAd != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Container(
                    height: _bannerAd!.size.height.toDouble(),
                    width: _bannerAd!.size.width.toDouble(),
                    alignment: Alignment.center,
                    child: AdWidget(ad: _bannerAd!),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}