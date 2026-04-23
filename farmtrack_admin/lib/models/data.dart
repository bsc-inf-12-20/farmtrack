// ── Farmer ──────────────────────────────────────────────────────────────────
class FarmerRecord {
  final String id, name, district, nid, status;
  const FarmerRecord({required this.id, required this.name, required this.district, required this.nid, required this.status});

  static List<FarmerRecord> mock() => [
    const FarmerRecord(id: 'FT-204812', name: 'Agnes Phiri',   district: 'Zomba',    nid: '49203821', status: 'verified'),
    const FarmerRecord(id: 'FT-204799', name: 'John Banda',    district: 'Lilongwe', nid: '38201745', status: 'verified'),
    const FarmerRecord(id: 'FT-204754', name: 'Mary Tembo',    district: 'Mzuzu',    nid: '50192038', status: 'pending'),
    const FarmerRecord(id: 'FT-204731', name: 'Peter Chirwa',  district: 'Kasungu',  nid: '—',        status: 'flagged'),
    const FarmerRecord(id: 'FT-204720', name: 'Grace Mbewe',   district: 'Salima',   nid: '41087623', status: 'verified'),
    const FarmerRecord(id: 'FT-204710', name: 'Samuel Nyirenda',district: 'Dedza',   nid: '33019284', status: 'verified'),
    const FarmerRecord(id: 'FT-204698', name: 'Esther Gondwe', district: 'Blantyre', nid: '47201938', status: 'pending'),
    const FarmerRecord(id: 'FT-204681', name: 'David Kamanga', district: 'Mangochi', nid: '52018374', status: 'verified'),
  ];
}

// ── Distribution ─────────────────────────────────────────────────────────────
class DistrictProgress {
  final String name;
  final double pct;
  final String status; // on_track | delayed | critical
  const DistrictProgress({required this.name, required this.pct, required this.status});

  static List<DistrictProgress> mock() => [
    const DistrictProgress(name: 'Lilongwe', pct: .92, status: 'on_track'),
    const DistrictProgress(name: 'Blantyre', pct: .84, status: 'on_track'),
    const DistrictProgress(name: 'Zomba',    pct: .77, status: 'on_track'),
    const DistrictProgress(name: 'Dedza',    pct: .70, status: 'on_track'),
    const DistrictProgress(name: 'Mzuzu',    pct: .61, status: 'delayed'),
    const DistrictProgress(name: 'Salima',   pct: .58, status: 'delayed'),
    const DistrictProgress(name: 'Mangochi', pct: .55, status: 'delayed'),
    const DistrictProgress(name: 'Kasungu',  pct: .43, status: 'critical'),
  ];
}

class InputTarget {
  final String name;
  final int distributed, target;
  final String unit;
  const InputTarget({required this.name, required this.distributed, required this.target, required this.unit});

  double get pct => distributed / target;

  static List<InputTarget> mock() => [
    const InputTarget(name: 'Urea Fertilizer',  distributed: 123440, target: 181500, unit: 't'),
    const InputTarget(name: 'Maize Seed Packs', distributed: 688500, target: 850000, unit: ''),
    const InputTarget(name: 'CAN Fertilizer',   distributed: 39600,  target: 90000,  unit: 't'),
    const InputTarget(name: 'Herbicide Sachets',distributed: 210000, target: 320000, unit: ''),
  ];
}

// ── Fraud ────────────────────────────────────────────────────────────────────
class FraudAlert {
  final String title, description, meta, priority, district;
  final String icon;
  const FraudAlert({required this.title, required this.description, required this.meta,
      required this.priority, required this.district, required this.icon});

  static List<FraudAlert> mock() => [
    const FraudAlert(
      title: 'Duplicate NID Detected',
      description: 'National ID used across 3 farmer registrations',
      meta: 'Today 09:14 · Auto-flagged by system',
      priority: 'high', district: 'Kasungu', icon: '⚠️',
    ),
    const FraudAlert(
      title: 'Out-of-Zone QR Scan',
      description: 'Coupon FT-C9812 scanned 140km from registered farm GPS',
      meta: 'Today 07:52 · Auto-blocked',
      priority: 'medium', district: 'Mzuzu', icon: '📍',
    ),
    const FraudAlert(
      title: 'Dealer Overstocking Claim',
      description: 'Agro-dealer MZ-0044 claimed 340% above allocated quota',
      meta: 'Yesterday 18:30 · Under review',
      priority: 'medium', district: 'Mzuzu', icon: '🏪',
    ),
    const FraudAlert(
      title: 'Ghost Farmer Registration',
      description: 'GPS coordinates match 12 different farmer registrations',
      meta: 'Yesterday 14:10 · Flagged for review',
      priority: 'high', district: 'Salima', icon: '👤',
    ),
  ];
}

// ── Audit Log ────────────────────────────────────────────────────────────────
class AuditEntry {
  final String action, user, target, timestamp, type;
  const AuditEntry({required this.action, required this.user, required this.target,
      required this.timestamp, required this.type});

  static List<AuditEntry> mock() => [
    const AuditEntry(action: 'Farmer Registered',   user: 'James Mwale',   target: 'FT-204812', timestamp: 'Today 10:32', type: 'create'),
    const AuditEntry(action: 'Coupon Issued',        user: 'Sarah Banda',   target: 'FT-C9812',  timestamp: 'Today 10:15', type: 'create'),
    const AuditEntry(action: 'Fraud Flag Resolved',  user: 'James Mwale',   target: 'Alert #31', timestamp: 'Today 09:50', type: 'update'),
    const AuditEntry(action: 'Farmer Status Updated',user: 'Grace Phiri',   target: 'FT-204731', timestamp: 'Today 09:20', type: 'update'),
    const AuditEntry(action: 'Stock Level Adjusted', user: 'Peter Chirwa',  target: 'Kasungu WH',timestamp: 'Yesterday',   type: 'update'),
    const AuditEntry(action: 'Report Exported',      user: 'James Mwale',   target: 'Q1 Report', timestamp: 'Yesterday',   type: 'export'),
  ];
}

// ── District Detail ──────────────────────────────────────────────────────────
class DistrictDetail {
  final String name, region, officer, phone;
  final int farmers, target, couponsIssued, couponsRedeemed;
  final double distributionPct;
  final String status; // on_track | delayed | critical
  const DistrictDetail({
    required this.name, required this.region, required this.officer,
    required this.phone, required this.farmers, required this.target,
    required this.couponsIssued, required this.couponsRedeemed,
    required this.distributionPct, required this.status,
  });

  double get registrationPct => farmers / target;
  double get redemptionPct => couponsRedeemed / couponsIssued;

  static List<DistrictDetail> mock() => [
    const DistrictDetail(name:'Lilongwe', region:'Central', officer:'James Phiri',   phone:'+265 888 100 001', farmers:142300, target:155000, couponsIssued:142300, couponsRedeemed:130916, distributionPct:.92, status:'on_track'),
    const DistrictDetail(name:'Blantyre', region:'Southern',officer:'Grace Mwale',   phone:'+265 888 100 002', farmers:98400,  target:117000, couponsIssued:98400,  couponsRedeemed:82656, distributionPct:.84, status:'on_track'),
    const DistrictDetail(name:'Zomba',    region:'Southern',officer:'Sarah Banda',   phone:'+265 888 100 003', farmers:74200,  target:96000,  couponsIssued:74200,  couponsRedeemed:57134, distributionPct:.77, status:'on_track'),
    const DistrictDetail(name:'Dedza',    region:'Central', officer:'Peter Tembo',   phone:'+265 888 100 004', farmers:61800,  target:88000,  couponsIssued:61800,  couponsRedeemed:43260, distributionPct:.70, status:'on_track'),
    const DistrictDetail(name:'Mzuzu',    region:'Northern',officer:'Alice Chirwa',  phone:'+265 888 100 005', farmers:55100,  target:90000,  couponsIssued:55100,  couponsRedeemed:33611, distributionPct:.61, status:'delayed'),
    const DistrictDetail(name:'Salima',   region:'Central', officer:'David Nyirenda',phone:'+265 888 100 006', farmers:48700,  target:84000,  couponsIssued:48700,  couponsRedeemed:28246, distributionPct:.58, status:'delayed'),
    const DistrictDetail(name:'Mangochi', region:'Southern',officer:'Ruth Gondwe',   phone:'+265 888 100 007', farmers:44200,  target:80000,  couponsIssued:44200,  couponsRedeemed:24310, distributionPct:.55, status:'delayed'),
    const DistrictDetail(name:'Kasungu',  region:'Central', officer:'Moses Kamanga', phone:'+265 888 100 008', farmers:32600,  target:76000,  couponsIssued:32600,  couponsRedeemed:13364, distributionPct:.43, status:'critical'),
  ];
}
