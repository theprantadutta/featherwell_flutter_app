import '../api/api_client.dart';
import 'receipt_verifier.dart';

/// `POST purchases/verify`. Anything short of a clear answer (offline, signed out,
/// a server error, a store outage) is transient: deliver locally and keep the receipt queued.
final class ApiReceiptVerifier implements ReceiptVerifier {
  ApiReceiptVerifier({required this.api, required this.online});

  final ApiClient api;
  final bool Function() online;

  @override
  Future<VerifyOutcome> verify(ReceiptPayload payload) async {
    if (!online()) return VerifyOutcome.transient;
    try {
      final r = await api.post('purchases/verify', payload.toJson());
      if (!r.ok) return VerifyOutcome.transient;
      return switch (r.json['status']) {
        'verified' => VerifyOutcome.granted,
        'pending' => VerifyOutcome.pending,
        'rejected' => VerifyOutcome.rejected,
        _ => VerifyOutcome.transient,
      };
    } on ApiUnavailable {
      return VerifyOutcome.transient;
    }
  }
}
