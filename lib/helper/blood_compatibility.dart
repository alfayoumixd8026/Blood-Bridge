import '../../Screen/auth/model/user_model.dart';

class BloodCompatibility {
  BloodCompatibility._();

  /// Recipient blood type -> donor blood types that can donate to them.
  static const Map<String, List<String>> _recipientMap = {
    'O-': ['O-'],
    'O+': ['O-', 'O+'],
    'A-': ['O-', 'A-'],
    'A+': ['O-', 'O+', 'A-', 'A+'],
    'B-': ['O-', 'B-'],
    'B+': ['O-', 'O+', 'B-', 'B+'],
    'AB-': ['O-', 'A-', 'B-', 'AB-'],
    'AB+': ['O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB-', 'AB+'],
  };

  static bool canDonate({
    required String donorBloodType,
    required String neededBloodType,
  }) {
    final compatibleDonors = _recipientMap[neededBloodType];
    if (compatibleDonors == null) return false;
    return compatibleDonors.contains(donorBloodType);
  }

  static bool canReceiveFrom({
    required String recipientBloodType,
    required String donorBloodType,
  }) {
    return canDonate(
      donorBloodType: donorBloodType,
      neededBloodType: recipientBloodType,
    );
  }

  static List<String> compatibleDonorTypes(String recipientBloodType) {
    final types = _recipientMap[recipientBloodType];
    if (types == null) return [];
    return types.where(UserModel.bloodTypes.contains).toList();
  }

  static List<String> compatibleRequestTypes(String donorBloodType) {
    return UserModel.bloodTypes
        .where(
          (neededType) => canDonate(
            donorBloodType: donorBloodType,
            neededBloodType: neededType,
          ),
        )
        .toList();
  }

  static bool isUniversalRecipient(String recipientBloodType) {
    return compatibleDonorTypes(recipientBloodType).length ==
        UserModel.bloodTypes.length;
  }
}
