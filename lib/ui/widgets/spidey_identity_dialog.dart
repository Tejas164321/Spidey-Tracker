import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../data/services/spidey_profile_service.dart';

/// Modal dialog prompting the operative for their Spider-Man Multiverse alias.
/// Crafted in an authentic 2D Spider-Man comic book panel aesthetic with
/// classic Spider-Red color theme, comic narration box, and multiverse presets.
class SpideyIdentityDialog extends StatefulWidget {
  const SpideyIdentityDialog({
    super.key,
    this.initialName,
    required this.onSaved,
    this.isMandatory = true,
  });

  final String? initialName;
  final ValueChanged<String> onSaved;
  final bool isMandatory;

  static Future<String?> show(
    BuildContext context, {
    String? currentName,
    bool isMandatory = true,
  }) {
    return showDialog<String>(
      context: context,
      barrierDismissible: !isMandatory,
      builder: (ctx) => SpideyIdentityDialog(
        initialName: currentName,
        isMandatory: isMandatory,
        onSaved: (name) => Navigator.of(ctx).pop(name),
      ),
    );
  }

  @override
  State<SpideyIdentityDialog> createState() => _SpideyIdentityDialogState();
}

class _SpideyIdentityDialogState extends State<SpideyIdentityDialog> {
  late final TextEditingController _controller;
  final _profileService = SpideyProfileService();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;

    HapticFeedback.mediumImpact();
    await _profileService.saveSpideyName(name);
    widget.onSaved(name);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.isMandatory,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF090D1A), // Dark Comic Navy
            borderRadius: BorderRadius.circular(6),
            // Thick 2D Comic Spider-Man Red Frame
            border: Border.all(color: AppColors.spiderRed, width: 3),
            boxShadow: const [
              // Solid 2D Comic Black Drop Shadow (No Blur)
              BoxShadow(
                color: Colors.black,
                offset: Offset(5, 7),
                blurRadius: 0,
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── 1. Top Comic Header Issue Banner ─────────────────
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.spiderRed,
                    border: Border.all(color: Colors.black, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      const Text('🕷️', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'TRANS-DIMENSIONAL SPIDER-CORPS',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 6.5,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      if (!widget.isMandatory)
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: const Icon(Icons.close, color: Colors.white, size: 18),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // ── 2. Headline Title ─────────────────────────────────
                Text(
                  'MULTIVERSE HERO REGISTRATION',
                  style: GoogleFonts.pressStart2p(
                    fontSize: 8.5,
                    color: Colors.white,
                    letterSpacing: 0.8,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 10),

                // ── 3. Comic Narration Box (Stan Lee Comic Caption Style) ─
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF11172A),
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: Colors.black, width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black,
                        offset: Offset(2, 2),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 3,
                        height: 38,
                        color: AppColors.spiderRed,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'IDENTIFY YOUR SPIDER VARIANT!\nOther friendly neighborhood heroes across the multiverse will track this alias on the live sector grid.',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 5.5,
                            color: const Color(0xFFCFD8DC),
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // ── 4. Input Label ────────────────────────────────────
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      color: AppColors.spiderRed,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'YOUR SPIDER-MAN ALIAS:',
                      style: GoogleFonts.pressStart2p(
                        fontSize: 7,
                        color: AppColors.spiderRed,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                // ── 5. Comic Style Input Field ─────────────────────────
                TextField(
                  controller: _controller,
                  maxLength: 28,
                  autofocus: true,
                  style: GoogleFonts.pressStart2p(
                    fontSize: 9,
                    color: Colors.white,
                    letterSpacing: 0.8,
                  ),
                  decoration: InputDecoration(
                    counterStyle: GoogleFonts.pressStart2p(
                      fontSize: 6,
                      color: Colors.white38,
                    ),
                    filled: true,
                    fillColor: const Color(0xFF0F1528),
                    hintText: 'e.g. Peter Parker (Earth-616)',
                    hintStyle: GoogleFonts.pressStart2p(
                      fontSize: 7.5,
                      color: Colors.white24,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: const BorderSide(
                        color: AppColors.spiderRed,
                        width: 1.8,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: const BorderSide(
                        color: Colors.white,
                        width: 2.2,
                      ),
                    ),
                  ),
                  onSubmitted: (_) => _submit(),
                ),

                const SizedBox(height: 8),

                // ── 6. Multiverse Preset Variants ─────────────────────
                Row(
                  children: [
                    const Text('⚡', style: TextStyle(fontSize: 10)),
                    const SizedBox(width: 4),
                    Text(
                      'MULTIVERSE PRESETS:',
                      style: GoogleFonts.pressStart2p(
                        fontSize: 6,
                        color: Colors.white70,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: SpideyProfileService.popularVariants.map((variant) {
                    final isSelected = _controller.text == variant;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _controller.text = variant);
                        HapticFeedback.selectionClick();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.spiderRed : const Color(0xFF131A2F),
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(
                            color: isSelected ? Colors.white : Colors.black,
                            width: 1.5,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black,
                              offset: Offset(1, 2),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Text(
                          variant,
                          style: GoogleFonts.pressStart2p(
                            fontSize: 6,
                            color: Colors.white,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 18),

                // ── 7. 2D Comic Spider-Man Red Action Button ──────────
                GestureDetector(
                  onTap: _submit,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: BoxDecoration(
                      color: AppColors.spiderRed,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.black, width: 2.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFF7A0000),
                          offset: Offset(0, 4),
                          blurRadius: 0,
                        ),
                        BoxShadow(
                          color: Colors.black,
                          offset: Offset(0, 5),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🕸️', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Text(
                          'JOIN MULTIVERSE GRID',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 8.5,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
