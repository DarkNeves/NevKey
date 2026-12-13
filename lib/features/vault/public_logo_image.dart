import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'logo_image.dart';

Future<LogoImage> normalizePublicLogo(Uint8List bytes) async {
  if (bytes.length < 16 || bytes.length > 256 * 1024) {
    throw const FormatException();
  }
  final header = ByteData.sublistView(bytes);
  if (header.getUint32(0) == 0x00000100) return _normalizeIcon(bytes);
  final format = header.getUint32(0);
  final isWebp = format == 0x52494646 && header.getUint32(8) == 0x57454250;
  if (format != 0x89504e47 && format >> 8 != 0xffd8ff && !isWebp) {
    throw const FormatException();
  }
  try {
    return LogoImage.fromPng(bytes);
  } on FormatException {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    try {
      final picture = await ui.ImageDescriptor.encoded(buffer);
      try {
        if (picture.width > 1024 ||
            picture.height > 1024 ||
            picture.width < 8 ||
            picture.height < 8) {
          throw const FormatException();
        }
        final ratio = math.min(
          1.0,
          LogoImage.maxEdge / math.max(picture.width, picture.height),
        );
        final codec = await picture.instantiateCodec(
          targetWidth: (picture.width * ratio).round(),
          targetHeight: (picture.height * ratio).round(),
        );
        try {
          if (codec.frameCount != 1) throw const FormatException();
          return await _png((await codec.getNextFrame()).image);
        } finally {
          codec.dispose();
        }
      } finally {
        picture.dispose();
      }
    } finally {
      buffer.dispose();
    }
  }
}

Future<LogoImage> _normalizeIcon(Uint8List bytes) async {
  final data = ByteData.sublistView(bytes);
  final count = data.getUint16(4, Endian.little);
  if (count < 1 || count > 16 || 6 + count * 16 > bytes.length) {
    throw const FormatException();
  }
  final frames = <({int width, int height, int start, int size})>[];
  for (var i = 0; i < count; i++) {
    final entry = 6 + i * 16;
    final width = bytes[entry] == 0 ? 256 : bytes[entry];
    final height = bytes[entry + 1] == 0 ? 256 : bytes[entry + 1];
    final size = data.getUint32(entry + 8, Endian.little);
    final start = data.getUint32(entry + 12, Endian.little);
    if (size >= 16 && start >= 6 + count * 16 && start + size <= bytes.length) {
      frames.add((width: width, height: height, start: start, size: size));
    }
  }
  frames.sort((a, b) => (b.width * b.height).compareTo(a.width * a.height));
  for (final frame in frames) {
    if (data.getUint32(frame.start) == 0x89504e47) {
      return normalizePublicLogo(
        Uint8List.sublistView(bytes, frame.start, frame.start + frame.size),
      );
    }
    final start = frame.start;
    final width = frame.width;
    final height = frame.height;
    final pixelBytes = width * height * 4;
    final strideMask = ((width + 31) ~/ 32) * 4;
    if (frame.size < 40 + pixelBytes ||
        width > LogoImage.maxEdge ||
        height > LogoImage.maxEdge ||
        data.getUint32(start, Endian.little) != 40 ||
        data.getInt32(start + 4, Endian.little) != width ||
        data.getInt32(start + 8, Endian.little) != height * 2 ||
        data.getUint16(start + 12, Endian.little) != 1 ||
        data.getUint16(start + 14, Endian.little) != 32 ||
        data.getUint32(start + 16, Endian.little) != 0) {
      continue;
    }
    final pixels = Uint8List(pixelBytes);
    final bitmap = start + 40;
    final mask = bitmap + pixelBytes;
    final hasMask = mask + strideMask * height <= start + frame.size;
    var hasAlpha = false;
    for (var row = 0; row < height; row++) {
      final offset = bitmap + (height - row - 1) * width * 4;
      pixels.setRange(row * width * 4, (row + 1) * width * 4, bytes, offset);
      for (var x = 0; x < width; x++) {
        hasAlpha = hasAlpha || pixels[(row * width + x) * 4 + 3] != 0;
      }
    }
    for (var row = 0; row < height; row++) {
      for (var x = 0; x < width; x++) {
        final pixel = (row * width + x) * 4;
        final masked =
            hasMask &&
            bytes[mask + (height - row - 1) * strideMask + x ~/ 8] &
                    (128 >> (x % 8)) !=
                0;
        final alpha = masked ? 0 : (hasAlpha ? pixels[pixel + 3] : 255);
        // Raw image descriptors use premultiplied color channels.
        for (var channel = 0; channel < 3; channel++) {
          pixels[pixel + channel] = pixels[pixel + channel] * alpha ~/ 255;
        }
        pixels[pixel + 3] = alpha;
      }
    }
    final buffer = await ui.ImmutableBuffer.fromUint8List(pixels);
    try {
      final picture = ui.ImageDescriptor.raw(
        buffer,
        width: width,
        height: height,
        pixelFormat: ui.PixelFormat.bgra8888,
      );
      try {
        final codec = await picture.instantiateCodec();
        try {
          return await _png((await codec.getNextFrame()).image);
        } finally {
          codec.dispose();
        }
      } finally {
        picture.dispose();
      }
    } finally {
      buffer.dispose();
    }
  }
  throw const FormatException();
}

Future<LogoImage> _png(ui.Image image) async {
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw const FormatException();
    return LogoImage.fromPng(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
  } finally {
    image.dispose();
  }
}
