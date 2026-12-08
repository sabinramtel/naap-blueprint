import 'dart:typed_data';

/// The brightness channel of one camera frame (US-028, US-032).
///
/// On Android the camera gives the Y plane first, one byte per pixel. On iOS
/// it gives BGRA, four bytes per pixel, and the green byte stands in for
/// brightness. [pixelStride] and [offset] cover both, so the light and blur
/// checks read every frame the same way without copying it.
class LumaFrame {
  final Uint8List bytes;
  final int width;
  final int height;
  final int rowStride;
  final int pixelStride;
  final int offset;

  const LumaFrame({
    required this.bytes,
    required this.width,
    required this.height,
    required this.rowStride,
    this.pixelStride = 1,
    this.offset = 0,
  });

  /// Brightness 0 to 255 of the pixel at column [x], row [y].
  int at(int x, int y) => bytes[y * rowStride + x * pixelStride + offset];
}
