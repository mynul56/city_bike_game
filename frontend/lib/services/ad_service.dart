import 'dart:io';

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:logger/logger.dart';

import '../core/constants/game_constants.dart';

class AdService {
  final Logger _log = Logger();

  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;

  bool _interstitialReady = false;
  bool _rewardedReady = false;

  // ── Initialization ────────────────────────────────────────────────────────

  Future<void> initialize() async {
    await MobileAds.instance.initialize();
    loadInterstitial();
    loadRewarded();
  }

  // ── Interstitial ──────────────────────────────────────────────────────────

  void loadInterstitial() {
    InterstitialAd.load(
      adUnitId: Platform.isIOS ? GameConstants.interstitialAdUnitIos : GameConstants.interstitialAdUnitAndroid,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialReady = true;
          _log.d('Interstitial ad loaded');
        },
        onAdFailedToLoad: (error) {
          _log.w('Interstitial failed: ${error.message}');
          _interstitialReady = false;
        },
      ),
    );
  }

  Future<bool> showInterstitial() async {
    if (!_interstitialReady || _interstitialAd == null) return false;
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialReady = false;
        loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, err) {
        ad.dispose();
        _interstitialReady = false;
        loadInterstitial();
      },
    );
    await _interstitialAd!.show();
    return true;
  }

  // ── Rewarded ──────────────────────────────────────────────────────────────

  void loadRewarded() {
    RewardedAd.load(
      adUnitId: Platform.isIOS ? GameConstants.rewardedAdUnitIos : GameConstants.rewardedAdUnitAndroid,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _rewardedReady = true;
          _log.d('Rewarded ad loaded');
        },
        onAdFailedToLoad: (error) {
          _log.w('Rewarded failed: ${error.message}');
          _rewardedReady = false;
        },
      ),
    );
  }

  /// Returns true if the user earned a reward.
  Future<bool> showRewarded() async {
    if (!_rewardedReady || _rewardedAd == null) return false;
    bool rewarded = false;
    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedReady = false;
        loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (ad, err) {
        ad.dispose();
        _rewardedReady = false;
        loadRewarded();
      },
    );
    await _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) => rewarded = true,
    );
    return rewarded;
  }

  bool get isRewardedReady => _rewardedReady;
  bool get isInterstitialReady => _interstitialReady;

  void dispose() {
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
  }
}
