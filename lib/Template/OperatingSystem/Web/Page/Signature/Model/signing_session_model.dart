import '../../../../../Utils/Constant/enum.dart';
import 'signature_field_model.dart';

class SignerModel {
  final String signerEmail;
  final String signerName;
  final int order;
  final SignerRole role;
  final SignerStatus status;
  final List<SignatureFieldModel> fields;
  final DateTime? signedAt;
  final String? signatureImageUrl;

  SignerModel({
    required this.signerEmail,
    required this.signerName,
    this.order = 0,
    this.role = SignerRole.needsToSign,
    this.status = SignerStatus.pending,
    this.fields = const [],
    this.signedAt,
    this.signatureImageUrl,
  });

  factory SignerModel.fromMap(Map<String, dynamic> data) {
    return SignerModel(
      signerEmail: data['signerEmail'] ?? '',
      signerName: data['signerName'] ?? '',
      order: (data['order'] ?? 0).toInt(),
      role: SignerRole.values.firstWhere(
        (r) => r.name == (data['role'] ?? 'needsToSign'),
        orElse: () => SignerRole.needsToSign,
      ),
      status: SignerStatus.values.firstWhere(
        (s) => s.name == (data['status'] ?? 'pending'),
        orElse: () => SignerStatus.pending,
      ),
      fields: (data['fields'] as List<dynamic>? ?? [])
          .map((f) => SignatureFieldModel.fromMap(f as Map<String, dynamic>))
          .toList(),
      signedAt: data['signedAt'] != null
          ? DateTime.tryParse(data['signedAt'].toString())
          : null,
      signatureImageUrl: data['signatureImageUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'signerEmail': signerEmail,
      'signerName': signerName,
      'order': order,
      'role': role.name,
      'status': status.name,
      'fields': fields.map((f) => f.toMap()).toList(),
      'signedAt': signedAt?.toIso8601String(),
      'signatureImageUrl': signatureImageUrl,
    };
  }
}

class SigningDocumentModel {
  final String documentId;
  final String documentName;
  final String documentUrl;
  final String storagePath;

  SigningDocumentModel({
    required this.documentId,
    required this.documentName,
    required this.documentUrl,
    required this.storagePath,
  });

  factory SigningDocumentModel.fromMap(Map<String, dynamic> data) {
    return SigningDocumentModel(
      documentId: data['documentId'] ?? '',
      documentName: data['documentName'] ?? '',
      documentUrl: data['documentUrl'] ?? '',
      storagePath: data['storagePath'] ?? '',
    );
  }
}

class SignatureRequestModel {
  final String requestId;
  final List<SigningDocumentModel> documents;
  final String documentName;
  final String documentUrl;
  final List<SignerModel> signers;
  final SignatureRequestStatus status;
  final bool signingOrderEnabled;
  final String? targetSignerEmail;

  SignatureRequestModel({
    required this.requestId,
    required this.documents,
    required this.documentName,
    required this.documentUrl,
    required this.signers,
    this.status = SignatureRequestStatus.pending,
    this.signingOrderEnabled = false,
    this.targetSignerEmail,
  });

  factory SignatureRequestModel.fromMap(Map<String, dynamic> data, String id) {
    final List<SigningDocumentModel> docs =
        (data['documents'] as List<dynamic>? ?? [])
            .map((d) => SigningDocumentModel.fromMap(d as Map<String, dynamic>))
            .toList();

    return SignatureRequestModel(
      requestId: id,
      documents: docs,
      documentName:
          data['documentName'] ?? (docs.isNotEmpty ? docs[0].documentName : ''),
      documentUrl:
          data['documentUrl'] ?? (docs.isNotEmpty ? docs[0].documentUrl : ''),
      signers: (data['signers'] as List<dynamic>? ?? [])
          .map((s) => SignerModel.fromMap(s as Map<String, dynamic>))
          .toList(),
      status: SignatureRequestStatus.values.firstWhere(
        (s) => s.name == (data['status'] ?? 'pending'),
        orElse: () => SignatureRequestStatus.pending,
      ),
      signingOrderEnabled: data['signingOrderEnabled'] ?? false,
      targetSignerEmail: data['targetSignerEmail'],
    );
  }
}
