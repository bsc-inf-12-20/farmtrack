class Farmer {
  final String id;
  final String name;
  final String district;
  final String village;
  final String phone;
  final String status; // verified | pending | flagged
  final double farmSizeHa;
  final String season;

  const Farmer({
    required this.id,
    required this.name,
    required this.district,
    required this.village,
    required this.phone,
    required this.status,
    required this.farmSizeHa,
    required this.season,
  });

  // Mock data — replace with real API call
  static Farmer mock() => const Farmer(
    id: 'FT-204812',
    name: 'Agnes Phiri',
    district: 'Zomba',
    village: 'Chikwawa',
    phone: '+265 999 123 456',
    status: 'verified',
    farmSizeHa: 1.5,
    season: '2024/25',
  );
}

class Coupon {
  final String code;
  final String inputType;  // e.g. Urea Fertilizer
  final String quantity;
  final String dealer;
  final String dealerLocation;
  final bool redeemed;
  final String? redeemedDate;

  const Coupon({
    required this.code,
    required this.inputType,
    required this.quantity,
    required this.dealer,
    required this.dealerLocation,
    required this.redeemed,
    this.redeemedDate,
  });

  static List<Coupon> mockList() => [
    const Coupon(
      code: 'FT-C9812',
      inputType: 'Urea Fertilizer',
      quantity: '50 kg',
      dealer: 'Zomba Agro Supplies',
      dealerLocation: 'Zomba Market, Shop 4',
      redeemed: false,
    ),
    const Coupon(
      code: 'FT-C9813',
      inputType: 'Maize Seed',
      quantity: '5 kg pack',
      dealer: 'Zomba Agro Supplies',
      dealerLocation: 'Zomba Market, Shop 4',
      redeemed: true,
      redeemedDate: 'Mar 10, 2025',
    ),
    const Coupon(
      code: 'FT-C9814',
      inputType: 'CAN Fertilizer',
      quantity: '50 kg',
      dealer: 'Chikwawa Inputs Ltd',
      dealerLocation: 'Chikwawa Boma',
      redeemed: false,
    ),
  ];
}

class Dealer {
  final String name;
  final String location;
  final String district;
  final String phone;
  final double distanceKm;

  const Dealer({
    required this.name,
    required this.location,
    required this.district,
    required this.phone,
    required this.distanceKm,
  });

  static List<Dealer> mockList() => [
    const Dealer(name: 'Zomba Agro Supplies', location: 'Zomba Market, Shop 4', district: 'Zomba', phone: '+265 888 001 234', distanceKm: 2.1),
    const Dealer(name: 'Chikwawa Inputs Ltd', location: 'Chikwawa Boma', district: 'Chikwawa', phone: '+265 888 005 678', distanceKm: 8.4),
    const Dealer(name: 'Southern Agro Centre', location: 'Blantyre Road', district: 'Zomba', phone: '+265 888 009 012', distanceKm: 12.0),
  ];
}
