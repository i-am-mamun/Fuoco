/// Represents a saved delivery address for a user.
class AddressModel {
  const AddressModel({
    required this.id,
    required this.title,
    required this.streetAddress,
    required this.latitude,
    required this.longitude,
    required this.contactNumber,
    this.apartment,
    this.city,
    this.notes,
    this.isDefault = false,
  });

  final String id;

  /// Short label shown in the UI, e.g. `"Home"`, `"Work"`, `"Mom's Place"`.
  final String title;

  final String streetAddress;
  final double latitude;
  final double longitude;
  final String contactNumber;

  /// Optional apartment / floor / unit.
  final String? apartment;

  final String? city;

  /// Delivery instructions (gate code, landmark, etc.).
  final String? notes;

  final bool isDefault;

  // ──────────────────────────────────────────────
  // Serialisation
  // ──────────────────────────────────────────────

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Home',
      streetAddress: json['streetAddress'] as String? ??
          json['street_address'] as String? ??
          '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      contactNumber: json['contactNumber'] as String? ??
          json['contact_number'] as String? ??
          '',
      apartment: json['apartment'] as String?,
      city: json['city'] as String?,
      notes: json['notes'] as String?,
      isDefault:
          json['isDefault'] as bool? ?? json['is_default'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'streetAddress': streetAddress,
        'latitude': latitude,
        'longitude': longitude,
        'contactNumber': contactNumber,
        if (apartment != null) 'apartment': apartment,
        if (city != null) 'city': city,
        if (notes != null) 'notes': notes,
        'isDefault': isDefault,
      };

  AddressModel copyWith({
    String? id,
    String? title,
    String? streetAddress,
    double? latitude,
    double? longitude,
    String? contactNumber,
    String? apartment,
    String? city,
    String? notes,
    bool? isDefault,
  }) {
    return AddressModel(
      id: id ?? this.id,
      title: title ?? this.title,
      streetAddress: streetAddress ?? this.streetAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      contactNumber: contactNumber ?? this.contactNumber,
      apartment: apartment ?? this.apartment,
      city: city ?? this.city,
      notes: notes ?? this.notes,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AddressModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'AddressModel(id: $id, title: $title, streetAddress: $streetAddress)';
}
