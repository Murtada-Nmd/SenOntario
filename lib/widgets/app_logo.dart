import 'package:flutter/widgets.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.imageSize = 48});

  final double imageSize;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo_senontario.jpeg',
      width: imageSize,
      height: imageSize,
      fit: BoxFit.contain,
    );
  }
}
