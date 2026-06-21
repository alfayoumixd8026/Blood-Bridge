import 'package:get/get.dart';

import '../../my_request/detail_my_request_screen.dart';
import 'model/requester_history_item.dart';
import 'profile_history_repo.dart';

class RequestHistoryController extends GetxController {
  final ProfileHistoryRepo _historyRepo = ProfileHistoryRepo();

  List<RequesterHistoryItem> items = [];
  bool isLoading = true;

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    isLoading = true;
    update();

    final user = await _historyRepo.getCurrentUser();
    items = user == null
        ? const []
        : await _historyRepo.getRequesterHistory(user.uid);

    isLoading = false;
    update();
  }

  Future<void> openItem(RequesterHistoryItem item) async {
    await Get.to(() => DetailMyRequestScreen(request: item.request));
  }

  String formatDate(DateTime? date) {
    if (date == null) return '-';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}
