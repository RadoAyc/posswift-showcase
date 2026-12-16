import 'dart:convert';

import 'package:cryptography_plus/cryptography_plus.dart';
import 'package:flutter/services.dart';

/// Parsed claims from a valid license JWT.
class LicenseTokenClaims {
  const LicenseTokenClaims({
    required this.storeId,
    required this.licenseId,
    required this.planTier,
    required this.source,
    required this.issuedAt,
    required this.expiresAt,
    this.deviceFingerprint,
  });

  final String storeId;
  final String licenseId;
  final String planTier;
  final String source;
  final DateTime issuedAt;
  final DateTime? expiresAt;

  /// Device this token was bound to (`dfp` claim), or null for unbound
  /// (manual / lifetime) tokens. See [LicenseTokenVerifier.verify].
  final String? deviceFingerprint;
}

/// Verifies license JWTs signed with Ed25519 by the `issue-license` Edge
/// Function. Loads the bundled public key once; subsequent calls reuse it.
class LicenseTokenVerifier {
  SimplePublicKey? _cachedKey;

  Future<SimplePublicKey> _publicKey() async {
    if (_cachedKey != null) return _cachedKey!;

    // The public key is bundled as base64-encoded SPKI (DER). The raw 32-byte
    // Ed25519 key is the last 32 bytes of that blob.
    final b64 = (await rootBundle.loadString('assets/billing/license_public.b64')).trim();
    final der = base64.decode(b64);
    final rawKey = der.sublist(der.length - 32);

    _cachedKey = SimplePublicKey(rawKey, type: KeyPairType.ed25519);
    return _cachedKey!;
  }

  /// Returns parsed [LicenseTokenClaims] if the JWT has a valid Ed25519
  /// signature and has not expired. Returns null on any failure.
  ///
  /// Set [allowExpired] to skip the expiry check only, so a device-binding
  /// check can tell "wrong device" apart from "expired".
  Future<LicenseTokenClaims?> verify(
    String jwt, {
    String? expectedDeviceFingerprint,
    bool allowExpired = false,
  }) async {
    try {
      final parts = jwt.split('.');
      if (parts.length != 3) return null;

      final headerAndPayload = '${parts[0]}.${parts[1]}';
      final sigBytes = _b64urlDecode(parts[2]);
      final messageBytes = Uint8List.fromList(utf8.encode(headerAndPayload));

      final algorithm = Ed25519();
      final pubKey = await _publicKey();
      final signature = Signature(sigBytes, publicKey: pubKey);

      final valid = await algorithm.verify(messageBytes, signature: signature);
      if (!valid) return null;

      final payload = jsonDecode(
        utf8.decode(_b64urlDecode(parts[1])),
      ) as Map<String, dynamic>;

      // `exp` is how long the token is valid. `ent_exp` is when the
      // entitlement ends. The two can differ, so the entitlement end is read
      // from `ent_exp` and falls back to `exp` for older tokens.
      final exp = payload['exp'] as int?;
      final entExp = payload['ent_exp'] as int? ?? exp;
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      if (!allowExpired && exp != null && exp < now) return null;

      // Device binding: a token minted for a specific device must
      // only verify on THAT device. Reject a token whose `dfp` is not ours.
      // Tokens without a `dfp` (legacy / manual / lifetime) are accepted.
      final dfp = payload['dfp'] as String?;
      if (dfp != null &&
          expectedDeviceFingerprint != null &&
          dfp != expectedDeviceFingerprint) {
        return null;
      }

      // Entitlement end, not token validity: this is what callers persist as
      // the licence's expiry date.
      final expiresAt =
          entExp != null ? DateTime.fromMillisecondsSinceEpoch(entExp * 1000) : null;
      // 50-year sentinel means lifetime license — treat as null.
      final isLifetime = expiresAt != null &&
          expiresAt.isAfter(DateTime.now().add(const Duration(days: 365 * 40)));

      return LicenseTokenClaims(
        storeId: payload['sub'] as String,
        licenseId: payload['license_id'] as String,
        planTier: payload['plan_tier'] as String,
        source: payload['source'] as String,
        issuedAt: DateTime.fromMillisecondsSinceEpoch((payload['iat'] as int) * 1000),
        expiresAt: isLifetime ? null : expiresAt,
        deviceFingerprint: dfp,
      );
    } catch (_) {
      return null;
    }
  }

  static Uint8List _b64urlDecode(String input) {
    // Re-pad and convert URL-safe characters before decoding.
    final padded = input.padRight((input.length + 3) & ~3, '=')
        .replaceAll('-', '+')
        .replaceAll('_', '/');
    return base64.decode(padded);
  }
}
