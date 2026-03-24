import 'package:flutter/material.dart';

class ManageTablesScreen extends StatelessWidget {
  const ManageTablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text(
          'Quản lý Sơ đồ bàn',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFF9F9F9),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(color: const Color(0xFFD32F2F), borderRadius: BorderRadius.circular(8)),
            child: IconButton(
              icon: const Icon(Icons.add, color: Colors.white, size: 20),
              onPressed: () {},
            ),
          )
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip('Tất cả', true, Icons.grid_view),
                _buildFilterChip('VIP', false, Icons.star),
                _buildFilterChip('Ngoài trời', false, Icons.wb_sunny_outlined),
                _buildFilterChip('Tiêu chuẩn', false, Icons.event_seat_outlined),
              ],
            ),
          ),
          // Status counts
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Expanded(child: _buildStatusColumn('TRỐNG', '12', Colors.green)),
                Container(width: 1, height: 40, color: Colors.grey[300]),
                Expanded(child: _buildStatusColumn('ĐANG NGỒI', '08', Colors.red)),
                Container(width: 1, height: 40, color: Colors.grey[300]),
                Expanded(child: _buildStatusColumn('ĐẶT TRƯỚC', '03', Colors.orange)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Grid
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.all(16),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.85,
              children: [
                _buildTableCard(
                  number: '01',
                  name: 'Bàn 01',
                  details: '4 chỗ • Standard',
                  status: TableStatus.empty,
                ),
                _buildTableCard(
                  number: '02',
                  name: 'Bàn 02',
                  details: '2 chỗ • VIP',
                  status: TableStatus.occupied,
                  timeLabel: '45 phút',
                  amountLabel: '1.250k',
                ),
                _buildTableCard(
                  number: '03',
                  name: 'Bàn 03',
                  details: '6 chỗ • Ngoài trời',
                  status: TableStatus.reserved,
                  reservedLabel: '19:30\nAnh Hoàng (+84...)',
                ),
                _buildTableCard(
                  number: '04',
                  name: 'Bàn 04',
                  details: '4 chỗ • Standard',
                  status: TableStatus.occupied,
                  timeLabel: '12 phút',
                  amountLabel: '480k',
                ),
                _buildTableCard(
                  number: '05',
                  name: 'Bàn 05',
                  details: '2 chỗ • Standard',
                  status: TableStatus.empty,
                ),
                _buildTableCard(
                  number: '06',
                  name: 'Bàn 06',
                  details: '8 chỗ • VIP',
                  status: TableStatus.empty,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFD32F2F) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isSelected ? const Color(0xFFD32F2F) : Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[600],
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusColumn(String title, String count, Color color) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(count, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _buildTableCard({
    required String number,
    required String name,
    required String details,
    required TableStatus status,
    String? timeLabel,
    String? amountLabel,
    String? reservedLabel,
  }) {
    Color statusColor;
    String statusText;
    switch (status) {
      case TableStatus.empty:
        statusColor = Colors.green;
        statusText = 'TRỐNG';
        break;
      case TableStatus.occupied:
        statusColor = Colors.red;
        statusText = 'ĐANG NGỒI';
        break;
      case TableStatus.reserved:
        statusColor = Colors.orange;
        statusText = 'ĐẶT TRƯỚC';
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: status == TableStatus.occupied ? Colors.red[300]! : Colors.grey[200]!, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      number,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[300],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    )
                  ],
                ),
                const Spacer(),
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(details, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                const SizedBox(height: 12),
                _buildTableFooter(status, statusColor, timeLabel, amountLabel, reservedLabel),
              ],
            ),
          ),
          if (status == TableStatus.occupied)
            Positioned(
              right: -5,
              bottom: 15,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFFD32F2F),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.shopping_cart, color: Colors.white, size: 16),
              )
            )
        ],
      ),
    );
  }

  Widget _buildTableFooter(TableStatus status, Color statusColor, String? timeLabel, String? amountLabel, String? reservedLabel) {
    if (status == TableStatus.empty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: Text('SẴN SÀNG PHỤC VỤ', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
        ),
      );
    } else if (status == TableStatus.occupied) {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(timeLabel ?? '', style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
              Text(amountLabel ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: 0.6,
            backgroundColor: Colors.red[100],
            valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
          )
        ],
      );
    } else if (status == TableStatus.reserved) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Colors.orange[50],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(reservedLabel?.split('\n')[0] ?? '', style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
            Text(reservedLabel?.split('\n')[1] ?? '', style: const TextStyle(color: Colors.orange, fontSize: 10)),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

enum TableStatus { empty, occupied, reserved }
