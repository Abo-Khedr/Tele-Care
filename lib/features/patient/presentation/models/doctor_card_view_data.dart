class DoctorCardViewData {
  final String id;
  final String name;
  final String? imageUrl;
  final String specialization;
  final double rating;
  final bool verified;
  final String experience;
  final String price;
  final String location;

  DoctorCardViewData({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.specialization,
    required this.rating,
    required this.verified,
    required this.experience,
    required this.price,
    required this.location,
  });
}
