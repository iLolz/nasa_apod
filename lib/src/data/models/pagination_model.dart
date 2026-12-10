import '../../core/utils/formatters.dart';
import '../../domain/entities/pagination.dart';

class PaginationModel {
  final DateTime startDate;
  final DateTime endDate;
  final bool thumbs;

  const PaginationModel({
    required this.startDate,
    required this.endDate,
    required this.thumbs,
  });

  factory PaginationModel.fromPagination(Pagination pagination) {
    return PaginationModel(
      startDate: pagination.startDate,
      endDate: pagination.endDate,
      thumbs: pagination.thumbs,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'start_date': Formatters.toYMD(startDate),
      'end_date': Formatters.toYMD(endDate),
      'thumbs': thumbs,
    };
  }
}
