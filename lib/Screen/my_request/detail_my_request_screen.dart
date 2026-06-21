import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../helper/custom/app_app_bar.dart';
import '../../helper/lang/dictionary_map.dart';
import '../request/model/blood_request_model.dart';
import 'detail_my_request_controller.dart';
import 'widgets/approved_donors_section.dart';
import 'widgets/detail_request_info_section.dart';

class DetailMyRequestScreen extends StatelessWidget {
  const DetailMyRequestScreen({super.key, required this.request});

  final BloodRequestModel request;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DetailMyRequestController>(
      init: DetailMyRequestController(initialRequest: request),
      builder: (controller) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F6F7),
          appBar: AppAppBar(
            title: 'Request details'.lang,
            subtitle: 'My requests subtitle'.lang,
            centerTitle: true,
            foregroundColor: Colors.black,
            onBack: Get.back,
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              DetailRequestInfoSection(controller: controller),
              const SizedBox(height: 22),
              ApprovedDonorsSection(controller: controller),
            ],
          ),
        );
      },
    );
  }
}
