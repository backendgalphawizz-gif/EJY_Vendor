import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:sixvalley_vendor_app/helper/network_info.dart';
import 'package:sixvalley_vendor_app/provider/auth_provider.dart';
import 'package:sixvalley_vendor_app/provider/profile_provider.dart';
import 'package:sixvalley_vendor_app/provider/splash_provider.dart';
import 'package:sixvalley_vendor_app/utill/app_constants.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/images.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/screens/auth/auth_screen.dart';
import 'package:sixvalley_vendor_app/view/screens/dashboard/dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  final int? orderId;

  const SplashScreen({Key? key, this.orderId}) : super(key: key);
  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  bool _isStarting = false;
  bool _navigated = false;
  String? _errorMessage;
  String _versionLabel = '';
  Timer? _watchdog;

  @override
  void initState() {
    super.initState();
    _loadVersion();
    // Soft connectivity listener — never block startup.
    try {
      NetworkInfo.checkConnectivity(context);
    } catch (_) {}

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _route();
    });

    // Absolute failsafe for Play Store installs: never stay on splash forever.
    _watchdog = Timer(const Duration(seconds: 18), () {
      if (!mounted || _navigated) return;
      debugPrint('Splash watchdog fired — forcing AuthScreen');
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.isLoggedIn()) {
        _goToDashboard();
      } else {
        _goToAuth();
      }
    });
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() {
        _versionLabel = 'v${info.version} (${info.buildNumber})';
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    super.dispose();
  }

  Future<void> _route() async {
    if (_isStarting || _navigated) return;
    setState(() {
      _isStarting = true;
      _errorMessage = null;
    });

    try {
      final splashProvider =
          Provider.of<SplashProvider>(context, listen: false);

      final bool isSuccess = await splashProvider
          .initConfig()
          .timeout(const Duration(seconds: 12), onTimeout: () {
        debugPrint('initConfig timed out');
        return false;
      });
      if (!mounted || _navigated) return;

      if (!isSuccess) {
        setState(() {
          _isStarting = false;
          _errorMessage =
              'Unable to connect to server. Check internet and tap Retry.';
        });
        return;
      }

      try {
        splashProvider.initShippingTypeList(context, '');
      } catch (_) {}

      if (!mounted || _navigated) return;

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.isLoggedIn()) {
        // FCM token update must NEVER block navigation (Play SERVICE_NOT_AVAILABLE).
        authProvider.updateToken(context).catchError((Object _) {});

        final profileOk = await _loadProfileSafely();
        if (!mounted || _navigated) return;

        // Keep session on transient profile failures (offline/timeout).
        // Auth only if token was cleared (e.g. 401 via ApiChecker).
        if (!authProvider.isLoggedIn()) {
          _goToAuth();
        } else {
          _goToDashboard();
          if (!profileOk && kDebugMode) {
            debugPrint('Splash: profile load failed; opening Dashboard offline');
          }
        }
      } else {
        _goToAuth();
      }
    } catch (e, st) {
      debugPrint('Splash route error: $e\n$st');
      if (!mounted || _navigated) return;
      setState(() {
        _isStarting = false;
        _errorMessage = 'Something went wrong while starting the app.';
      });
    }
  }

  Future<bool> _loadProfileSafely() async {
    try {
      final result = await Provider.of<ProfileProvider>(context, listen: false)
          .getSellerInfo()
          .timeout(const Duration(seconds: 12));
      return result.isSuccess;
    } catch (e) {
      debugPrint('Splash getSellerInfo failed: $e');
      return false;
    }
  }

  void _goToAuth() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _watchdog?.cancel();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
  }

  void _goToDashboard() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _watchdog?.cancel();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: Dimensions.space24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                        maxWidth: Dimensions.maxContentWidth),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Hero(
                          tag: 'logo',
                          child: Container(
                            padding: const EdgeInsets.all(Dimensions.space16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                  Dimensions.radiusExtraLarge + 4),
                              boxShadow: [
                                BoxShadow(
                                  color: Theme.of(context)
                                      .primaryColor
                                      .withOpacity(.12),
                                  blurRadius: 32,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              Images.whiteLogo,
                              width: 128,
                            ),
                          ),
                        ),
                        const SizedBox(height: Dimensions.space24),
                        Text(
                          AppConstants.appName,
                          textAlign: TextAlign.center,
                          style: ubuntuHeading.copyWith(
                            color: ColorResources.textPrimary(context),
                          ),
                        ),
                        if (_errorMessage != null) ...[
                          const SizedBox(height: Dimensions.space24),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(Dimensions.space16),
                            decoration: BoxDecoration(
                              color: ColorResources.danger.withOpacity(.08),
                              borderRadius: BorderRadius.circular(
                                  Dimensions.radiusDefault),
                              border: Border.all(
                                  color:
                                      ColorResources.danger.withOpacity(.25)),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.wifi_off_rounded,
                                    color: ColorResources.danger, size: 20),
                                const SizedBox(width: Dimensions.space12),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: ubuntuBody.copyWith(
                                      color: ColorResources.danger,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: Dimensions.space20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isStarting
                                  ? null
                                  : () {
                                      _isStarting = false;
                                      _route();
                                    },
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Retry'),
                            ),
                          ),
                          const SizedBox(height: Dimensions.space8),
                          TextButton(
                            onPressed: _goToAuth,
                            child: const Text('Continue to Login'),
                          ),
                        ] else if (_isStarting) ...[
                          const SizedBox(height: Dimensions.space32),
                          SizedBox(
                            width: 26,
                            height: 26,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Theme.of(context).primaryColor),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_versionLabel.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: Dimensions.space16),
                child: Text(
                  _versionLabel,
                  style: ubuntuCaption.copyWith(
                    color: ColorResources.textSecondary(context),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
