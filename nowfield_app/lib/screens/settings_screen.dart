import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/api_service.dart';
import 'earnings_screen.dart';

/// Spec #50: Dedicated Scrollable Settings & Account Management Screen
class SettingsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> initialUsers;

  const SettingsScreen({
    super.key,
    this.initialUsers = const [],
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late List<Map<String, dynamic>> _allUsers;

  @override
  void initState() {
    super.initState();
    _allUsers = List<Map<String, dynamic>>.from(widget.initialUsers);
    if (_allUsers.isEmpty) {
      _refreshUsers();
    }
  }

  Future<void> _refreshUsers() async {
    final users = await ApiService.getAllUsers();
    if (mounted) {
      setState(() {
        _allUsers = users;
      });
    }
  }

  String _countryToLocationLabel(String? countryCode) {
    switch (countryCode?.toUpperCase()) {
      case 'KR':
        return '대한민국 서울';
      case 'US':
        return '미국 뉴욕';
      case 'JP':
        return '일본 도쿄';
      default:
        return countryCode ?? '대한민국 서울';
    }
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _buildSectionCard(List<Widget> children) {
    final items = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      items.add(children[i]);
      if (i < children.length - 1) {
        items.add(
          const Divider(
            height: 1,
            thickness: 1,
            indent: 56,
            endIndent: 16,
            color: AppColors.cardBorder,
          ),
        );
      }
    }

    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: items,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          '설정 및 계정 관리',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
            fontSize: 17,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: AppColors.cardBorder),
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          ApiService.currentUserNotifier,
          ApiService.blockedUsersNotifier,
          ApiService.notificationsEnabledNotifier,
          ApiService.exactLocationConsentNotifier,
          ApiService.preciseLocationPermissionNotifier,
          ApiService.appLanguageNotifier,
          ApiService.defaultCaptionLangNotifier,
        ]),
        builder: (context, _) {
          final currentUser = ApiService.currentUser;
          final blockedCount = ApiService.blockedUsersNotifier.value.length;
          final notifOn = ApiService.notificationsEnabledNotifier.value;
          final exactLocationConsent = ApiService.exactLocationConsentNotifier.value;
          final preciseLocationPerm = ApiService.preciseLocationPermissionNotifier.value;
          final appLang = ApiService.appLanguageNotifier.value;
          final captionLang = ApiService.defaultCaptionLangNotifier.value;

          return SafeArea(
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
              children: [
                // Logged-in account status header banner
                if (currentUser != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                          child: const Icon(Icons.person_rounded, color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentUser['username']?.toString() ?? '',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _countryToLocationLabel(currentUser['country']?.toString()),
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '로그인됨',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // 1. Account
                _buildSectionHeader('계정 관리'),
                _buildSectionCard([
                  ListTile(
                    leading: const Icon(Icons.manage_accounts_outlined, color: AppColors.accent),
                    title: const Text(
                      '계정 전환 및 로그인',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      currentUser != null
                          ? '현재 로그인 계정: ${currentUser['username']}'
                          : '로그아웃 상태',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
                    onTap: () => _showAccountPickerDialog(context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.person_add_alt_1_outlined, color: AppColors.textPrimary),
                    title: const Text(
                      '새 프로필 생성',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
                    onTap: () => _showCreateProfileDialog(context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.slideshow_rounded, color: AppColors.accent),
                    title: const Text(
                      '서비스 소개 및 소셜 로그인 안내',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const OnboardingLoginScreen()),
                      );
                    },
                  ),
                ]),

                // 2. Earnings & Creator Support (CR-01)
                _buildSectionHeader('수익 및 크리에이터 후원'),
                _buildSectionCard([
                  ListTile(
                    leading: const Icon(Icons.account_balance_wallet_outlined, color: AppColors.success),
                    title: const Text(
                      '광고 수익 정산 관리',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text(
                      '크리에이터 풀 광고 수익 자동 정산 내역',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const EarningsScreen(initialTabIndex: 0)),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.volunteer_activism_outlined, color: Color(0xFFFF6B8B)),
                    title: const Text(
                      '크리에이터 후원 계정 연결',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text(
                      'Ko-fi · Buy Me a Coffee · PayPal.Me 연결 및 영상별 후원 버튼 설정',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const EarningsScreen(initialTabIndex: 1)),
                      );
                    },
                  ),
                ]),

                // 3. Privacy, Blocked Users, Notifications, Language, Captions, Location
                _buildSectionHeader('알림 · 위치 · 표시 설정'),
                _buildSectionCard([
                  ListTile(
                    leading: const Icon(Icons.block_flipped, color: AppColors.warning),
                    title: const Text(
                      '차단한 사용자 관리',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
                    ),
                    subtitle: const Text(
                      '차단한 사용자의 영상/댓글 노출 제한 및 차단 해제',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (blockedCount > 0)
                          Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$blockedCount',
                              style: const TextStyle(
                                color: AppColors.warning,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        const Icon(Icons.chevron_right, color: AppColors.textMuted),
                      ],
                    ),
                    onTap: () => _showBlockedUsersDialog(context),
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_active_outlined, color: AppColors.textPrimary),
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.accent,
                    title: const Text(
                      '푸시 알림 설정',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
                    ),
                    subtitle: const Text(
                      '소셜, 운영·검토, 크리에이터 후원 연결, 월별 광고 정산 알림 수신',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                    value: notifOn,
                    onChanged: (val) {
                      ApiService.notificationsEnabledNotifier.value = val;
                    },
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.gps_fixed_rounded, color: AppColors.accent),
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.accent,
                    title: const Text(
                      '정확한 위치 공개 사전 동의',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
                    ),
                    subtitle: const Text(
                      '영상 업로드 시 정확한 위치 기본 선택을 위한 명시적 사전 동의',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                    value: exactLocationConsent,
                    onChanged: (val) async {
                      await ApiService.recordExactLocationConsent(val);
                    },
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.location_searching_rounded, color: AppColors.textPrimary),
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.accent,
                    title: const Text(
                      'OS 정밀 위치 권한 상태',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
                    ),
                    subtitle: const Text(
                      '비활성화 시 정확한 위치 선택이 제한되며 대략적 위치로 대체됩니다',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                    value: preciseLocationPerm,
                    onChanged: (val) {
                      ApiService.preciseLocationPermissionNotifier.value = val;
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.language_rounded, color: AppColors.textPrimary),
                    title: const Text(
                      '앱 표시 언어',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
                    ),
                    trailing: Text(
                      appLang,
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () {
                      final next = appLang == '한국어' ? '영어' : '한국어';
                      ApiService.appLanguageNotifier.value = next;
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.closed_caption_outlined, color: AppColors.textPrimary),
                    title: const Text(
                      '기본 자막 및 번역 언어 설정',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
                    ),
                    trailing: Text(
                      captionLang == 'Original' ? '원문' : captionLang,
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onTap: () {
                      const langs = ['원문', '한국어', '영어', '일본어'];
                      final currentIdx = langs.indexOf(captionLang == 'Original' ? '원문' : captionLang);
                      final nextIdx = (currentIdx + 1) % langs.length;
                      ApiService.defaultCaptionLangNotifier.value = langs[nextIdx];
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.radar_rounded, color: AppColors.textPrimary),
                    title: const Text(
                      '다른 시선 반경 설정',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
                    ),
                    subtitle: const Text(
                      '영상 주변의 "다른 시선" 검색 반경',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
                    onTap: () => _showAnglesRadiusDialog(context),
                  ),
                ]),

                // 4. Policy & Info
                _buildSectionHeader('정책 및 안내'),
                _buildSectionCard([
                  const ListTile(
                    leading: Icon(Icons.my_location_rounded, color: AppColors.textPrimary),
                    title: Text(
                      '위치 공개 정밀도 및 지도 핀 정책',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
                    ),
                    subtitle: Text(
                      '영상별 정확한 위치 / 대략적 위치 / 위치 미표시 선택 가능 · 내 주변 지도 핀은 게시 후 60분간만 노출',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.policy_outlined, color: AppColors.textPrimary),
                    title: const Text(
                      '콘텐츠 운영 정책 · 이용약관 · 개인정보 처리방침 · 고객센터',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
                    ),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
                    onTap: () => _showPolicyInfoDialog(context),
                  ),
                ]),

                // 5. Developer: API Server URL
                _buildSectionHeader('개발자 설정'),
                _buildSectionCard([
                  ListTile(
                    leading: const Icon(Icons.dns_outlined, color: AppColors.textMuted),
                    title: const Text(
                      'API 서버 주소',
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
                    ),
                    subtitle: Text(
                      ApiService.baseUrl,
                      style: const TextStyle(color: AppColors.accent, fontSize: 11.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.edit_outlined, color: AppColors.textMuted, size: 20),
                    onTap: () => _showApiUrlDialog(context),
                  ),
                ]),

                // 6. Logout & Delete Account
                if (currentUser != null) ...[
                  _buildSectionHeader('계정'),
                  _buildSectionCard([
                    ListTile(
                      leading: const Icon(Icons.logout_rounded, color: Colors.orange),
                      title: const Text(
                        '로그아웃',
                        style: TextStyle(
                          color: Colors.orange,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () {
                        ApiService.logout();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('로그아웃되었습니다.'),
                            backgroundColor: AppColors.textPrimary,
                          ),
                        );
                        Navigator.of(context).pop();
                      },
                    ),
                    // Spec #1 & #50: Delete Account
                    ListTile(
                      leading: const Icon(Icons.delete_forever_rounded, color: AppColors.danger),
                      title: const Text(
                        '계정 영구 삭제',
                        style: TextStyle(
                          color: AppColors.danger,
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                        '계정 및 프로필 데이터를 영구 삭제합니다.',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                      ),
                      onTap: () => _showDeleteAccountConfirmDialog(context),
                    ),
                  ]),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  void _showApiUrlDialog(BuildContext parentContext) {
    final controller = TextEditingController(text: ApiService.baseUrl);
    final presets = [
      'http://127.0.0.1:8000',
      'http://10.0.2.2:8000',
      'https://nothing-cash-spoke-burns.trycloudflare.com',
    ];

    showDialog(
      context: parentContext,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text(
            'API 서버 주소 변경',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'https://example.com',
                  hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear, color: AppColors.textMuted, size: 18),
                    onPressed: () => controller.clear(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '프리셋',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              ...presets.map(
                (url) => InkWell(
                  onTap: () => controller.text = url,
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    child: Row(
                      children: [
                        Icon(
                          url == ApiService.baseUrl ? Icons.radio_button_checked : Icons.radio_button_off,
                          color: url == ApiService.baseUrl ? AppColors.accent : AppColors.textMuted,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            url,
                            style: TextStyle(
                              color: url == ApiService.baseUrl ? AppColors.accent : AppColors.textPrimary,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('취소', style: TextStyle(color: AppColors.textMuted)),
            ),
            TextButton(
              onPressed: () {
                final newUrl = controller.text.trim();
                if (newUrl.isNotEmpty) {
                  ApiService.setBaseUrl(newUrl);
                  Navigator.pop(ctx);
                  setState(() {});
                  _refreshUsers();
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    SnackBar(
                      content: Text('API 서버 주소가 저장되어 변경되었습니다:\n${ApiService.baseUrl}'),
                      backgroundColor: AppColors.textPrimary,
                    ),
                  );
                }
              },
              child: const Text('적용', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showAnglesRadiusDialog(BuildContext parentContext) {
    final controller = TextEditingController();
    bool loading = true;
    bool requested = false;

    showDialog(
      context: parentContext,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            if (!requested) {
              requested = true;
              ApiService.getAdminSettings().then((settings) {
                if (!ctx.mounted) return;
                final current = settings['angles_radius_km'] ?? 1.0;
                controller.text = current.toString();
                setDialogState(() => loading = false);
              });
            }
            return AlertDialog(
              backgroundColor: AppColors.card,
              title: const Text('다른 시선 반경 설정', style: TextStyle(color: AppColors.textPrimary, fontSize: 16)),
              content: loading
                  ? const SizedBox(
                      height: 48,
                      child: Center(child: CircularProgressIndicator(color: AppColors.accent)),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          '영상 위치 기준으로 주변 영상을 검색할 반경을 설정합니다.',
                          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: controller,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: '반경 (km)',
                            labelStyle: const TextStyle(color: AppColors.textMuted),
                            suffixText: 'km',
                            suffixStyle: const TextStyle(color: AppColors.accent),
                            enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: AppColors.cardBorder),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: AppColors.accent),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('취소', style: TextStyle(color: AppColors.textMuted)),
                ),
                TextButton(
                  onPressed: () async {
                    final val = double.tryParse(controller.text);
                    if (val != null && val > 0) {
                      await ApiService.updateAdminSettings({'angles_radius_km': val});
                      if (ctx.mounted) Navigator.pop(ctx);
                    }
                  },
                  child: const Text('저장', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showBlockedUsersDialog(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final blocked = ApiService.blockedUsersNotifier.value.toList();
            return AlertDialog(
              backgroundColor: AppColors.card,
              title: const Text(
                '차단한 사용자 관리',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: blocked.isEmpty
                    ? const Text(
                        '현재 차단된 사용자가 없습니다.\n영상 더보기(⋯) 메뉴에서 사용자를 차단하면 피드 및 검색 노출이 제한됩니다.',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.45),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: blocked.map((uname) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.person_off_outlined, color: AppColors.warning),
                            title: Text(uname, style: const TextStyle(color: AppColors.textPrimary)),
                            trailing: TextButton(
                              onPressed: () {
                                ApiService.unblockUser(uname);
                                setDialogState(() {});
                              },
                              child: const Text('차단 해제', style: TextStyle(color: AppColors.accent)),
                            ),
                          );
                        }).toList(),
                      ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('닫기', style: TextStyle(color: AppColors.textMuted)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showPolicyInfoDialog(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text(
          '서비스 운영 정책 및 약관',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: const SingleChildScrollView(
          child: Text(
            '• 원테이크·최대 60초: NOWFIELD 카메라로 직접 촬영한 최대 60초 현장 영상만 게시합니다.\n'
            '• 크리에이터 후원: 영상 라이선스 마켓은 운영하지 않으며, Ko-fi·Buy Me a Coffee·PayPal.Me 등 외부 후원 링크를 통해 플랫폼 수수료 0%로 크리에이터에게 직접 후원할 수 있습니다.\n'
            '• 위치 공개 정밀도 선택: 영상별로 정확한 위치, 약 100~200m 범위, 위치 미표시 중 선택할 수 있으며 원본 촬영 좌표는 외부 API에 노출되지 않습니다.\n'
            '• 업로드 일시 표기: 상대 시간 대신 실제 서버 게시 시각 기준 절대 날짜·시간을 표시합니다.\n'
            '• 내 주변 지도 핀 60분 자동 만료: 반경 1km 이내, 게시 후 60분 이내의 공개 영상만 내 주변 지도에 핀으로 표시되며 60분 경과 시 지도 핀에서만 자동 제외됩니다.\n'
            '• 광고 수익 배분: 광고 순수익의 크리에이터 풀은 월별 자동 정산되며 외부 후원금과 별도로 집계됩니다.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.55),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('확인', style: TextStyle(color: AppColors.accent)),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountConfirmDialog(BuildContext parentContext) {
    final uname = ApiService.currentUsername;
    showDialog(
      context: parentContext,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text(
          '계정 삭제 확인',
          style: TextStyle(color: AppColors.danger, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Text(
          '현재 로그인된 $uname 계정을 삭제하시겠습니까?\n삭제 후에는 로그아웃 상태로 전환되며, 설정에서 언제든 다른 계정으로 전환하거나 새 프로필을 만들 수 있습니다.',
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(ctx);
              await ApiService.deleteCurrentAccount();
              if (parentContext.mounted) {
                ScaffoldMessenger.of(parentContext).showSnackBar(
                  SnackBar(
                    content: Text('$uname 계정이 삭제되고 로그아웃되었습니다.'),
                    backgroundColor: AppColors.danger,
                  ),
                );
                Navigator.of(parentContext).pop();
              }
            },
            child: const Text('계정 영구 삭제'),
          ),
        ],
      ),
    );
  }

  void _showAccountPickerDialog(BuildContext parentContext, {String provider = 'NOWFIELD'}) {
    final users = _allUsers.isNotEmpty
        ? _allUsers
        : <Map<String, dynamic>>[
            {'id': 'u_seoul_walker', 'username': '@seoul_walker', 'country': 'KR'},
            {'id': 'u_apgu_now', 'username': '@apgu_now', 'country': 'KR'},
            {'id': 'u_commuter', 'username': '@commuter', 'country': 'KR'},
            {'id': 'u_han_biker', 'username': '@han_biker', 'country': 'KR'},
          ];

    showDialog(
      context: parentContext,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            '$provider 계정 선택',
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 17, fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...users.map((u) {
                    final isCurrent = ApiService.currentUser?['id'] == u['id'];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.background,
                        child: Icon(
                          Icons.person,
                          color: isCurrent ? AppColors.accent : AppColors.textMuted,
                        ),
                      ),
                      title: Text(
                        u['username']?.toString() ?? '',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(
                        _countryToLocationLabel(u['country']?.toString()),
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                      trailing: isCurrent
                          ? const Icon(Icons.check_circle, color: AppColors.accent, size: 20)
                          : null,
                      onTap: () {
                        Navigator.pop(ctx);
                        ApiService.loginAs(u);
                        ScaffoldMessenger.of(parentContext).showSnackBar(
                          SnackBar(
                            content: Text('${u['username']} 계정으로 로그인되었습니다.'),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _showCreateProfileDialog(parentContext);
              },
              child: const Text('새 프로필 추가', style: TextStyle(color: AppColors.accent)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('닫기', style: TextStyle(color: AppColors.textMuted)),
            ),
          ],
        );
      },
    );
  }

  /// Spec #25: Create your profile (@Username, Country)
  void _showCreateProfileDialog(BuildContext parentContext) {
    final usernameController = TextEditingController();
    String selectedCountry = 'KR';

    showDialog(
      context: parentContext,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.card,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text(
                '새 프로필 만들기',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '사용자 아이디 (@포함)',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: usernameController,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: '@my_field_id',
                      hintStyle: const TextStyle(color: AppColors.textMuted),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppColors.cardBorder.withValues(alpha: 0.5)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '국가 / 지역',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCountry,
                    dropdownColor: AppColors.background,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'KR', child: Text('대한민국')),
                      DropdownMenuItem(value: 'US', child: Text('미국')),
                      DropdownMenuItem(value: 'JP', child: Text('일본')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => selectedCountry = val);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('취소', style: TextStyle(color: AppColors.textMuted)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    final raw = usernameController.text.trim();
                    if (raw.isEmpty) return;
                    Navigator.pop(ctx);
                    final user = await ApiService.createOrLoginUser(raw, country: selectedCountry);
                    await _refreshUsers();
                    if (user.isNotEmpty && parentContext.mounted) {
                      ScaffoldMessenger.of(parentContext).showSnackBar(
                        SnackBar(
                          content: Text('${user['username']} 프로필로 로그인되었습니다.'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    }
                  },
                  child: const Text('생성 완료'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
