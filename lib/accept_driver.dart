import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'DashboardPage.dart';
import 'bonus_page.dart';
import 'bonus_page_rider.dart';
import 'login_page.dart';

class AcceptDriverPage extends StatefulWidget {
  const AcceptDriverPage({super.key});

  @override
  State<AcceptDriverPage> createState() => _AcceptDriverPageState();
}

class _AcceptDriverPageState extends State<AcceptDriverPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 260,
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),
                // Logo & Title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2952FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.admin_panel_settings, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Admin System', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('Management Portal', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                
                // Nav Items
                _SidebarItem(icon: Icons.dashboard_outlined, title: 'Dashboard', context: context),
                _SidebarItem(icon: Icons.card_giftcard, title: 'Bonuses', context: context),
                _SidebarItem(icon: Icons.card_giftcard, title: 'BonusRider', context: context),
                _SidebarItem(icon: Icons.verified_user, title: 'Accept Driver', isActive: true, context: context),
                
                const Spacer(),
                const Divider(),
                // Logout
                InkWell(
                  onTap: () {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.red),
                        SizedBox(width: 12),
                        Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Main Content Area
          Expanded(
            child: Column(
              children: [
                // Top App Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  color: Colors.white,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Bonus Configuration', style: TextStyle(color: Colors.grey)),
                      Row(
                        children: [
                          Container(
                            width: 250,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4F6F8),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (value) {
                                setState(() {
                                  _searchQuery = value.toLowerCase();
                                });
                              },
                              decoration: InputDecoration(
                                hintText: 'Search...',
                                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                                suffixIcon: _searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear, color: Colors.grey, size: 20),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {
                                            _searchQuery = "";
                                          });
                                        },
                                      )
                                    : null,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          const Icon(Icons.notifications_none, color: Colors.grey),
                        ],
                      )
                    ],
                  ),
                ),

                // Content Body
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pending Verifications',
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                        ),
                        const SizedBox(height: 30),
                        
                        // Data Table Container
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                // Table Header
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                                  child: Row(
                                    children: [
                                      Expanded(flex: 3, child: Text('DRIVER PROFILE', style: _headerStyle())),
                                      Expanded(flex: 2, child: Text('SUBMITTED', style: _headerStyle())),
                                      Expanded(flex: 2, child: Text('DOCUMENTS', style: _headerStyle())),
                                      Expanded(flex: 2, child: Text('STATUS', style: _headerStyle())),
                                      Expanded(flex: 2, child: Text('ACTIONS', style: _headerStyle(), textAlign: TextAlign.right)),
                                    ],
                                  ),
                                ),
                                const Divider(height: 1),
                                
                                // Table Rows
                                Expanded(
                                  child: StreamBuilder<QuerySnapshot>(
                                    stream: FirebaseFirestore.instance
                                        .collection('drivers')
                                        .where('approved', isEqualTo: false)
                                        .snapshots(),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState == ConnectionState.waiting) {
                                        return const Center(child: CircularProgressIndicator());
                                      }
                                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                                        return const Center(child: Text('No pending verifications', style: TextStyle(color: Colors.grey)));
                                      }

                                      final allDocs = snapshot.data!.docs;
                                      final docs = allDocs.where((doc) {
                                        final data = doc.data() as Map<String, dynamic>;
                                        final verificationStatus = data['verification']?['status'] ?? '';
                                        final topStatus = data['status'] ?? '';
                                        
                                        // Basic inclusion filter (not rejected)
                                        bool isNotRejected = verificationStatus != 'rejected' && topStatus != 'rejected';
                                        if (!isNotRejected) return false;

                                        // Search filter
                                        if (_searchQuery.isEmpty) return true;
                                        
                                        final firstName = (data['firstName'] ?? '').toString().toLowerCase();
                                        final lastName = (data['lastName'] ?? '').toString().toLowerCase();
                                        final phone = (data['phone'] ?? '').toString().toLowerCase();
                                        final fullName = '$firstName $lastName'.trim();

                                        return fullName.contains(_searchQuery) || phone.contains(_searchQuery);
                                      }).toList();

                                      if (docs.isEmpty) {
                                        return const Center(child: Text('No pending verifications', style: TextStyle(color: Colors.grey)));
                                      }

                                      return Column(
                                        children: [
                                          Expanded(
                                            child: ListView.separated(
                                              itemCount: docs.length,
                                              separatorBuilder: (context, index) => const Divider(height: 1),
                                              itemBuilder: (context, index) {
                                                final doc = docs[index];
                                                final data = doc.data() as Map<String, dynamic>;
                                                final docId = doc.id;
                                                final name = '${data['firstName'] ?? ''} ${data['lastName'] ?? ''}'.trim();
                                                final phone = data['phone'] ?? '';
                                                
                                                String date = '';
                                                if (data['createdAt'] is Timestamp) {
                                                  DateTime dt = (data['createdAt'] as Timestamp).toDate();
                                                  date = '${dt.month}/${dt.day}/${dt.year}';
                                                }
                                                
                                                return _buildDataRow(context, docId, name.isEmpty ? 'Unknown' : name, phone, date, 'assets/avatar1.png');
                                              },
                                            ),
                                          ),
                                          // Pagination Footer
                                          Padding(
                                            padding: const EdgeInsets.all(24.0),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text('SHOWING ${docs.length} PENDING APPLICANT${docs.length == 1 ? '' : 'S'}', style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                                                Row(
                                                  children: [
                                                    const Icon(Icons.chevron_left, color: Colors.grey),
                                                    const SizedBox(width: 16),
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                      decoration: BoxDecoration(color: const Color(0xFF2952FF), borderRadius: BorderRadius.circular(4)),
                                                      child: const Text('1', style: TextStyle(color: Colors.white)),
                                                    ),
                                                    const SizedBox(width: 16),
                                                    const Text('2', style: TextStyle(color: Colors.grey)),
                                                    const SizedBox(width: 16),
                                                    const Icon(Icons.chevron_right, color: Colors.grey),
                                                  ],
                                                )
                                              ],
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _headerStyle() => const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2);

  Widget _buildDocumentItem(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.description_outlined, color: Colors.grey[600], size: 20),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
            ],
          ),
          Icon(Icons.check_circle_outline, color: Colors.grey[400], size: 20),
        ],
      ),
    );
  }

  void _approveDriver(BuildContext context, String docId) async {
    try {
      await FirebaseFirestore.instance.collection('drivers').doc(docId).update({
        'approved': true,
        'status': 'approved',
        'verification.status': 'approved',
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Driver approved successfully')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error approving driver: $e')));
      }
    }
  }

  void _rejectDriver(BuildContext context, String docId) async {
    try {
      await FirebaseFirestore.instance.collection('drivers').doc(docId).update({
        'approved': false,
        'status': 'rejected',
        'verification.status': 'rejected',
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Driver rejected successfully')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error rejecting driver: $e')));
      }
    }
  }

  void _showDriverDetailsDialog(BuildContext context, String docId, String name, String phone) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          backgroundColor: Colors.white,
          child: Container(
            width: 550,
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _rejectDriver(context, docId);
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.red[50],
                            foregroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('REJECT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _approveDriver(context, docId);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2952FF),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            elevation: 0,
                          ),
                          child: const Text('APPROVE APPLICATION', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Profile Section
                        Row(
                          children: [
                            const CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.grey,
                              child: Icon(Icons.person, color: Colors.white),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
                                Text('ID: #DRV-882190-LA • $phone', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              ],
                            )
                          ],
                        ),
                        const SizedBox(height: 32),
                        
                        // Verification Documents
                        const Text('VERIFICATION DOCUMENTS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2)),
                        const SizedBox(height: 16),
                        
                        // Vehicle Insurance Box
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.grey[200]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.description_outlined, color: Colors.grey[600]),
                                      const SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text('vehicle_insurance', style: TextStyle(fontWeight: FontWeight.bold)),
                                          Text('Updated on Oct 24, 2023', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE0F9ED),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Text('Uploaded', style: TextStyle(color: Color(0xFF00C875), fontSize: 10, fontWeight: FontWeight.bold)),
                                  )
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Image Placeholder
                              Container(
                                height: 180,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [Color(0xFF386981), Color(0xFF1E3C4B)],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.home_work_outlined, color: Colors.white54, size: 48),
                                    SizedBox(height: 12),
                                    Text('INSURANCE PAPERWORK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: const [
                                  Icon(Icons.link, color: Color(0xFF2952FF), size: 16),
                                  SizedBox(width: 8),
                                  Text('view_original_source.pdf', style: TextStyle(color: Color(0xFF2952FF), fontSize: 12, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        // Other documents
                        _buildDocumentItem('driver_license_front'),
                        const SizedBox(height: 8),
                        _buildDocumentItem('medical_certificate'),
                        
                        const SizedBox(height: 32),
                        const Text('APPLICATION METADATA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2)),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('SOURCE NODE', style: TextStyle(fontSize: 10, color: Colors.grey[500], fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  const Text('Mobile App (iOS)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('ENCRYPTED HASH', style: TextStyle(fontSize: 10, color: Colors.grey[500], fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  const Text('0x8F21...A9B2', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: BorderSide(color: Colors.grey[300]!),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('REQUEST MORE INFO', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                          ),
                        )
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDataRow(BuildContext context, String docId, String name, String phone, String date, String avatarUrl) {
    return InkWell(
      onTap: () => _showDriverDetailsDialog(context, docId, name, phone),
      child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          // Profile
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.grey[300],
                  child: const Icon(Icons.person, color: Colors.white), // Replace with actual image: NetworkImage(avatarUrl)
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
                    const SizedBox(height: 4),
                    Text(phone, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          // Date
          Expanded(
            flex: 2,
            child: Text(date, style: const TextStyle(color: Color(0xFF2C3E50), fontWeight: FontWeight.w500)),
          ),
          // Documents Badge
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE0F9ED),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Color(0xFF00C875), size: 16),
                  SizedBox(width: 6),
                  Text('COMPLETED', style: TextStyle(color: Color(0xFF00C875), fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          // Status Badge
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE8EFFF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.access_time, color: Color(0xFF5D7DF3), size: 16),
                  SizedBox(width: 6),
                  Text('PENDING', style: TextStyle(color: Color(0xFF5D7DF3), fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          // Actions
          Expanded(
            flex: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: () => _approveDriver(context, docId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2952FF),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                  child: const Text('Approve', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 16),
                TextButton(
                  onPressed: () => _rejectDriver(context, docId),
                  child: const Text('Reject', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isActive;
  final BuildContext context;

  const _SidebarItem({required this.icon, required this.title, this.isActive = false, required this.context});

  @override
  Widget build(BuildContext buildContext) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8, right: 16, left: 16),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF2952FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: isActive ? Colors.white : Colors.grey[600]),
        title: Text(
          title,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey[800],
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        onTap: () {
          if (title == "Dashboard") {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
          } else if (title == "Bonuses") {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BonusPage()));
          } else if (title == "BonusRider") {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const BonusPageRider()));
          } else if (title == "Accept Driver") {
            // Already here
          }
          else if (title == "Logout") {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
          }
        },
      ),
    );
  }
}