class Address {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String addressLine;
  final String city;
  final String state;
  final String pincode;
  final String? cityId;
  final String? stateId;
  final String? countryId;
  final bool isDefault;
  final double? latitude;
  final double? longitude;

  Address({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    required this.addressLine,
    required this.city,
    required this.state,
    required this.pincode,
    this.cityId,
    this.stateId,
    this.countryId,
    this.isDefault = false,
    this.latitude,
    this.longitude,
  });

  String get fullAddress => '$addressLine, $city, $state - $pincode';

  factory Address.fromJson(Map<String, dynamic> json) {
    double? parseCoord(dynamic v) {
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v);
      return null;
    }

    String? strId(dynamic v) => v == null ? null : v.toString();

    return Address(
      id: json['id']?.toString() ?? json['address_id']?.toString() ?? '',
      name: json['name'] as String? ?? json['full_name'] as String? ?? '',
      phone: json['phone'] as String? ?? json['mobile'] as String? ?? '',
      email: json['email'] as String? ?? '',
      addressLine: json['address_line'] as String? ?? json['address'] as String? ?? json['addressLine'] as String? ?? '',
      city: json['city'] as String? ?? json['city_name'] as String? ?? '',
      state: json['state'] as String? ?? json['state_name'] as String? ?? '',
      pincode: json['pincode'] as String? ?? json['pin_code'] as String? ?? json['zip'] as String? ?? '',
      cityId: strId(json['city_id']),
      stateId: strId(json['state_id']),
      countryId: strId(json['country_id']),
      isDefault: json['is_default'] == 1 || json['is_default'] == true || json['is_default'] == '1',
      latitude: parseCoord(json['latitude']),
      longitude: parseCoord(json['longitude']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'full_name': name,
      'phone': phone,
      'mobile': phone,
      'email': email,
      'address': addressLine,
      'address_line': addressLine,
      'city': city,
      if (cityId != null) 'city_id': cityId,
      'state': state,
      if (stateId != null) 'state_id': stateId,
      if (countryId != null) 'country_id': countryId,
      'zip': pincode,
      'pincode': pincode,
      'pin_code': pincode,
      'is_default': isDefault ? 1 : 0,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };
  }
}
