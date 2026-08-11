class DoctorModel {
  final String id;
  final String name;
  final String specialty;
  final String categoryId;
  final double rating;
  final int reviewsCount;
  final String avatarUrl;
  final String bio;
  final String location;
  final double consultationFee;

  DoctorModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.categoryId,
    required this.rating,
    required this.reviewsCount,
    required this.avatarUrl,
    required this.bio,
    required this.location,
    required this.consultationFee,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      specialty: json['specialty'] ?? '',
      categoryId: json['categoryId'] ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewsCount: json['reviewsCount'] ?? 0,
      avatarUrl: json['avatarUrl'] ?? '',
      bio: json['bio'] ?? '',
      location: json['location'] ?? '',
      consultationFee: (json['consultationFee'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'specialty': specialty,
      'categoryId': categoryId,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'location': location,
      'consultationFee': consultationFee,
    };
  }
  
}