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

  // GEÇİŞ REKLAMI DEĞİŞKENLERİ
  InterstitialAd? _interstitialAd;

  @override
  void initState() {
    super.initState();
    _loadBanner();
    _loadInterstitial(); // Geçiş reklamını önceden yükle
  }

  // --- REKLAM FONKSİYONLARI ---

  void _loadBanner() {
    // Kendi Banner Ad Unit ID'ni buraya yapıştır
    const String bannerId = 'ca-app-pub-8372338461852557/9787855752'; // TEST ID

    _bannerAd = BannerAd(
      adUnitId: bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (!mounted) return;
          setState(() => _bannerLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
        },
      ),
    );
    _bannerAd!.load();
  }

  void _loadInterstitial() {
    // Kendi Interstitial Ad Unit ID'ni buraya yapıştır
    const String interstitialId = 'ca-app-pub-8372338461852557/5848610744'; // TEST ID

    InterstitialAd.load(
      adUnitId: interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
        },
      ),
    );
  }

  void _showInterstitial() {
    if (_interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _loadInterstitial(); // Reklam kapatılınca yenisini yükle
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

  // --- BUTON FONKSİYONLARI ---

  void next() {
    setState(() {
      index = (index + 1) % widget.questions.length;
      seen++;
    });

    // Her kInterstitialEvery (4) soruda bir reklam göster
    if (seen % kInterstitialEvery == 0) {
      _showInterstitial();
    }
  }

  void shareQuestion() {
    Share.share(widget.questions[index]);
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.questions[index];
    final fav = context.watch<FavoritesController>();
    final favKey = QuestionCatalog.keyOf(categoryId: widget.categoryId, index: index);
    final isFav = fav.isFavoriteKey(favKey);

    final double bannerH = (_bannerLoaded && _bannerAd != null)
        ? _bannerAd!.size.height.toDouble()
        : 0.0;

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
                    AppGlass(
                      radius: 22,
                      padding: const EdgeInsets.all(18),
                      child: SizedBox(
                        height: 175,
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 360),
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
                    // Reklamın butonun altında kalmaması için Spacer'dan sonra boşluk
                    SizedBox(height: bannerH + 120 + buttonLift),
                  ],
                ),
              ),
            ),
            // İLERİ BUTONU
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
            // BANNER REKLAMI
            if (_bannerLoaded && _bannerAd != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Container(
                    color: Colors.transparent,
                    height: _bannerAd!.size.height.toDouble(),
                    width: _bannerAd!.size.width.toDouble(),
                    child: Center(child: AdWidget(ad: _bannerAd!)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}