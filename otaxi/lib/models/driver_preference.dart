// lib/models/driver_preference.dart

/// Defines the user's preference for the driver gender.
enum DriverPreference {
  /// No preference (default)
  none,
  /// Prefer a male driver
  male,
  /// Prefer a female driver
  female,
}

// Extension to facilitate easy conversion between the enum and a String.
extension DriverPreferenceExtension on DriverPreference {
  
  /// Converts a string value (typically from storage) back into a 
  /// DriverPreference enum.
  static DriverPreference fromString(String? preference) {
    if (preference == null) {
      return DriverPreference.none;
    }
    
    // Convert the string to lowercase and check against enum names
    switch (preference.toLowerCase()) {
      case 'male':
        return DriverPreference.male;
      case 'female':
        return DriverPreference.female;
      case 'none':
      default:
        return DriverPreference.none;
    }
  }

  /// Converts the enum value to a simple string for storage or display.
  /// This resolves the 'cannot assign enum to String' error.
  String toShortString() {
    // The built-in 'name' property is the string representation of the enum value (e.g., 'male').
    return name;
  }
}