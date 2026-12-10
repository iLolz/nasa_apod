import '../../core/utils/formatters.dart';
import '../models/pagination_model.dart';

String imagesCacheKey(PaginationModel pagination) {
  final startDate = Formatters.toYMD(pagination.startDate);
  final endDate = Formatters.toYMD(pagination.endDate);

  return '${startDate}_${endDate}_${pagination.thumbs}.json';
}
