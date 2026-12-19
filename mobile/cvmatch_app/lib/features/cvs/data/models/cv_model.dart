
class CvModel {
  final int id;
  final String fileName;
  final DateTime? uploadedAt;

  CvModel({
    required this.id,
    required this.fileName,
    this.uploadedAt,
  });

  factory CvModel.fromJson(Map<String, dynamic> json) {
    return CvModel(
      id: json['id'],
      fileName: json['fileName'],
      uploadedAt: json['uploadedAt'] != null
          ? DateTime.parse(json['uploadedAt'])
          : null,
    );
  }
}
