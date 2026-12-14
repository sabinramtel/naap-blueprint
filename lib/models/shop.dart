/// Where a shop's business account stands (US-046). The NAAP team changes
/// it in the Firebase console after checking the PAN number.
enum ShopStatus { pending, approved, rejected }

/// A seller's shop. One per account, stored at shops/{ownerUid}, so the
/// shop id is the owner's account id and finding "my shop" is one read: O(1).
class Shop {
  final String id; // the owner's account id
  final String name;
  final String pan; // 9 digits
  final String phone;
  final String address;
  final String bio;
  final ShopStatus status;
  final bool verified; // US-051, set by the team only
  final int followers; // kept as a number on the shop, never counted on the fly
  final DateTime createdAt;

  const Shop({
    required this.id,
    required this.name,
    required this.pan,
    required this.phone,
    required this.address,
    this.bio = '',
    this.status = ShopStatus.pending,
    this.verified = false,
    this.followers = 0,
    required this.createdAt,
  });

  bool get isApproved => status == ShopStatus.approved;

  Map<String, dynamic> toJson() => {
        'name': name,
        'pan': pan,
        'phone': phone,
        'address': address,
        'bio': bio,
        'status': status.name,
        'verified': verified,
        'followers': followers,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory Shop.fromJson(String id, Map<String, dynamic> json) => Shop(
        id: id,
        name: json['name'] as String? ?? '',
        pan: json['pan'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        address: json['address'] as String? ?? '',
        bio: json['bio'] as String? ?? '',
        status: _status(json['status']),
        verified: json['verified'] == true,
        followers: (json['followers'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.fromMillisecondsSinceEpoch((json['createdAt'] as num?)?.toInt() ?? 0),
      );

  // Three values, so a linear check is O(1).
  static ShopStatus _status(Object? name) {
    for (final s in ShopStatus.values) {
      if (s.name == name) return s;
    }
    return ShopStatus.pending;
  }
}
