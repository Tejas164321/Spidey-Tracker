import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

/// Animated cartoonish mini Spider-Man hanging upside down on a realistic braided web string.
/// Features:
/// - Spider-Man and rope drop down TOGETHER at the same time with realistic gravity and elastic spring jiggle.
/// - When toggled off, smoothly ascends into the top box while waving his hand ("saying hi / bye!").
/// - Braided multi-strand web texture with viscous silk droplets and pearlescent sheen.
/// - Adorable chibi Spidey: cute glossy reflective comic eyes with blinking, fine web lattice suit, and chest spider emblem.
/// - Suspended proximity radar HUD meter.
class HangingMiniSpidey extends StatefulWidget {
  const HangingMiniSpidey({
    super.key,
    required this.isHanging,
    required this.onToggle,
    this.anchorX = 29.0,
    this.anchorY = 48.0,
  });

  final bool isHanging;
  final VoidCallback onToggle;
  final double anchorX;
  final double anchorY;

  @override
  State<HangingMiniSpidey> createState() => _HangingMiniSpideyState();
}

class _HangingMiniSpideyState extends State<HangingMiniSpidey>
    with TickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final AnimationController _swayCtrl;
  late final AnimationController _blinkCtrl;

  static const double _totalWebLength = 112.0;

  int _quoteIndex = 0;
  static const List<String> _spideyQuotes = [
    'HI FRIENDLY',
    'THWIP THWIP! 🤟',
    'RADAR: 0.2 KM 📍',
    'I GOT YOUR BACK! 🕸️',
    'SPIDEY SENSE: 100% ⚡',
  ];

  @override
  void initState() {
    super.initState();
    // 900ms forward for realistic gravity spring drop, 800ms reverse for smooth slow ascent with waving hand
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      reverseDuration: const Duration(milliseconds: 800),
    );

    // Continuous smooth pendulum swaying
    _swayCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();

    // Occasional cute Spidey eye blink
    _blinkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _startBlinkTimer();

    if (widget.isHanging) {
      _animCtrl.value = 1.0;
    }
  }

  void _startBlinkTimer() {
    Future.delayed(Duration(milliseconds: 2200 + Random().nextInt(3000)), () {
      if (!mounted) return;
      _blinkCtrl.forward().then((_) {
        if (!mounted) return;
        _blinkCtrl.reverse().then((_) {
          _startBlinkTimer();
        });
      });
    });
  }

  @override
  void didUpdateWidget(covariant HangingMiniSpidey oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isHanging != oldWidget.isHanging) {
      if (widget.isHanging) {
        HapticFeedback.mediumImpact();
        _animCtrl.forward(from: 0.0);
      } else {
        HapticFeedback.lightImpact();
        _animCtrl.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _swayCtrl.dispose();
    _blinkCtrl.dispose();
    super.dispose();
  }

  void _onSpideyTapped() {
    HapticFeedback.heavyImpact();
    setState(() {
      _quoteIndex = (_quoteIndex + 1) % _spideyQuotes.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_animCtrl, _swayCtrl, _blinkCtrl]),
      builder: (context, _) {
        final t = _animCtrl.value;
        if (t <= 0.001) {
          return const SizedBox.shrink();
        }

        final isReversing = _animCtrl.status == AnimationStatus.reverse;

        double currentWebHeight;
        double webJiggle = 0.0;
        double hudScale = 0.0;
        double handWave = 0.0;

        if (isReversing) {
          // ── REVERSE: Smooth ascent into top box + friendly waving hand ─
          final progress = Curves.easeInOutCubic.transform(t);
          currentWebHeight = _totalWebLength * progress;

          // Animated hand wave waving goodbye / hi as Spidey glides up
          handWave = sin((1.0 - t) * 6.5 * pi) * 0.42;

          // HUD tucks away cleanly during first 20% of reverse
          hudScale = ((t - 0.78) / 0.22).clamp(0.0, 1.0);
        } else {
          // ── FORWARD: Rope & Spidey drop TOGETHER with gravity jiggle ────
          double dropFactor;
          if (t < 0.55) {
            // Gravity acceleration down
            final p = t / 0.55;
            dropFactor = Curves.easeInQuad.transform(p);
          } else {
            // Elastic spring bounce / gravity jiggle (stretches past, bounces, settles)
            final bounceT = (t - 0.55) / 0.45;
            final decay = exp(-bounceT * 3.6);
            final oscillation = sin(bounceT * 3.5 * pi);
            dropFactor = 1.0 + (decay * oscillation * 0.15);
          }

          currentWebHeight = _totalWebLength * dropFactor;

          // Lateral silk thread wave jiggle during bounce
          if (t >= 0.52 && t <= 0.94) {
            final phase = (t - 0.52) / 0.42;
            webJiggle = sin(phase * 4 * pi) * (1.0 - phase) * 5.5;
          }

          // HUD pops open as Spidey finishes settling
          if (t > 0.75) {
            final rawHud = ((t - 0.75) / 0.25).clamp(0.0, 1.0);
            hudScale = Curves.easeOutBack.transform(rawHud);
          }
        }

        // Idle pendulum sway (straightens out as it retracts into box)
        final idleSway = sin(_swayCtrl.value * 2 * pi) * 0.055;
        final activeSway = isReversing
            ? idleSway * (t > 0.3 ? (t - 0.3) / 0.7 : 0.0)
            : idleSway * (t > 0.7 ? 1.0 : t / 0.7);

        final spideyY = currentWebHeight;

        return Positioned(
          left: 0,
          top: widget.anchorY,
          child: Transform(
            alignment: Alignment((2 * widget.anchorX / 120.0) - 1.0, -1.0),
            transform: Matrix4.rotationZ(activeSway),
            child: SizedBox(
              width: 120,
              height: max(currentWebHeight + 95, 1.0),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // ── 1. Braided Web Silk with Droplets & Elastic Wave ──────
                  if (currentWebHeight > 1)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: CustomPaint(
                        size: Size(120, currentWebHeight),
                        painter: _DetailedWebStringPainter(
                          height: currentWebHeight,
                          jiggle: webJiggle,
                          anchorX: widget.anchorX,
                        ),
                      ),
                    ),

                  // ── 2. Superhero Mini Spider-Man (Drops with rope & waves on exit) ──
                  Positioned(
                    top: spideyY - 14, // Boots clasp top of silk thread
                    left: widget.anchorX - 29, // Centered directly at anchorX
                    child: GestureDetector(
                      onTap: _onSpideyTapped,
                      child: SizedBox(
                        width: 58,
                        height: 66,
                        child: CustomPaint(
                          painter: _DetailedUpsideDownSpideyPainter(
                            blink: _blinkCtrl.value,
                            handWave: handWave,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ── 3. Proximity Radar Telemetry Meter / Speech Box ───
                  if (hudScale > 0.01)
                    Positioned(
                      top: spideyY + 54,
                      left: widget.anchorX - 44, // Perfectly centered with Spider-Man's head
                      child: Transform.scale(
                        scale: hudScale,
                        child: GestureDetector(
                          onTap: _onSpideyTapped,
                          child: Container(
                            width: 88,
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0C101F),
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(
                                color: AppColors.spiderRed,
                                width: 1.8,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black,
                                  offset: Offset(0, 3),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                const Positioned.fill(
                                  child: CustomPaint(
                                    painter: _kMiniWebMesh,
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 4.0,
                                          height: 4.0,
                                          decoration: const BoxDecoration(
                                            color: AppColors.spiderRed,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            _spideyQuotes[_quoteIndex],
                                            style: GoogleFonts.pressStart2p(
                                              fontSize: 4.8,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.4,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2.5),
                                    Text(
                                      'NEIGHBORHOOD',
                                      style: GoogleFonts.pressStart2p(
                                        fontSize: 3.8,
                                        color: AppColors.neonBlue,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Custom painter for realistic braided spider-web silk with micro-fibers,
/// viscous droplets, and gravity jiggle ripples.
class _DetailedWebStringPainter extends CustomPainter {
  const _DetailedWebStringPainter({
    required this.height,
    required this.jiggle,
    this.anchorX = 29.0,
  });

  final double height;
  final double jiggle;
  final double anchorX;

  @override
  void paint(Canvas canvas, Size size) {
    if (height <= 1) return;

    final cx = anchorX;

    // Paints
    final glowPaint = Paint()
      ..color = AppColors.neonBlue.withValues(alpha: 0.35)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke;

    final coreWhiteSilk = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final braidedStrandA = Paint()
      ..color = const Color(0xE0E2F1FF)
      ..strokeWidth = 0.9
      ..style = PaintingStyle.stroke;

    final braidedStrandB = Paint()
      ..color = const Color(0xB380D8FF)
      ..strokeWidth = 0.9
      ..style = PaintingStyle.stroke;

    final dropletPaint = Paint()
      ..color = const Color(0xF0FFFFFF)
      ..style = PaintingStyle.fill;

    final dropletSpecular = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Calculate elastic jiggle wave along silk thread
    double waveOffset(double y) {
      if (jiggle.abs() < 0.05) return 0.0;
      final ratio = (y / height).clamp(0.0, 1.0);
      return sin(ratio * pi) * jiggle;
    }

    // Build center core path
    final corePath = Path()..moveTo(cx + waveOffset(0), 0);
    const step = 4.0;
    for (double y = step; y <= height; y += step) {
      corePath.lineTo(cx + waveOffset(y), y);
    }

    // 1. Outer ethereal web glow
    canvas.drawPath(corePath, glowPaint);

    // 2. Intertwined braided micro-strands (helix weave)
    final strandPathA = Path();
    final strandPathB = Path();
    strandPathA.moveTo(cx + waveOffset(0), 0);
    strandPathB.moveTo(cx + waveOffset(0), 0);

    for (double y = 2.0; y <= height; y += 3.0) {
      final weaveOffset = sin(y * 0.35) * 1.6;
      final base = cx + waveOffset(y);
      strandPathA.lineTo(base + weaveOffset, y);
      strandPathB.lineTo(base - weaveOffset, y);
    }
    canvas.drawPath(strandPathA, braidedStrandA);
    canvas.drawPath(strandPathB, braidedStrandB);

    // 3. Central bright white tensile silk
    canvas.drawPath(corePath, coreWhiteSilk);

    // 4. Viscous silk beads / droplets with pearlescent reflection
    for (double y = 14.0; y < height - 6; y += 18.0) {
      final dropX = cx + waveOffset(y);
      // Oval droplet
      canvas.drawOval(
        Rect.fromCenter(center: Offset(dropX, y), width: 3.2, height: 4.2),
        dropletPaint,
      );
      // Bright white specular glint on droplet
      canvas.drawCircle(Offset(dropX - 0.6, y - 0.8), 0.7, dropletSpecular);
    }
  }

  @override
  bool shouldRepaint(covariant _DetailedWebStringPainter oldDelegate) =>
      oldDelegate.height != height ||
      oldDelegate.jiggle != jiggle ||
      oldDelegate.anchorX != anchorX;
}

/// Custom painter for the upside-down hanging cartoon Spider-Man:
/// - Expressive cute chibi eyes with glossy reflection highlights and blinking
/// - Gripping hand holding web thread + right arm with animated waving hand on ascent
/// - Classic suit with chest spider emblem, web grid, and belt
class _DetailedUpsideDownSpideyPainter extends CustomPainter {
  const _DetailedUpsideDownSpideyPainter({
    required this.blink,
    required this.handWave,
  });

  final double blink;
  final double handWave;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2; // 29.0

    // Paints
    final suitRed = Paint()
      ..color = AppColors.spiderRed
      ..style = PaintingStyle.fill;

    final suitRedShadow = Paint()
      ..color = const Color(0xFFB71C1C)
      ..style = PaintingStyle.fill;

    final suitBlue = Paint()
      ..color = const Color(0xFF0D47A1)
      ..style = PaintingStyle.fill;

    final suitBlueShadow = Paint()
      ..color = const Color(0xFF072A66)
      ..style = PaintingStyle.fill;

    final inkBorder = Paint()
      ..color = const Color(0xFF10131A)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fineWebLine = Paint()
      ..color = const Color(0xFF1A1C24).withValues(alpha: 0.6)
      ..strokeWidth = 0.85
      ..style = PaintingStyle.stroke;

    final spiderEmblemPaint = Paint()
      ..color = const Color(0xFF0A0D14)
      ..style = PaintingStyle.fill;

    final eyeLensWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final eyeRimBlack = Paint()
      ..color = const Color(0xFF0A0D14)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // ── 1. UPSIDE-DOWN LEGS (hooking the silk line) ─────────────────
    // Left leg
    final leftLeg = Path()
      ..moveTo(cx - 1, 0)
      ..lineTo(cx - 12, 8)
      ..lineTo(cx - 7, 14)
      ..lineTo(cx - 1, 6)
      ..close();
    canvas.drawPath(leftLeg, suitBlue);
    canvas.drawPath(leftLeg, inkBorder);

    // Right leg
    final rightLeg = Path()
      ..moveTo(cx + 1, 0)
      ..lineTo(cx + 12, 8)
      ..lineTo(cx + 7, 14)
      ..lineTo(cx + 1, 6)
      ..close();
    canvas.drawPath(rightLeg, suitBlue);
    canvas.drawPath(rightLeg, inkBorder);

    // Red boots hooking web thread with sole grips
    final bootsRect = Rect.fromCenter(center: Offset(cx, 4), width: 10, height: 7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bootsRect, const Radius.circular(2.5)),
      suitRed,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bootsRect, const Radius.circular(2.5)),
      inkBorder,
    );
    canvas.drawLine(Offset(cx - 4, 4), Offset(cx + 4, 4), fineWebLine);

    // ── 2. TORSO & CHEST (Y: 13 to 31) ────────────────────────────────
    final torsoRect = Rect.fromLTWH(cx - 11, 13, 22, 18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(torsoRect, const Radius.circular(4)),
      suitBlue,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(cx + 6, 13, 5, 18), const Radius.circular(2)),
      suitBlueShadow,
    );

    // Red center vest
    final vestPath = Path()
      ..moveTo(cx - 6, 13)
      ..lineTo(cx + 6, 13)
      ..lineTo(cx + 8, 31)
      ..lineTo(cx - 8, 31)
      ..close();
    canvas.drawPath(vestPath, suitRed);
    canvas.drawPath(vestPath, inkBorder);

    // Web lattice on chest
    canvas.drawLine(Offset(cx, 13), Offset(cx, 31), fineWebLine);
    canvas.drawLine(Offset(cx - 6, 17), Offset(cx + 6, 17), fineWebLine);
    canvas.drawLine(Offset(cx - 7, 23), Offset(cx + 7, 23), fineWebLine);
    canvas.drawLine(Offset(cx - 8, 29), Offset(cx + 8, 29), fineWebLine);

    // Iconic black spider emblem
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, 22), width: 3.5, height: 5.0),
      spiderEmblemPaint,
    );
    canvas.drawLine(Offset(cx - 1, 20), Offset(cx - 6, 17), fineWebLine);
    canvas.drawLine(Offset(cx + 1, 20), Offset(cx + 6, 17), fineWebLine);
    canvas.drawLine(Offset(cx - 1, 21), Offset(cx - 7, 20), fineWebLine);
    canvas.drawLine(Offset(cx + 1, 21), Offset(cx + 7, 20), fineWebLine);
    canvas.drawLine(Offset(cx - 1, 23), Offset(cx - 7, 25), fineWebLine);
    canvas.drawLine(Offset(cx + 1, 23), Offset(cx + 7, 25), fineWebLine);
    canvas.drawLine(Offset(cx - 1, 24), Offset(cx - 6, 27), fineWebLine);
    canvas.drawLine(Offset(cx + 1, 24), Offset(cx + 6, 27), fineWebLine);

    // Red utility belt at waist
    final beltRect = Rect.fromCenter(center: Offset(cx, 13), width: 18, height: 3.5);
    canvas.drawRect(beltRect, suitRedShadow);
    canvas.drawRect(beltRect, inkBorder);
    for (double bx = cx - 6; bx <= cx + 6; bx += 3.5) {
      canvas.drawLine(Offset(bx, 11.5), Offset(bx, 14.5), inkBorder);
    }

    // ── 3. DETAILED HANDS & ARMS ──────────────────────────────────────
    // LEFT ARM (Gripping the silk line at Y: 6 to 16)
    final leftArm = Path()
      ..moveTo(cx - 11, 16)
      ..lineTo(cx - 5, 10)
      ..lineTo(cx - 1, 7);
    canvas.drawPath(leftArm, inkBorder);

    // Gripping red glove curled tightly around the silk thread
    final gripHandRect = Rect.fromCenter(center: Offset(cx, 8), width: 7.5, height: 6.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(gripHandRect, const Radius.circular(2.5)),
      suitRed,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(gripHandRect, const Radius.circular(2.5)),
      inkBorder,
    );
    canvas.drawLine(Offset(cx - 2.5, 6), Offset(cx - 2.5, 10), inkBorder);
    canvas.drawLine(Offset(cx, 6), Offset(cx, 10), inkBorder);
    canvas.drawLine(Offset(cx + 2.5, 6), Offset(cx + 2.5, 10), inkBorder);
    canvas.drawCircle(Offset(cx - 3, 8), 1.5, suitRed);
    canvas.drawCircle(Offset(cx - 3, 8), 1.5, inkBorder);

    // RIGHT ARM & HAND (Animated waving when ascending, or hero THWIP 🤟 pose)
    canvas.save();
    canvas.translate(cx + 10, 18); // Shoulder pivot point
    canvas.rotate(handWave);
    canvas.translate(-(cx + 10), -18);

    final rightArm = Path()
      ..moveTo(cx + 10, 18)
      ..lineTo(cx + 19, 25)
      ..lineTo(cx + 18, 30);
    canvas.drawPath(rightArm, inkBorder);

    // Red gauntlet wrist cuff
    canvas.drawCircle(Offset(cx + 18, 29), 3.0, suitRed);
    canvas.drawCircle(Offset(cx + 18, 29), 3.0, inkBorder);
    canvas.drawCircle(Offset(cx + 17, 30), 1.0, Paint()..color = const Color(0xFF00E5FF));

    if (handWave.abs() > 0.04) {
      // ── WAVING HAND (Saying hi / bye! 👋 with open fingers) ─────────
      final palmRect = Rect.fromCenter(center: Offset(cx + 20, 33), width: 6.5, height: 6.5);
      canvas.drawOval(palmRect, suitRed);
      canvas.drawOval(palmRect, inkBorder);

      // 4 spread waving fingers pointing outwards
      for (int i = 0; i < 4; i++) {
        final fAngle = -0.3 + (i * 0.22);
        final fx = cx + 20 + cos(fAngle) * 5.0;
        final fy = 33 + sin(fAngle) * 5.0;
        canvas.drawLine(Offset(cx + 20, 33), Offset(fx, fy), inkBorder);
        canvas.drawCircle(Offset(fx, fy), 1.4, suitRed);
        canvas.drawCircle(Offset(fx, fy), 1.4, inkBorder);
      }
      // Thumb
      canvas.drawCircle(Offset(cx + 16, 31), 1.6, suitRed);
      canvas.drawCircle(Offset(cx + 16, 31), 1.6, inkBorder);
    } else {
      // ── HERO "THWIP" 🤟 POSE HAND ────────────────────────────────────
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + 20, 32), width: 5.5, height: 5.5),
        suitRed,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + 20, 32), width: 5.5, height: 5.5),
        inkBorder,
      );
      // Index finger extended down
      final indexFinger = Path()
        ..moveTo(cx + 18, 34)
        ..lineTo(cx + 17, 39)
        ..lineTo(cx + 19, 39)
        ..lineTo(cx + 19.5, 34);
      canvas.drawPath(indexFinger, suitRed);
      canvas.drawPath(indexFinger, inkBorder);
      // Pinky finger extended down
      final pinkyFinger = Path()
        ..moveTo(cx + 22, 33)
        ..lineTo(cx + 23.5, 38)
        ..lineTo(cx + 24.5, 37.5)
        ..lineTo(cx + 23, 32.5);
      canvas.drawPath(pinkyFinger, suitRed);
      canvas.drawPath(pinkyFinger, inkBorder);
      // Middle & Ring fingers folded against palm
      canvas.drawCircle(Offset(cx + 20.5, 34), 1.6, suitRedShadow);
      canvas.drawCircle(Offset(cx + 20.5, 34), 1.6, inkBorder);
      // Thumb
      final thumb = Path()
        ..moveTo(cx + 17.5, 30.5)
        ..lineTo(cx + 14.5, 31.5)
        ..lineTo(cx + 15.5, 33)
        ..lineTo(cx + 18.5, 32);
      canvas.drawPath(thumb, suitRed);
      canvas.drawPath(thumb, inkBorder);
    }
    canvas.restore(); // Restore shoulder rotation

    // ── 4. CHIBI HEAD / MASK (Y: 28 to 54) ───────────────────────────
    final headCenter = Offset(cx, 41);
    final headRect = Rect.fromCenter(center: headCenter, width: 28, height: 26);

    canvas.save();
    canvas.translate(headCenter.dx, headCenter.dy);
    canvas.rotate(0.04);
    canvas.translate(-headCenter.dx, -headCenter.dy);

    canvas.drawOval(headRect, suitRed);
    canvas.drawOval(headRect, inkBorder);

    // Head spiderweb lattice
    canvas.drawLine(Offset(cx - 14, headCenter.dy), Offset(cx + 14, headCenter.dy), fineWebLine);
    canvas.drawLine(Offset(cx, headCenter.dy - 13), Offset(cx, headCenter.dy + 13), fineWebLine);
    canvas.drawLine(Offset(cx - 10, headCenter.dy - 9), Offset(cx + 10, headCenter.dy + 9), fineWebLine);
    canvas.drawLine(Offset(cx + 10, headCenter.dy - 9), Offset(cx - 10, headCenter.dy + 9), fineWebLine);
    canvas.drawOval(
      Rect.fromCenter(center: headCenter, width: 17, height: 16),
      fineWebLine,
    );

    // ── 5. CUTE EXPRESSIVE COMIC EYES (Upside-Down) ───────────────────
    final eyeScaleY = (1.0 - blink * 0.90).clamp(0.12, 1.0);

    // LEFT EYE
    canvas.save();
    canvas.translate(cx - 5.8, headCenter.dy + 0.5);
    canvas.scale(1.0, eyeScaleY);

    if (blink > 0.8) {
      final blinkSquint = Path()
        ..moveTo(-5, 0)
        ..quadraticBezierTo(0, 4, 5, 0);
      canvas.drawPath(blinkSquint, eyeRimBlack);
    } else {
      final leftEyePath = Path()
        ..moveTo(-6.2, -4.5)
        ..lineTo(4.2, -1.2)
        ..lineTo(1.8, 5.2)
        ..lineTo(-5.2, 2.5)
        ..close();

      canvas.drawPath(leftEyePath, eyeLensWhite);
      canvas.drawPath(leftEyePath, eyeRimBlack);
    }
    canvas.restore();

    // RIGHT EYE
    canvas.save();
    canvas.translate(cx + 5.8, headCenter.dy + 0.5);
    canvas.scale(1.0, eyeScaleY);

    if (blink > 0.8) {
      final blinkSquint = Path()
        ..moveTo(-5, 0)
        ..quadraticBezierTo(0, 4, 5, 0);
      canvas.drawPath(blinkSquint, eyeRimBlack);
    } else {
      final rightEyePath = Path()
        ..moveTo(6.2, -4.5)
        ..lineTo(-4.2, -1.2)
        ..lineTo(-1.8, 5.2)
        ..lineTo(5.2, 2.5)
        ..close();

      canvas.drawPath(rightEyePath, eyeLensWhite);
      canvas.drawPath(rightEyePath, eyeRimBlack);
    }
    canvas.restore();

    canvas.restore(); // Restore head tilt
  }

  @override
  bool shouldRepaint(covariant _DetailedUpsideDownSpideyPainter oldDelegate) =>
      oldDelegate.blink != blink || oldDelegate.handWave != handWave;
}

/// Subtle 2D Spider-Man web-mesh texture watermark for the radar telemetry badge
const _kMiniWebMesh = _MiniWebMeshTexturePainter();

class _MiniWebMeshTexturePainter extends CustomPainter {
  const _MiniWebMeshTexturePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final webPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    final w = size.width;
    final h = size.height;

    // Corner radial spokes
    canvas.drawLine(Offset.zero, Offset(w * 0.4, h * 0.4), webPaint);
    canvas.drawLine(Offset(0, h), Offset(w * 0.4, h * 0.6), webPaint);
    canvas.drawLine(Offset(w, 0), Offset(w * 0.6, h * 0.4), webPaint);
    canvas.drawLine(Offset(w, h), Offset(w * 0.6, h * 0.6), webPaint);

    // Subtle catenary web arcs
    final arcPath = Path()
      ..moveTo(0, h * 0.3)
      ..quadraticBezierTo(w * 0.25, h * 0.2, w * 0.5, h * 0.3)
      ..quadraticBezierTo(w * 0.75, h * 0.2, w, h * 0.3);
    canvas.drawPath(arcPath, webPaint);

    final arcPath2 = Path()
      ..moveTo(0, h * 0.7)
      ..quadraticBezierTo(w * 0.25, h * 0.8, w * 0.5, h * 0.7)
      ..quadraticBezierTo(w * 0.75, h * 0.8, w, h * 0.7);
    canvas.drawPath(arcPath2, webPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
