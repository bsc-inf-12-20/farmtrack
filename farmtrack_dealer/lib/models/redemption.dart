class Redemption {
  final String couponCode, farmerName, farmerId, inputType, quantity, timestamp;
  final bool success;
  const Redemption({required this.couponCode, required this.farmerName, required this.farmerId,
      required this.inputType, required this.quantity, required this.timestamp, required this.success});

  static List<Redemption> mockHistory() => [
    const Redemption(couponCode:'FT-C9812', farmerName:'Agnes Phiri',  farmerId:'FT-204812', inputType:'Urea Fertilizer',  quantity:'50 kg', timestamp:'Today 09:14',    success:true),
    const Redemption(couponCode:'FT-C9800', farmerName:'John Banda',   farmerId:'FT-204799', inputType:'Maize Seed',       quantity:'5 kg',  timestamp:'Today 08:50',    success:true),
    const Redemption(couponCode:'FT-C9780', farmerName:'Grace Mbewe',  farmerId:'FT-204720', inputType:'CAN Fertilizer',   quantity:'50 kg', timestamp:'Yesterday 16:30',success:true),
    const Redemption(couponCode:'FT-C9770', farmerName:'Unknown',      farmerId:'—',         inputType:'—',                quantity:'—',     timestamp:'Yesterday 14:10',success:false),
  ];
}

class DealerProfile {
  final String id, name, district, location, phone;
  final int quota, used;
  const DealerProfile({required this.id, required this.name, required this.district,
      required this.location, required this.phone, required this.quota, required this.used});
  double get utilisation => used / quota;

  static DealerProfile mock() => const DealerProfile(
    id: 'MZ-0041', name: 'Zomba Agro Supplies', district: 'Zomba',
    location: 'Zomba Market, Shop 4', phone: '+265 888 001 234',
    quota: 1500, used: 1240,
  );
}
