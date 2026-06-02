// lib/models/ride_request.dart

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'driver_preference.dart';

/// Defines the different types of ride services available.
enum RideType {
  /// A standard, on-demand ride request.
  now,
  /// A ride requested for a future date and time.
  scheduled,
  /// A ride that was previously requested but has been cancelled.
  cancelled,
}

/// A model class to hold all data related to a user's current ride request.
class RideRequest {
  RideType type;
  LatLng? pickupLocation;
  LatLng? destinationLocation;
  String? pickupAddress;
  String? destinationAddress;
  DateTime? scheduledDateTime;
  DriverPreference driverPreference; 
  
  // You would add more fields here (e.g., driver details, vehicle type, price, etc.)

  RideRequest({
    this.type = RideType.now,
    this.pickupLocation,
    this.destinationLocation,
    this.pickupAddress,
    this.destinationAddress,
    this.scheduledDateTime,
    this.driverPreference = DriverPreference.none, 
  });

  /// Checks if the minimum required information is available to book a ride.
  bool get isReadyToBook {
    // A ride is ready to book if both pickup AND destination locations are set.
    return pickupLocation != null && destinationLocation != null;
  }

  // A method to reset the request to its initial state
  void reset() {
    type = RideType.now;
    pickupLocation = null;
    destinationLocation = null;
    pickupAddress = null;
    destinationAddress = null;
    scheduledDateTime = null;
    driverPreference = DriverPreference.none; 
  }
}