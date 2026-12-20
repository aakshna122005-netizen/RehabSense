import 'package:flutter/material.dart';

import '../theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _textSizeIndex = 1; // 0=Normal, 1=Large, 2=Extra Large
  bool _voiceCoaching = true;
  String _language = 'English';

  static const List<String> _textSizeLabels = [
    'Normal',
    'Large',
    'Extra Large',
  ];
  static const List<String> _languages = ['English', 'Malayalam'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Profile & Settings',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 1,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.pista,
        onDestinationSelected: (i) {
          if (i == 0) Navigator.pushReplacementNamed(context, '/home');
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            // ── Demo patient card ──────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF426D3B), Color(0xFF689653)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 46,
                    ),
                  ),
                  const SizedBox(width: 18),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Alex Mathew',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'RS-1001 · Age 68',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Knee & Shoulder Rehabilitation',
                          style: TextStyle(color: Colors.white60, fontSize: 13),
                        ),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Colors.white54,
                              size: 12,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'DEMO PATIENT DATA',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ── Display settings ───────────────────────────────────
            _sectionLabel('Display'),
            _card(
              children: [
                const Text(
                  'Text size',
                  style: TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Frontend UI only — resets when app restarts',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 14),
                Row(
                  children: List.generate(_textSizeLabels.length, (i) {
                    final selected = _textSizeIndex == i;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: i < 2 ? 8 : 0),
                        child: GestureDetector(
                          onTap: () => setState(() => _textSizeIndex = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              color: selected ? AppColors.pista : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? AppColors.teal
                                    : AppColors.border,
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              _textSizeLabels[i],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: selected
                                    ? AppColors.teal
                                    : AppColors.muted,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ── Accessibility settings ─────────────────────────────
            _sectionLabel('Accessibility'),
            _card(
              children: [
                Row(
                  children: [
                    _iconBadge(Icons.record_voice_over_rounded),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Voice coaching',
                            style: TextStyle(
                              color: AppColors.text,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'UI only — audio not connected',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _voiceCoaching,
                      onChanged: (v) => setState(() => _voiceCoaching = v),
                      activeThumbColor: AppColors.teal,
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ── Language settings ──────────────────────────────────
            _sectionLabel('Language'),
            _card(
              children: [
                Row(
                  children: [
                    _iconBadge(Icons.language_rounded),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'App language',
                            style: TextStyle(
                              color: AppColors.text,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'UI only — translation not active',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _language,
                        borderRadius: BorderRadius.circular(14),
                        items: _languages
                            .map(
                              (l) => DropdownMenuItem(
                                value: l,
                                child: Text(
                                  l,
                                  style: const TextStyle(
                                    color: AppColors.text,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _language = v);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ── App info ───────────────────────────────────────────
            _sectionLabel('App Info'),
            _card(
              children: [
                _infoRow(Icons.info_outline_rounded, 'Version', '1.0.0 (Demo)'),
                const Divider(color: AppColors.border, height: 24),
                _infoRow(
                  Icons.local_hospital_outlined,
                  'Doctor portal',
                  'Streamlit (separate)',
                ),
                const Divider(color: AppColors.border, height: 24),
                _infoRow(
                  Icons.shield_outlined,
                  'Data storage',
                  'In-memory only',
                ),
                const Divider(color: AppColors.border, height: 24),
                _infoRow(
                  Icons.videocam_off_outlined,
                  'AI pose detection',
                  'Not connected',
                ),
              ],
            ),

            const SizedBox(height: 28),

            // ── Log out ────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (r) => false,
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text(
                  'Log out',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade600,
                  side: BorderSide(color: Colors.red.shade200),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────

  Widget _sectionLabel(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: AppColors.muted,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
      ),
    ),
  );

  Widget _card({required List<Widget> children}) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );

  Widget _iconBadge(IconData icon) => Container(
    width: 46,
    height: 46,
    decoration: BoxDecoration(
      color: AppColors.pista,
      borderRadius: BorderRadius.circular(13),
    ),
    child: Icon(icon, color: AppColors.teal, size: 22),
  );

  Widget _infoRow(IconData icon, String label, String value) => Row(
    children: [
      Icon(icon, color: AppColors.teal, size: 22),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          label,
          style: const TextStyle(color: AppColors.muted, fontSize: 14),
        ),
      ),
      Text(
        value,
        style: const TextStyle(
          color: AppColors.text,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    ],
  );
}
