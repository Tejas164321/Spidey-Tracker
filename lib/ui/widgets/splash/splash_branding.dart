import 'package:flutter/material.dart';

class SplashBranding extends StatelessWidget {
  const SplashBranding({
    super.key,
    required this.fadeProgress,
    required this.slideProgress,
    required this.glowPulse,
    required this.maxWidth,
  });

  final double fadeProgress;
  final double slideProgress;
  final double glowPulse;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final logoW = (maxWidth * 0.70).clamp(230.0, 390.0);
    final logoH = logoW * (289.0 / 610.0);

    return Opacity(
      opacity: fadeProgress.clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, slideProgress),
        child: SizedBox(
          width: logoW,
          height: logoH,
          child: CustomPaint(
            size: Size(logoW, logoH),
            painter: _SpideyTrackerLogoPainter(glowPulse: glowPulse),
          ),
        ),
      ),
    );
  }
}

class _SpideyTrackerLogoPainter extends CustomPainter {
  const _SpideyTrackerLogoPainter({
    required this.glowPulse,
  });

  final double glowPulse;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 610.0;
    canvas.save();
    canvas.scale(scale, scale);

    final path = _getOrBuildLogoPath();

    final redGlow = Paint()
      ..color = const Color(0xFFFF3D00).withValues(alpha: 0.28 + 0.18 * glowPulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14.0)
      ..style = PaintingStyle.fill;
    canvas.save();
    canvas.translate(0, 10.5882);
    canvas.drawPath(path, redGlow);
    canvas.restore();

    final blackShadow = Paint()
      ..color = const Color(0xFF000000).withValues(alpha: 0.85)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5)
      ..style = PaintingStyle.fill;
    canvas.save();
    canvas.translate(0, 3.5);
    canvas.drawPath(path, blackShadow);
    canvas.restore();

    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..isAntiAlias = false;
    canvas.drawPath(path, whitePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SpideyTrackerLogoPainter oldDelegate) =>
      oldDelegate.glowPulse != glowPulse;
}

Path? _cachedLogoPath;

Path _getOrBuildLogoPath() {
  if (_cachedLogoPath != null) return _cachedLogoPath!;

  final path = Path();
  double cx = 0.0, cy = 0.0;
  final regex = RegExp(r'([MVHZ])([^MVHZ]*)');

  for (final match in regex.allMatches(_kLogoPath)) {
    final cmd = match.group(1)!;
    final val = match.group(2)!.trim();

    if (cmd == 'M') {
      final parts = val.split(RegExp(r'\s+'));
      cx = double.parse(parts[0]);
      cy = double.parse(parts[1]);
      path.moveTo(cx, cy);
    } else if (cmd == 'V') {
      cy = double.parse(val);
      path.lineTo(cx, cy);
    } else if (cmd == 'H') {
      cx = double.parse(val);
      path.lineTo(cx, cy);
    } else if (cmd == 'Z') {
      path.close();
    }
  }

  _cachedLogoPath = path;
  return path;
}

const String _kLogoPath = 'M51.4777 91.2483V95.122H70.8465V91.2483H74.7202V79.627H70.8465V75.7533H43.7303V71.8795H35.9828V68.0058H32.109V60.2583H28.2353V33.1421H32.109V25.3946H35.9828V21.5209H43.7303V17.6471H78.594V21.5209H86.3415V25.3946H90.2152V33.1421H94.0889V44.7633H74.7202V40.8896H70.8465V37.0158H51.4777V40.8896H47.604V52.5108H51.4777V56.3846H78.594V60.2583H86.3415V64.132H90.2152V71.8795H94.0889V98.9957H90.2152V106.743H86.3415V110.617H78.594V114.491H43.7303V110.617H35.9828V106.743H32.109V98.9957H28.2353V83.5008H47.604V91.2483H51.4777ZM153.246 40.8896V37.0158H133.877V64.132H153.246V60.2583H157.119V40.8896H153.246ZM164.867 79.627V83.5008H133.877V114.491H114.508V17.6471H160.993V21.5209H168.741V25.3946H172.614V33.1421H176.488V68.0058H172.614V71.8795H168.741V79.627H164.867ZM216.428 17.6471V114.491H197.059V17.6471H216.428ZM275.694 40.8896V37.0158H256.325V95.122H275.694V91.2483H279.568V40.8896H275.694ZM298.936 33.1421V98.9957H295.063V106.743H291.189V110.617H283.441V114.491H236.957V17.6471H283.441V21.5209H291.189V25.3946H295.063V33.1421H298.936ZM381.487 95.122V114.491H319.507V17.6471H381.487V37.0158H338.876V56.3846H373.74V75.7533H338.876V95.122H381.487ZM425.3 83.5008H421.426V79.627H417.553V75.7533H413.679V71.8795H409.805V68.0058H405.931V64.132H402.058V17.6471H421.426V56.3846H425.3V60.2583H429.174V64.132H440.795V60.2583H444.669V56.3846H448.543V17.6471H467.911V64.132H464.038V68.0058H460.164V71.8795H456.29V75.7533H452.416V79.627H448.543V83.5008H444.669V114.491H425.3V83.5008ZM86.3415 152.647V172.016H66.9727V249.491H47.604V172.016H28.2353V152.647H86.3415ZM145.646 175.89V172.016H126.277V199.132H145.646V195.258H149.52V175.89H145.646ZM165.014 214.627H168.888V249.491H149.52V218.501H126.277V249.491H106.908V152.647H153.393V156.521H161.141V160.395H165.014V168.142H168.888V203.006H165.014V206.88H161.141V210.753H165.014V214.627ZM232.07 206.88V183.637H228.196V179.763H224.323V175.89H216.575V179.763H212.701V183.637H208.828V206.88H232.07ZM193.333 175.89V172.016H197.206V168.142H201.08V164.268H204.954V160.395H208.828V156.521H212.701V152.647H228.196V156.521H232.07V160.395H235.944V164.268H239.818V168.142H243.691V172.016H247.565V175.89H251.439V249.491H232.07V226.248H208.828V249.491H189.459V175.89H193.333ZM295.252 226.248V230.122H314.621V226.248H318.494V218.501H337.863V233.996H333.989V241.743H330.116V245.617H322.368V249.491H287.504V245.617H279.757V241.743H275.883V233.996H272.009V168.142H275.883V160.395H279.757V156.521H287.504V152.647H322.368V156.521H330.116V160.395H333.989V168.142H337.863V183.637H318.494V175.89H314.621V172.016H295.252V175.89H291.378V226.248H295.252ZM408.641 210.753H412.515V214.627H416.389V249.491H397.02V218.501H393.146V214.627H389.272V210.753H377.651V249.491H358.282V152.647H377.651V191.385H389.272V187.511H393.146V183.637H397.02V152.647H416.389V187.511H412.515V191.385H408.641V195.258H404.767V199.132H400.894V203.006H404.767V206.88H408.641V210.753ZM498.935 230.122V249.491H436.955V152.647H498.935V172.016H456.324V191.385H491.188V210.753H456.324V230.122H498.935ZM558.243 175.89V172.016H538.875V199.132H558.243V195.258H562.117V175.89H558.243ZM577.612 214.627H581.486V249.491H562.117V218.501H538.875V249.491H519.506V152.647H565.991V156.521H573.738V160.395H577.612V168.142H581.486V203.006H577.612V206.88H573.738V210.753H577.612V214.627Z';
