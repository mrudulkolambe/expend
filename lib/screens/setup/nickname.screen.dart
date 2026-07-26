import 'package:expend/constants/colors.dart';
import 'package:expend/constants/size.dart';
import 'package:expend/services/config.service.dart';
import 'package:expend/widgets/textfield.dart';
import 'package:expend/widgets/button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class NicknameScreen extends StatefulWidget {
  const NicknameScreen({super.key});

  @override
  State<NicknameScreen> createState() => _NicknameScreenState();
}

class _NicknameScreenState extends State<NicknameScreen> {
  String _nickname = "";
  late final TextEditingController _nicknameController;
  bool _isLoading = false;

  final appConfig = AppConfigService();

  @override
  void initState() {
    super.initState();
    _nicknameController = TextEditingController(text: _nickname);
    _loadNickname();
  }

  Future<void> _loadNickname() async {
    final config = await appConfig.getConfig();
    if (config.user != null) {
      setState(() {
        _nickname = config.user!;
        _nicknameController.text = _nickname;
      });
    }
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  void _nextStep() async {
    HapticFeedback.mediumImpact();
    if (_nickname.trim().isEmpty) {
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      await appConfig.setUser(_nickname.trim());
      if (!mounted) return;
      context.push('/setup/wallet');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasName = _nickname.trim().isNotEmpty;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColor.BACKGROUND_COLOR,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSize.SCREEN_PADDING,
                    vertical: 24.0,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      const Text(
                        "What's your name?",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'We will use this to greet you.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 48),

                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: hasName
                                ? [
                                    const Color(0xFFFF7B52),
                                    const Color(0xFF4FA0F9),
                                  ]
                                : [
                                    AppColor.CARD_BACKGROUND_COLOR,
                                    AppColor.CARD_BACKGROUND_COLOR,
                                  ],
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.05),
                            width: 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: hasName
                            ? Text(
                                _nickname.trim()[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 44,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : const Icon(
                                Icons.person_outline_rounded,
                                size: 48,
                                color: Colors.white30,
                              ),
                      ),
                      const SizedBox(height: 56),

                      AppTextField(
                        label: 'Your Nickname',
                        hint: 'e.g. Mrudul',
                        controller: _nicknameController,
                        onChanged: (val) {
                          setState(() {
                            _nickname = val;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              _buildBottomControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    final hasName = _nickname.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSize.SCREEN_PADDING,
        vertical: 24.0,
      ),
      child: Row(
        children: [
          Expanded(
            child: AppButton(
              text: 'Next',
              onPressed: hasName ? _nextStep : null,
              isLoading: _isLoading,
            ),
          ),
        ],
      ),
    );
  }
}
