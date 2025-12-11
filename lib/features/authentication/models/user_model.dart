class UserModel {
  String firstName;
  String lastName;
  String email;
  String phone;
  String country;
  String city;
  String? imageBase64; // We will save the image as a string

  UserModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.country,
    required this.city,
    this.imageBase64,
  });

  // Convert to JSON (for saving)
  Map<String, dynamic> toJson() => {
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'phone': phone,
    'country': country,
    'city': city,
    'imageBase64': imageBase64,
  };

  // Create from JSON (for loading)
  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    firstName: json['firstName'],
    lastName: json['lastName'],
    email: json['email'],
    phone: json['phone'],
    country: json['country'],
    city: json['city'],
    imageBase64: json['imageBase64'],
  );
}