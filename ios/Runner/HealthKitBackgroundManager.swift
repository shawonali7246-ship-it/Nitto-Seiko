import Foundation
import HealthKit

final class HealthKitBackgroundManager {
  static let shared = HealthKitBackgroundManager()
  private let healthStore = HKHealthStore()

  private init() {}

  func registerBackgroundDelivery() {
    guard HKHealthStore.isHealthDataAvailable() else { return }
    guard let stepsType = HKObjectType.quantityType(forIdentifier: .stepCount) else { return }

    // Enable push-style updates
    healthStore.enableBackgroundDelivery(for: stepsType, frequency: .immediate) { success, error in
      print("Enable background delivery: \(success), error: \(String(describing: error))")
    }

    let query = HKObserverQuery(sampleType: stepsType, predicate: nil) { _, completion, error in
      if error == nil {
        NotificationCenter.default.post(
          name: Notification.Name("StepsDataChanged"),
          object: nil
        )
      }
      completion()
    }

    healthStore.execute(query)
  }
}
