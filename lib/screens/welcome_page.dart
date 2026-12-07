import 'package:material_ui/material_ui.dart';
// If you get an error on the line above, use this one instead:
// import 'package:flutter/material.dart';

import '../data/account_service.dart';
import '../data/vrienden_repository.dart';
import 'login_page.dart';
import 'signup_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({
    super.key,
    required this.vriendenRepository,
    this.account,
  });

  final VriendenRepository vriendenRepository;
  final AccountService? account; // null in demo mode

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF120830),
              Color(0xFF120830),
              Color(0xFF433A70),
            ],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bool desktop = constraints.maxWidth >= 900;
              final double sw = desktop
                  ? (constraints.maxWidth > 1100 ? 1100 : constraints.maxWidth)
                  : (constraints.maxWidth > 430 ? 430 : constraints.maxWidth);
              final double sh = constraints.maxHeight;

              // Photo card: wide on a laptop, tall on a phone
              final double ch;
              final double cw;
              if (desktop) {
                ch = (sh * 0.42) < 400 ? (sh * 0.42) : 400;
                cw = (sw * 0.72) < (ch * 2.1) ? (sw * 0.72) : (ch * 2.1);
              } else {
                final double maxCh = sh * 0.40;
                ch = (sw * 0.59 * 1.42) < maxCh ? (sw * 0.59 * 1.42) : maxCh;
                cw = ch / 1.42;
              }
              // Size reference for the labels (same as the phone card width)
              final double ref = ch / 1.42;

              final double btnW = desktop ? 360 : sw * 0.66;
              final double titleSize = desktop ? 48 : 32;
              final double subSize = desktop ? 18 : 15;

              return Center(
                child: SizedBox(
                  width: sw,
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: sh),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            SizedBox(height: sh * 0.06),

                            // ---------- Title ----------
                            Text(
                              'Welcome !',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: titleSize,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Hi there!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: subSize,
                                fontFamily: 'Georgia',
                                fontFamilyFallback: ['serif'],
                              ),
                            ),

                            const SizedBox(height: 14),

                            // ---------- Photo + labels + arcs ----------
                            _buildPhotoArea(sw, cw, ch, ref),

                            const Spacer(),

                            // ---------- Buttons ----------
                            SizedBox(
                              width: btnW,
                              height: 54,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) => SignUpPage(
                                              vriendenRepository:
                                                  vriendenRepository,
                                              account: account,
                                            )),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.black,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'Create Account',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Georgia',
                                    fontFamilyFallback: ['serif'],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 26),
                            SizedBox(
                              width: btnW,
                              height: 54,
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) => LoginPage(
                                              vriendenRepository:
                                                  vriendenRepository,
                                              account: account,
                                            )),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(
                                      color: Colors.white, width: 2),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'Log in',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: 'Georgia',
                                    fontFamilyFallback: ['serif'],
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: sh * 0.08),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // ---------- The photo card with the tilted labels and curved lines ----------
  Widget _buildPhotoArea(double sw, double cw, double ch, double ref) {
    final double vPad = ch * 0.04;
    final Rect card = Rect.fromLTWH((sw - cw) / 2, vPad, cw, ch);

    return SizedBox(
      width: sw,
      height: ch + vPad * 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Photo
          Positioned.fromRect(
            rect: card,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(ref * 0.13),
              child: Image.asset(
                'assets/images/welcome.jpg', // TODO: put your photo here
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF0B1A33), Color(0xFF5C8FB5)],
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.music_note,
                        color: Colors.white54, size: 60),
                  ),
                ),
              ),
            ),
          ),

          // Curved white lines
          Positioned.fill(
            child: CustomPaint(painter: _ArcsPainter(card)),
          ),

          // Tilted labels
          _label(card, ref, 'Live', fx: 0.07, fy: 0.08, angle: 0.44),
          _label(card, ref, 'Music', fx: 1.01, fy: 0.59, angle: -0.26),
          _label(card, ref, 'Enjoy', fx: 0.07, fy: 0.89, angle: -0.26),
        ],
      ),
    );
  }

  // fx / fy = center of the label, relative to the photo card (0..1)
  Widget _label(Rect card, double cw, String text,
      {required double fx, required double fy, required double angle}) {
    final double lw = cw * 0.40;
    final double lh = cw * 0.17;
    final double cx = card.left + fx * card.width;
    final double cy = card.top + fy * card.height;

    return Positioned(
      left: cx - lw / 2,
      top: cy - lh / 2,
      width: lw,
      height: lh,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xB33D3A50),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: cw * 0.11,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

// Draws the two thin white curves (top right + bottom left)
class _ArcsPainter extends CustomPainter {
  final Rect card;
  _ArcsPainter(this.card);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    Offset p(double fx, double fy) =>
        Offset(card.left + fx * card.width, card.top + fy * card.height);

    // Top right
    final path1 = Path()
      ..moveTo(p(0.79, -0.022).dx, p(0.79, -0.022).dy)
      ..arcToPoint(
        p(1.042, 0.216),
        radius: Radius.elliptical(0.253 * card.width, 0.238 * card.height),
        clockwise: true,
      );
    canvas.drawPath(path1, paint);

    // Bottom left
    final path2 = Path()
      ..moveTo(p(0.031, 0.791).dx, p(0.031, 0.791).dy)
      ..arcToPoint(
        p(0.28, 1.03),
        radius: Radius.elliptical(0.249 * card.width, 0.239 * card.height),
        clockwise: false,
      );
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant _ArcsPainter oldDelegate) =>
      oldDelegate.card != card;
}