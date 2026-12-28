import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Mengunduh [content] sebagai berkas teks lewat browser. Berkas diberi tanda
/// urutan byte UTF-8 (BOM) di awal supaya Excel membaca huruf dan simbol
/// dengan benar. Mengembalikan false bila browser menolak.
Future<bool> downloadTextFile({
  required String filename,
  required String content,
  String mimeType = 'text/csv',
}) async {
  try {
    final bytes = Uint8List.fromList([
      0xEF,
      0xBB,
      0xBF,
      ...utf8.encode(content),
    ]);
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: '$mimeType;charset=utf-8'),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
    anchor.href = url;
    anchor.download = filename;
    anchor.style.display = 'none';
    web.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    web.URL.revokeObjectURL(url);
    return true;
  } catch (_) {
    return false;
  }
}
