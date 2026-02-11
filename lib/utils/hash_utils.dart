

import 'dart:convert';

import 'package:crypto/crypto.dart';

String md5base64(String text) {
  final md5Bytes = md5.convert(utf8.encode(text));
  return base64.encode(md5Bytes.bytes);
} 