import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../services/supabase_service.dart';

class ReviewSection extends StatefulWidget {
  final String restaurantId;
  const ReviewSection({super.key, required this.restaurantId});

  @override
  State<ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<ReviewSection> {
  late Future<List<ReviewModel>> _reviewsFuture;
  final TextEditingController _commentController = TextEditingController();
  double _rating = 5.0;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  void _loadReviews() {
    setState(() {
      _reviewsFuture = apiService.getReviews(widget.restaurantId);
    });
  }

  void _showAddReviewDialog() {
    _commentController.clear();
    _rating = 5.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 16, right: 16),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Đánh giá của bạn', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < _rating ? Icons.star : Icons.star_border,
                            color: Colors.orange,
                            size: 36,
                          ),
                          onPressed: () {
                            setModalState(() {
                              _rating = index + 1.0;
                            });
                          },
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _commentController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Chia sẻ trải nghiệm của bạn (tùy chọn)...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFA34D37),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          Navigator.pop(context);
                          final success = await apiService.addReview(
                            restaurantId: widget.restaurantId,
                            rating: _rating,
                            comment: _commentController.text.trim(),
                          );
                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã gửi đánh giá thành công!')));
                            _loadReviews();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không thể gửi đánh giá, vui lòng đăng nhập.')));
                          }
                        },
                        child: const Text('Gửi đánh giá', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Đánh giá & Bình luận', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: _showAddReviewDialog,
              child: const Text('Viết đánh giá', style: TextStyle(color: Color(0xFFA34D37), fontWeight: FontWeight.bold)),
            )
          ],
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<ReviewModel>>(
          future: _reviewsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Color(0xFFA34D37)));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Chưa có đánh giá nào. Hãy là người đầu tiên!', style: TextStyle(color: Colors.grey)),
                ),
              );
            }

            final reviews = snapshot.data!;
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: reviews.length,
              separatorBuilder: (context, index) => const Divider(height: 24),
              itemBuilder: (context, index) {
                final rv = reviews[index];
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.grey[200],
                      backgroundImage: rv.userAvatar != null && rv.userAvatar!.isNotEmpty ? NetworkImage(rv.userAvatar!) : null,
                      child: (rv.userAvatar == null || rv.userAvatar!.isEmpty) ? const Icon(Icons.person, color: Colors.grey) : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(rv.userName ?? 'Khách viếng thăm', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              Row(
                                children: [
                                  const Icon(Icons.star, color: Colors.orange, size: 14),
                                  const SizedBox(width: 4),
                                  Text(rv.rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                ],
                              )
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "${rv.createdAt.day}/${rv.createdAt.month}/${rv.createdAt.year}",
                            style: const TextStyle(color: Colors.grey, fontSize: 10),
                          ),
                          if (rv.comment.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(rv.comment, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                            )
                        ],
                      ),
                    )
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }
}
