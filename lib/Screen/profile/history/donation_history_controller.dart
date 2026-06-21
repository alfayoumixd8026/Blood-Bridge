import 'package:get/get.dart';

import '../../detail_donate/detail_donate_screen.dart';
import '../../my_request/my_request_repo.dart';
import 'model/donor_history_item.dart';
import 'profile_history_repo.dart';

class DonationHistoryController extends GetxController {
  final ProfileHistoryRepo _historyRepo = ProfileHistoryRepo();
  final MyRequestRepo _myRequestRepo = MyRequestRepo();

  List<DonorHistoryItem> items = [];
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
    items = user == null ? const [] : await _historyRepo.getDonorHistory(user.uid);

    isLoading = false;
    update();
  }

  Future<void> openItem(DonorHistoryItem item) async {
    final request = await _myRequestRepo.getRequestById(item.requestId);
    if (request == null) return;

    await Get.to(() => DetailDonateScreen(request: request));
  }

  String formatDate(DateTime? date) {
    if (date == null) return '-';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}
