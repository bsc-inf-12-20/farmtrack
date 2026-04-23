class DistrictOfficer {
  final String name, district, role;
  const DistrictOfficer({required this.name, required this.district, required this.role});
  static DistrictOfficer mock() =>
      const DistrictOfficer(name: 'Sarah Banda', district: 'Zomba', role: 'District Agriculture Officer');
}

class VillageProgress {
  final String name, ta;
  final int registered, target;
  final double distributed;
  const VillageProgress({required this.name, required this.ta, required this.registered,
      required this.target, required this.distributed});
  double get regPct => registered / target;

  static List<VillageProgress> mock() => [
    const VillageProgress(name: 'Chikwawa',  ta: 'TA Mkumbira', registered: 340, target: 400, distributed: .88),
    const VillageProgress(name: 'Namadzi',   ta: 'TA Malemia',  registered: 210, target: 280, distributed: .72),
    const VillageProgress(name: 'Domasi',    ta: 'TA Chikowi',  registered: 180, target: 200, distributed: .91),
    const VillageProgress(name: 'Likangala', ta: 'TA Mposa',    registered: 95,  target: 150, distributed: .63),
    const VillageProgress(name: 'Thondwe',   ta: 'TA Malemia',  registered: 270, target: 300, distributed: .80),
  ];
}

class DistrictFarmer {
  final String id, name, village, nid, status;
  const DistrictFarmer({required this.id, required this.name, required this.village,
      required this.nid, required this.status});

  static List<DistrictFarmer> mock() => [
    const DistrictFarmer(id: 'FT-204812', name: 'Agnes Phiri',    village: 'Chikwawa',  nid: '49203821', status: 'verified'),
    const DistrictFarmer(id: 'FT-204813', name: 'Blessings Njau', village: 'Namadzi',   nid: '50112938', status: 'verified'),
    const DistrictFarmer(id: 'FT-204814', name: 'Clara Mwale',    village: 'Domasi',    nid: '47209183', status: 'pending'),
    const DistrictFarmer(id: 'FT-204815', name: 'Daniel Phiri',   village: 'Likangala', nid: '—',        status: 'flagged'),
    const DistrictFarmer(id: 'FT-204816', name: 'Esther Banda',   village: 'Thondwe',   nid: '52018374', status: 'verified'),
    const DistrictFarmer(id: 'FT-204817', name: 'Frank Tembo',    village: 'Chikwawa',  nid: '38201745', status: 'verified'),
  ];
}

class DistrictAlert {
  final String? id;
  final String title, description, priority, village;
  const DistrictAlert({this.id, required this.title, required this.description,
      required this.priority, required this.village});

  static List<DistrictAlert> mock() => [
    const DistrictAlert(title: 'Duplicate NID',      description: 'Same NID on 2 registrations',       priority: 'high',   village: 'Likangala'),
    const DistrictAlert(title: 'Low Stock',          description: 'Urea below 20% at Zomba WH',        priority: 'medium', village: 'Zomba WH'),
    const DistrictAlert(title: 'Unverified Farmers', description: '14 farmers pending NID check',      priority: 'low',    village: 'Namadzi'),
  ];
}
