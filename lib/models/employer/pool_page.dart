import '../common/json_read.dart';
import 'pool_professional.dart';

/// Profiles shown per pool page (web: `/ 10` in the header and footer).
const int kPoolPageSize = 10;

/// One page of pool results (`pool_dashboard_view` and the search endpoint).
class PoolPage {
  const PoolPage({required this.professionals, required this.total});

  factory PoolPage.fromJson(Map<String, dynamic> json) => PoolPage(
    professionals: readList(json['final_result'])
        .map(PoolProfessional.fromJson)
        .toList(),
    total: readInt(json, 'total_professionals'),
  );

  final List<PoolProfessional> professionals;
  final int total;

  int get pageCount => (total / kPoolPageSize).ceil();
}
