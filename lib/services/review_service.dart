import 'api_service.dart';

class ReviewService {
  final ApiService _api = ApiService();

  Future<List<Map<String, dynamic>>> getMyReviews(String userId) async {
    final response = await _api.get('/my-reviews', queryParams: {'user_id': userId});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['reviews'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> addReview(Map<String, dynamic> data) async {
    final response = await _api.post('/add-rating-and-review', body: data);
    return response;
  }

  Future<Map<String, dynamic>> likeDislikeReview(String userId, String reviewId, String reactionType) async {
    final response = await _api.post('/like-dislike-review', body: {
      'user_id': userId,
      'review_id': reviewId,
      'reaction_type': reactionType,
    });
    return response;
  }

  Future<Map<String, dynamic>> updateReview(Map<String, dynamic> data) async {
    final response = await _api.post('/update-review', body: data);
    return response;
  }

  Future<Map<String, dynamic>> deleteReview(String userId, String reviewId) async {
    final response = await _api.post('/delete-review', body: {'user_id': userId, 'review_id': reviewId});
    return response;
  }
}
