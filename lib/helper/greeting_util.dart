class GreetingUtil {
  GreetingUtil._();

  static bool get isMorning => DateTime.now().hour < 12;

  static String get greetingKey => isMorning ? 'Good morning' : 'Good evening';
}
