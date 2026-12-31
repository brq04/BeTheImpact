import UserNotifications

// تعديل: تذكير يومي بالتمرين، الساعة ٩ الصبح، على الجوال.
// iOS يكرره كل يوم لحاله، حتى لو ما انفتح التطبيق.
// الإذن ينطلب مرة وحدة بعد شاشات البداية. إذا رفضت المستخدمة، ما يصير شي.
// لتغيير الوقت: غيّري `hour` و `minute`.
enum WorkoutReminder {
    private static let identifier = "daily-workout-reminder"
    private static let hour = 9
    private static let minute = 0

    /// Asks once for permission, then schedules the daily reminder.
    /// Running it again only replaces the same reminder, so there is never more than one.
    static func setUp() async {
        let center = UNUserNotificationCenter.current()
        guard (try? await center.requestAuthorization(options: [.alert, .sound])) == true else { return }

        let content = UNMutableNotificationContent()
        content.title = String(localized: "تذكير التمرين")
        content.body = String(localized: "لا تنسَ تمرينك اليوم. خطتك جاهزة.")
        content.sound = .default

        var time = DateComponents()
        time.hour = hour
        time.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)

        try? await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
    }
}
