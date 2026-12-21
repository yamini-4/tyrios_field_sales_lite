class MockSeedData {
  const MockSeedData._();

  static const String rep1Email = 'rep1@tyrios.test';
  static const String rep2Email = 'rep2@tyrios.test';
  static const String managerEmail = 'manager@tyrios.test';

  /// Generates 35 realistic Karnataka retail leads:
  /// - 22 assigned to rep1@tyrios.test (demonstrates 20-per-page pagination for Rep 1)
  /// - 13 assigned to rep2@tyrios.test
  /// - All 35 visible to manager@tyrios.test
  static List<Map<String, dynamic>> buildInitialLeads({DateTime? baseTime}) {
    final now = (baseTime ?? DateTime.now()).toUtc();

    const entries = <(String, String, String, String, String)>[
      // 22 leads for rep1@tyrios.test
      ('Ramesh Gowda', 'Sri Krishna Provision Store, Indiranagar', '+91 9845011201', 'new', rep1Email),
      ('Kavitha Hegde', 'Malnad Coffee & Spices, Chikmagalur', '+91 9845011202', 'contacted', rep1Email),
      ('Suresh Patil', 'Hubballi Cotton & Textiles Mart', '+91 9845011203', 'qualified', rep1Email),
      ('Anitha Rao', 'Cauvery Super Bazaar, Mysuru', '+91 9845011204', 'won', rep1Email),
      ('Mahesh Shetty', 'Coastal Agro Traders, Mangaluru', '+91 9845011205', 'contacted', rep1Email),
      ('Deepa Kulkarni', 'Belagavi Hardware & Tools', '+91 9845011206', 'new', rep1Email),
      ('Prakash Naik', 'Karwar Marine Supplies', '+91 9845011207', 'qualified', rep1Email),
      ('Savitha Murthy', 'Jayanagar Organic Grocers, Bengaluru', '+91 9845011208', 'new', rep1Email),
      ('Harish Bhat', 'Udupi Kitchen Essentials', '+91 9845011209', 'contacted', rep1Email),
      ('Nandini Urs', 'Chamundi Retail Mart, Mysuru', '+91 9845011210', 'lost', rep1Email),
      ('Vinayak Joshi', 'Dharwad Stationery & Books', '+91 9845011211', 'qualified', rep1Email),
      ('Lakshmi Narayan', 'Tumakuru Grain Merchants', '+91 9845011212', 'new', rep1Email),
      ('Girish Shenoy', 'Manipal Campus Departmental', '+91 9845011213', 'contacted', rep1Email),
      ('Rekha Deshpande', 'Vijayapura Dry Fruits House', '+91 9845011214', 'qualified', rep1Email),
      ('Naveen Kumar', 'Whitefield Daily Needs, Bengaluru', '+91 9845011215', 'new', rep1Email),
      ('Shruthi Acharya', 'Kundapura Coir & Home Store', '+91 9845011216', 'contacted', rep1Email),
      ('Basavaraj Angadi', 'Davanagere Agro Retail', '+91 9845011217', 'qualified', rep1Email),
      ('Meena Pai', 'Malleshwaram Silk & General, Bengaluru', '+91 9845011218', 'won', rep1Email),
      ('Chetan Raj', 'Mandya Cane & Jaggery Traders', '+91 9845011219', 'new', rep1Email),
      ('Poornima Kamath', 'Puttur Areca & Farm Supplies', '+91 9845011220', 'contacted', rep1Email),
      ('Santosh Reddy', 'Ballari Steel & Retail Depot', '+91 9845011221', 'new', rep1Email),
      ('Divya Shankar', 'Hassan Dairy & Bakery Mart', '+91 9845011222', 'qualified', rep1Email),

      // 13 leads for rep2@tyrios.test
      ('Arun Kulkarni', 'Shivamogga Timber & Hardware', '+91 9900211301', 'new', rep2Email),
      ('Soumya Nadig', 'Sringeri Herbal & General Store', '+91 9900211302', 'contacted', rep2Email),
      ('Mohan Das', 'Koramangala Electronics Plaza, Bengaluru', '+91 9900211303', 'qualified', rep2Email),
      ('Vidya Prabhu', 'Surathkal Coastal Supermarket', '+91 9900211304', 'won', rep2Email),
      ('Kiran Hebbar', 'Sirsi Spice Cooperative Retail', '+91 9900211305', 'contacted', rep2Email),
      ('Pallavi Gouda', 'Raichur Cotton & Seed Store', '+91 9900211306', 'new', rep2Email),
      ('Yogeshwaraiah', 'Chitradurga Fort Provision Mart', '+91 9900211307', 'qualified', rep2Email),
      ('Bharathi Kini', 'Bantwal Wholesale Grocers', '+91 9900211308', 'lost', rep2Email),
      ('Raghavendra Rao', 'Hospet Heritage Retail', '+91 9900211309', 'contacted', rep2Email),
      ('Suma Hiremath', 'Gadag Handloom & General', '+91 9900211310', 'new', rep2Email),
      ('Lokesh Babu', 'Kolar Gold Mart & Provisions', '+91 9900211311', 'qualified', rep2Email),
      ('Chaitra Holla', 'Karkala Tile & Sanitary Retail', '+91 9900211312', 'contacted', rep2Email),
      ('Manjunath Swamy', 'Chikkaballapur Fresh Produce Store', '+91 9900211313', 'new', rep2Email),
    ];

    final leads = <Map<String, dynamic>>[];
    for (var i = 0; i < entries.length; i++) {
      final (name, company, phone, status, assignedTo) = entries[i];
      final idSuffix = (i + 1).toString().padLeft(12, '0');
      final updatedAt = now.subtract(Duration(minutes: i * 15));
      leads.add(<String, dynamic>{
        'id': '00000000-0000-4000-8000-$idSuffix',
        'name': name,
        'company': company,
        'phone': phone,
        'status': status,
        'assignedTo': assignedTo,
        'version': (status == 'won' || status == 'lost') ? 2 : 1,
        'updatedAt': updatedAt.toIso8601String(),
      });
    }
    return leads;
  }
}
