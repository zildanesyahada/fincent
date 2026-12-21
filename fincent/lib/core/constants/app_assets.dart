/// Centralized asset path constants for Fincent.
class AppAssets {
  const AppAssets._();

  static const String _imagesDir = 'assets/images';

  /// Master vector logo source.
  static const String fincentLogoSvg = '$_imagesDir/fincent_logo.svg';

  /// High-resolution PNG logo (1024x1024) rendered from [fincentLogoSvg].
  static const String fincentLogoPng = '$_imagesDir/fincent_logo.png';
}
