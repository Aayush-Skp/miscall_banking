import 'dart:convert';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart';
import 'package:http/http.dart' as http;
import 'package:pointycastle/export.dart';

String _currentKey = '''-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAoWK9i+TR9U2h4wwiYEyEeVKhgTa42UNuTTwufTjGTldkgSb5tRf+2NbtmQfVSz1QYib500olGKzSz5cSbblbzvUNoQZ+mG8BIFUMN19/zmrJ4ma+PHpypMwLisrXwoD2L4CkQNe1cDdt9foJBtW2PP96AA7Dm73y93pxAYk6bymaQunMmruzsJaPPb5MWThYzZnYH7CEN/memLGOXRU6b2qHeCNX6UW1MH/+0avVLki1il+BasILOBfrZtK/11bs1JIfwzZSqv+0S+dzqFrDL0iQzRlEdpdsjRDVwBcW8GhcQykVtO5iQTbZ/V39La1sCWUVWFsaMyap1ol9Qg8kPQIDAQAB
-----END PUBLIC KEY-----''';

String _prodKey = '''-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAn5EZNMw/FomT7/jUC/VdKm/Sk/LF4nwZU2adOHm1g+idfNyYVW1BZfmQJSG820SK2zzZkr9Z2uc2fnTrmvC1gq1WKrmHaoM9mFnXWFCJiFM7p39brS0LsGfgYLjXWhqU/QuvPzoXLgziz1hLvOK0sS6crZpkC7gqCZVTGOCdBCKY1zAWRgwtqsX5DX8XzwxaKZ4Se+H7F9ihotIQln/FT3KadFg4b046C6dyyZVbPhv5x4ZhpaCFF4uws4X4IHVN7AUKZHXEVRTCB4Q8eYMetkFnmcbz0HIAacJ3tCuJ9D+apQ8yVNLAKXSFLaFf6Z/dQ1Aq4TOWulB0UymsA9DUfwIDAQAB
-----END PUBLIC KEY-----''';

class Encrytion {
  encrytp({required String callerId, required String phone}) async {
    _currentKey = _prodKey;
    String caller = callerId;

    // String receiver = '9820499111';
    String receiver = phone;
    String baseUrl = 'https://ismart.devanasoft.com.np/missedcallbanking';

    String callerData = await _generatePayload(data: caller);
    String receiverData = await _generatePayload(data: receiver);
    Map<String, dynamic> reqBody = {
      'callerID': callerData,
      'receivingMobileNumber': receiverData,
    };

    try {
      http.Response res = await http.post(
        Uri.parse(baseUrl),
        body: jsonEncode(reqBody),
        headers: {
          'Content-Type': 'application/json',
          'Accept': '*/*',
        },
      );
      print('Response caught :');
      print(res.body);
      print(res.statusCode);
      print('Response End');
    } catch (e) {
      print('Error Caught :');
      print(e.toString());
      print('Error End ');
    }
  }
}

Future<String> _generatePayload({required String data}) async {
  final pubKey = await parseKey('keys/public.pem');
  final cipher = PKCS1Encoding(RSAEngine())
    ..init(
      true,
      PublicKeyParameter<RSAPublicKey>(pubKey),
    );
  final input = Uint8List.fromList(utf8.encode(data));
  final output = cipher.process(input);
  final base64Output = base64.encode(output);
  return base64Output;
}

Future<RSAPublicKey> parseKey<T extends RSAAsymmetricKey>(
    String filename) async {
  // final file = File(filename);
  // final key = await file.readAsString();
  final parser = RSAKeyParser();
  return parser.parse(_currentKey) as RSAPublicKey;
}


// import 'dart:convert';
// import 'dart:typed_data';

// import 'package:http/http.dart' as http;
// import 'package:pointycastle/export.dart';
// import 'package:rsa_encrypt/rsa_encrypt.dart';

// class Util {
//   static String keyString =
//       '''MIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQChYr2L5NH1TaHjDCJgTIR5UqGBNrjZQ25NPC59OMZOV2SBJvm1F/7Y1u2ZB9VLPVBiJvnTSiUYrNLPlxJtuVvO9Q2hBn6YbwEgVQw3X3/OasniZr48enKkzAuKytfCgPYvgKRA17VwN231+gkG1bY8/3oADsObvfL3enEBiTpvKZpC6cyau7Owlo89vkxZOFjNmdgfsIQ3+Z6YsY5dFTpvaod4I1fpRbUwf/7Rq9UuSLWKX4Fqwgs4F+tm0r/XVuzUkh/DNlKq/7RL53OoWsMvSJDNGUR2l2yNENXAFxbwaFxDKRW07mJBNtn9Xf0trWwJZRVYWxozJqnWiX1CDyQ9AgMBAAECggEBAIAfQLXYEit512TGVGA5Pw6GYDuR8wxhMSdV+N5m/WBilyLFi4aOpz8E2pocEuRpp/BUWw+4FF1TjwVJPVMozc8u0wQcgNKJhc5iVpF7Wp7IPsBjqvGekHdumlc0lDgRY+DwcvYbiiqthrm6KAJqFgS1GekDz51MHqEEbsS2alKm3zhUIrf8fQjyg97E0wwDl01ps+x3mq4QTRzAFyHxrkzXdKe5E9jKRqEs9f9COEs1YSG7IWkm52CQLeHz1Kgpcj+B1wxnZmYFJ8w3LBuEnL+TVtcrugZzKOHSyu1RZLyrvcpoTWmN2gU0ZWlYk2w+qDzv6ZlADXzDf3u5j2nJhm0CgYEA9O8xDqwZ35JFFUPQziT5jjf5rAFghCRYQr6APSUNKs0KCaUVp4H++AsxriTPh8cV+PvKbIygPS0ZdN0ZI2c8gUJgRFrlynXTidmuYvbqsSWgS2IzZQG4pAXWSxYoJz0YynykW2HHmkXtR3Alz7+KVbICNRLmHCujBgLbPFbDPDcCgYEAqK1ClvjsqW1vPExrKMDiixt0KwuBH8o0Szipe3HrjSyLxfIfLFKZuR5hToin2pNAZMrdby8W8/Jng8625aC9fOQQUT0Iesw4FrL1upa8i78D8x4ZPXz2mdvk+nGBYULrEH92ptJB1JFJX2QrTpgaKM8yEtT0juKF8kVJOUVusSsCgYAsnNihpIU97KV6nxSMR73Qwq9OPh33U6tj1NEE0hfY4OngIdqU3R+0zE0rO/c08vU0maAgL2kMW4eUeqUWhrpFjPJ94NSUEOwL4sNZsUHELGdK88MKtcqMzadfm9SKeR1n3FYPcvrpRa1XYrzwXyHyQ+8U/bE+FlCmSqTmE6OR9wKBgCdJM1k2YOiVNHM22T6Erj74BfaAl3JwBf3/FHpL7jDTTzqrSddo5aTYDpHcAjxGT5kqJqjertnie3mXi8GvznJoK+S/8lmndujShakPsppZwvG88OQBVu4+6PXrudaNX3JYPapdDjgUHqK5Ed0cT/txRphcQRmGaOwkdwl/wmhBAoGAM1rdaAQbDIt5pQFGeFLXTj7QfcrVRJvRZSTk1GZF1UYXb0QOHM77XqbNtJ6bM0/QxBpEi8biqYiAs5Mk45oQ8a0whi0cbBZQnLh9fkaePUU3SxHUSFufjDMQCXj0G17kmLlEmSrQ2rFjhEyJvg3XkOgE4JbQelTuNbzhGBUVHQA=''';
//   String currentKey =
//       // '''-----BEGIN RSA PRIVATE KEY-----
// // MIIEpAIBAAKCAQEAiXJueyXV9tWJLD8O+TeW8ytOlWf/Qd2ANQrGg4o3qFaJME8G
// // S63lgRr42k22TWQ+lMDuNrE3gzCm73tlnhjZp5BFHMrOod8yFcAuDYhwInYI48Ei
// // OJ2Ji+JqzDEx+bewHGIBYt2s0HwhyokI16KbZRwHTE8v1544eXNwH4dQcM3sP5gc
// // lPq42BgBy4uWQBvTs5sYH4+OVQMLJsTQl/Tt5O9i4jchUrHsofB1kFz+wtdNoY2s
// // yZYQ3xSJy5kGaeiavfQc3bxpH0qQ/Kz/VbqR3BHQztKsK8vyJp/BRowDDbray59o
// // lZeA9qQ1dXoHZaTp1Bmi6M9y2SUja2f38Ze5bwIDAQABAoIBADYx4bA7BffS0Mia
// // gJvxuFpffBfbLsHYxcGkYwvgxvtgS625qyDSC4lxiigBtl0jpq1euU7lZ58Z4ujQ
// // vgutfrzcXPPyX7Fh4UzEPyRk5NohsnWjZIvwShjXCQdEapEtRYqbdjJ2d7qpB2Xl
// // zI/B9QXUHGiRXKrnHxt8UfyMjUI8yTKJoOPCpIaJaH/apUqKkvGeW+W7NsRUkgzQ
// // LMWFR/tL55GZyT/Bx3aAvQDVU0uUZZeHVNwF8oXsNy1KhOb3XqyA0hMHdVyPXhBM
// // /eFoSlbCoD5AtkX+0Sf3s7Qh+v3JQorqQJepsAGGt+b4F0qyn8OAYq09ijt66ePf
// // 5SMtYhECgYEA46RKW+nLwRrxESxUuHL26kLNfjA8Hl6Rvaenb9cGQDVOR72WIbqd
// // xxFdKw5YpCTq11vNcg2kELMwWPFkFefJM8iXEjOdfjqPm7x4JiHEpjf/FXmWo4VV
// // Wm9dk+eSjQ4n2n/MIoCJ/RNwBZ7/XHfctKu57vmzuVPrWsgcyjdMu9kCgYEAmpG+
// // 1XL8t8oC/3gzPTYWbGVZEroQ8sQNt2fZ/IzNdMkzIfa8xLuVi95rpjBm7Lt394vU
// // +GUngGVIn9UgraSV4+xc/ITqavo9knlZE1oANMgnYyT1nIp5z5J55+gWOpcGo6WK
// // 8Ixd5E7Dl7F3uQnCb/Z977wbNHFpKfvK7QatuocCgYEAxoGUajQk/p58yunqcvGl
// // iUB5q2lqc10qH8UcCDXseH9DZOHZEk6GmXn10b7v4ytiMiwWqjdk8z8ekODm0wdN
// // d7+apT+nPdTZOAgQicf2kK/R26sshimV9YeZhYlxTVmjvTCmFQwbyDlz/SLaMYtA
// // RbheKhtK8vhQCtjn6hpw6nkCgYA1R+4vZ97Df+g+pfGLtRxPqzPkJ6118a0EvtC+
// // pM6h5kUw/PufGUZ4m2giNmcUTZ8R/uqf4UaXlNJO/kmwcZ6VncGD7lFcJPyahCf3
// // arvNdf1VyMS9fGJ28fgBv9gBxFOuj37wYoJvE9OKc8tgRoP20lIhFIeQMVPd/AS8
// // ZeP2+wKBgQCaeNFzMB8eh5XhhjtQfq5vuht771r3SoC9Tqv1qakoVRx2MJ2j4q90
// // EwMhpmDHeifr6ET0hNcpttKXv+s/syYQzEbLsa0eQZ/7QqfZRmjfJMDTuv3DEhFm
// // DWNldTlJYbe8Oy2PejVv9byAAH5Jb0U94J2Mwo9iPWa9q34/lV9I8g==
// // -----END RSA PRIVATE KEY-----''';
//       // '''-----BEGIN RSA PRIVATE KEY-----$keyString-----END RSA PRIVATE KEY-----''';
//       '''-----BEGIN PRIVATE KEY-----
// MIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQChYr2L5NH1TaHjDCJgTIR5UqGBNrjZQ25NPC59OMZOV2SBJvm1F/7Y1u2ZB9VLPVBiJvnTSiUYrNLPlxJtuVvO9Q2hBn6YbwEgVQw3X3/OasniZr48enKkzAuKytfCgPYvgKRA17VwN231+gkG1bY8/3oADsObvfL3enEBiTpvKZpC6cyau7Owlo89vkxZOFjNmdgfsIQ3+Z6YsY5dFTpvaod4I1fpRbUwf/7Rq9UuSLWKX4Fqwgs4F+tm0r/XVuzUkh/DNlKq/7RL53OoWsMvSJDNGUR2l2yNENXAFxbwaFxDKRW07mJBNtn9Xf0trWwJZRVYWxozJqnWiX1CDyQ9AgMBAAECggEBAIAfQLXYEit512TGVGA5Pw6GYDuR8wxhMSdV+N5m/WBilyLFi4aOpz8E2pocEuRpp/BUWw+4FF1TjwVJPVMozc8u0wQcgNKJhc5iVpF7Wp7IPsBjqvGekHdumlc0lDgRY+DwcvYbiiqthrm6KAJqFgS1GekDz51MHqEEbsS2alKm3zhUIrf8fQjyg97E0wwDl01ps+x3mq4QTRzAFyHxrkzXdKe5E9jKRqEs9f9COEs1YSG7IWkm52CQLeHz1Kgpcj+B1wxnZmYFJ8w3LBuEnL+TVtcrugZzKOHSyu1RZLyrvcpoTWmN2gU0ZWlYk2w+qDzv6ZlADXzDf3u5j2nJhm0CgYEA9O8xDqwZ35JFFUPQziT5jjf5rAFghCRYQr6APSUNKs0KCaUVp4H++AsxriTPh8cV+PvKbIygPS0ZdN0ZI2c8gUJgRFrlynXTidmuYvbqsSWgS2IzZQG4pAXWSxYoJz0YynykW2HHmkXtR3Alz7+KVbICNRLmHCujBgLbPFbDPDcCgYEAqK1ClvjsqW1vPExrKMDiixt0KwuBH8o0Szipe3HrjSyLxfIfLFKZuR5hToin2pNAZMrdby8W8/Jng8625aC9fOQQUT0Iesw4FrL1upa8i78D8x4ZPXz2mdvk+nGBYULrEH92ptJB1JFJX2QrTpgaKM8yEtT0juKF8kVJOUVusSsCgYAsnNihpIU97KV6nxSMR73Qwq9OPh33U6tj1NEE0hfY4OngIdqU3R+0zE0rO/c08vU0maAgL2kMW4eUeqUWhrpFjPJ94NSUEOwL4sNZsUHELGdK88MKtcqMzadfm9SKeR1n3FYPcvrpRa1XYrzwXyHyQ+8U/bE+FlCmSqTmE6OR9wKBgCdJM1k2YOiVNHM22T6Erj74BfaAl3JwBf3/FHpL7jDTTzqrSddo5aTYDpHcAjxGT5kqJqjertnie3mXi8GvznJoK+S/8lmndujShakPsppZwvG88OQBVu4+6PXrudaNX3JYPapdDjgUHqK5Ed0cT/txRphcQRmGaOwkdwl/wmhBAoGAM1rdaAQbDIt5pQFGeFLXTj7QfcrVRJvRZSTk1GZF1UYXb0QOHM77XqbNtJ6bM0/QxBpEi8biqYiAs5Mk45oQ8a0whi0cbBZQnLh9fkaePUU3SxHUSFufjDMQCXj0G17kmLlEmSrQ2rFjhEyJvg3XkOgE4JbQelTuNbzhGBUVHQA=
// -----END PRIVATE KEY-----''';
//   String encrypt(String plaintext) {
//     return '';
//   }

//   String signPayload(String payload, RSAPrivateKey privateKey) {
//     // Uint8List payloadBytes = Uint8List.fromList(utf8.encode(payload));

//     // final signer = RSASigner(SHA256Digest(), '0609608648016503040201');

//     // signer.init(true, PrivateKeyParameter<RSAPrivateKey>(privateKey));

//     // final signature = signer.generateSignature(payloadBytes);

//     // final signatureBase64 = base64Encode(signature.bytes);

//     // return signatureBase64;

//     // Convert the payload to Uint8List
//     Uint8List payloadBytes = Uint8List.fromList(utf8.encode(payload));

//     // Create an RSA engine
//     // Create an RSA engine
//     final rsaEngine = RSAEngine()
//       ..init(true, PrivateKeyParameter<RSAPrivateKey>(privateKey));

// // Create an OAEPEncoding with SHA-256 and MGF1 parameters
//     final oaepEncoding = OAEPEncoding(rsaEngine);

//     // Encrypt the payload
//     final encryptedBytes = oaepEncoding.process(payloadBytes);

//     // Convert the encrypted bytes to base64
//     final encryptedBase64 = base64Encode(encryptedBytes);

//     return encryptedBase64;
//   }

//   Future<void> testEncryption() async {
//     final privateKey = RsaKeyHelper().parsePrivateKeyFromPem(currentKey);

//     String caller = '9866330451';

//     String callerData = signPayload(caller, privateKey);

//     String receiver = '9820499222';

//     String receiverData = signPayload(receiver, privateKey);

//     Map<String, dynamic> reqBody = {
//       'callerID': callerData,
//       'receivingMobileNumber': receiverData,
//     };

//     try {
//       print(jsonEncode(reqBody));
//       http.Response res = await http.post(
//         Uri.parse('https://ismart.devanasoft.com.np/missedcallbanking'),
//         body: reqBody,
//       );
//       print(res.body);
//     } catch (e) {
//       print('API Exception Caught');
//       print(e);
//     }
//   }
// }


