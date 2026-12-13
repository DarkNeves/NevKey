import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Only small, static PNGs enter the encrypted logo store.
class LogoImage {
  LogoImage.fromPng(Uint8List source) : bytes = _checked(source);

  static const maxBytes = 100 * 1024;
  static const maxEdge = 128;
  static const maxTotalBytes = 2 * 1024 * 1024;
  final Uint8List bytes;

  static Uint8List _checked(Uint8List source) {
    const signature = [137, 80, 78, 71, 13, 10, 26, 10];
    if (source.length < 57 ||
        source.length > maxBytes ||
        !List.generate(
          8,
          (index) => source[index] == signature[index],
        ).every((value) => value)) {
      throw const FormatException();
    }
    final data = ByteData.sublistView(source);
    final image = BytesBuilder(copy: false);
    var offset = 8;
    var scanline = 0;
    var height = 0;
    var finished = false;
    while (offset + 12 <= source.length && !finished) {
      final length = data.getUint32(offset);
      final start = offset + 8;
      final end = start + length;
      if (end + 4 > source.length ||
          _crc(source, offset + 4, end) != data.getUint32(end)) {
        throw const FormatException();
      }
      final kind = String.fromCharCodes(source, offset + 4, start);
      if (offset == 8 && kind != 'IHDR') throw const FormatException();
      switch (kind) {
        case 'IHDR':
          if (length != 13 || offset != 8) throw const FormatException();
          final width = data.getUint32(start);
          height = data.getUint32(start + 4);
          final channels = switch (source[start + 9]) {
            0 => 1,
            2 => 3,
            4 => 2,
            6 => 4,
            _ => 0,
          };
          if (width < 1 ||
              width > maxEdge ||
              height < 1 ||
              height > maxEdge ||
              source[start + 8] != 8 ||
              channels == 0 ||
              source[start + 10] != 0 ||
              source[start + 11] != 0 ||
              source[start + 12] != 0) {
            throw const FormatException();
          }
          scanline = width * channels + 1;
        case 'IDAT':
          image.add(Uint8List.sublistView(source, start, end));
        case 'IEND':
          if (length != 0 || end + 4 != source.length) {
            throw const FormatException();
          }
          finished = true;
        case 'sRGB' || 'gAMA' || 'cHRM' || 'sBIT' || 'pHYs':
          if (length > 32 || image.isNotEmpty) throw const FormatException();
        default:
          throw const FormatException();
      }
      offset = end + 4;
    }
    if (!finished || image.isEmpty) throw const FormatException();
    final output = _ImageScanlines(scanline, height);
    final decoder = ZLibDecoder().startChunkedConversion(output);
    decoder.add(image.takeBytes());
    decoder.close();
    if (output.length != scanline * height) throw const FormatException();
    return Uint8List.fromList(source).asUnmodifiableView();
  }

  static int _crc(Uint8List bytes, int start, int end) {
    var crc = 0xffffffff;
    for (var i = start; i < end; i++) {
      crc = (crc >>> 8) ^ _crcTable[(crc ^ bytes[i]) & 0xff];
    }
    return crc ^ 0xffffffff;
  }

  static final _crcTable = List.generate(256, (value) {
    var crc = value;
    for (var i = 0; i < 8; i++) {
      crc = (crc >>> 1) ^ (crc.isOdd ? 0xedb88320 : 0);
    }
    return crc;
  });
}

class _ImageScanlines extends ByteConversionSinkBase {
  _ImageScanlines(this.scanline, this.height);
  final int scanline;
  final int height;
  int length = 0;

  @override
  void add(List<int> chunk) {
    if (length + chunk.length > scanline * height) {
      throw const FormatException();
    }
    for (
      var i = (scanline - length % scanline) % scanline;
      i < chunk.length;
      i += scanline
    ) {
      if (chunk[i] > 4) throw const FormatException();
    }
    length += chunk.length;
  }

  @override
  void close() {}
}
