import 'api_service.dart';

class TicketService {
  final ApiService _api = ApiService();

  Future<List<Map<String, dynamic>>> getTickets(String userId) async {
    final response = await _api.get('/ticket-list', queryParams: {'user_id': userId});
    final List<dynamic> data = response['data'] as List<dynamic>? ?? response['tickets'] as List<dynamic>? ?? [];
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createTicket(Map<String, dynamic> data) async {
    final response = await _api.post('/create-ticket', body: data);
    return response;
  }

  Future<Map<String, dynamic>> getTicketDetail(String userId, String ticketId) async {
    final response = await _api.get('/ticket-detail', queryParams: {'user_id': userId, 'ticket_id': ticketId});
    return response;
  }

  Future<Map<String, dynamic>> replyTicket(Map<String, dynamic> data) async {
    final response = await _api.post('/reply-ticket', body: data);
    return response;
  }
}
