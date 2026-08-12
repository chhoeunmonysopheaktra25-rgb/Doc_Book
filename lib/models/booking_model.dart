class BookingModel {
  final String id;
  final String title;
  final DateTime dateTime;

  BookingModel({
    required this.id,
    required this.title,
    required this.dateTime,
  });

  // ពិនិត្យមើលថា Booking នេះផុតកំណត់ (Expired) ហើយឬនៅ
  bool get isExpired => DateTime.now().isAfter(dateTime);
}