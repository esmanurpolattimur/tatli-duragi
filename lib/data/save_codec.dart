import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../domain/content.dart';
import '../domain/save_data.dart';

/// Why a save code was refused. The current save is never touched.
enum SaveCodeError { empty, prefix, shape, encoding, checksum, content }

class SaveCodeException implements Exception {
  const SaveCodeException(this.error);
  final SaveCodeError error;
  @override
  String toString() => 'SaveCodeException($error)';
}

/// Section 13 save code: `TD1.` + base64url(gzip(JSON)) + `.` + CRC32.
/// The checksum is over the JSON bytes, written as 8 hex digits.
abstract final class SaveCodec {
  static const String prefix = 'TD1.';

  static String encode(SaveData s) {
    final bytes = utf8.encode(jsonEncode(s.toJson()));
    final zipped = const GZipEncoder().encodeBytes(bytes);
    final body = base64Url.encode(zipped).replaceAll('=', '');
    final crc = getCrc32(bytes).toRadixString(16).padLeft(8, '0');
    return '$prefix$body.$crc';
  }

  /// Parses a pasted code; whitespace around and inside (line breaks from
  /// chat apps) is ignored.
  static SaveData decode(String code, Content content) {
    final text = code.replaceAll(RegExp(r'\s'), '');
    if (text.isEmpty) throw const SaveCodeException(SaveCodeError.empty);
    if (!text.startsWith(prefix)) throw const SaveCodeException(SaveCodeError.prefix);
    final parts = text.substring(prefix.length).split('.');
    if (parts.length != 2 || parts[0].isEmpty || !RegExp(r'^[0-9a-fA-F]{8}$').hasMatch(parts[1])) {
      throw const SaveCodeException(SaveCodeError.shape);
    }
    final Uint8List json;
    try {
      final b64 = parts[0].padRight((parts[0].length + 3) ~/ 4 * 4, '=');
      json = Uint8List.fromList(const GZipDecoder().decodeBytes(base64Url.decode(b64), verify: true));
    } catch (_) {
      throw const SaveCodeException(SaveCodeError.encoding);
    }
    if (getCrc32(json) != int.parse(parts[1], radix: 16)) throw const SaveCodeException(SaveCodeError.checksum);
    try {
      final map = jsonDecode(utf8.decode(json));
      if (map is! Map) throw const FormatException('not an object');
      return SaveData.fromJson(map.cast<String, Object?>(), content);
    } catch (_) {
      throw const SaveCodeException(SaveCodeError.content);
    }
  }
}
