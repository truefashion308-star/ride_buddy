// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Ride Buddy';

  @override
  String get login => 'Login';

  @override
  String get signup => 'Sign Up';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get name => 'Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get dateOfBirth => 'Date of Birth';

  @override
  String get gender => 'Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get other => 'Other';

  @override
  String get update => 'Update';

  @override
  String get cancel => 'Cancel';

  @override
  String get profile => 'Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get fuelPrice => 'Fuel Price';

  @override
  String get currency => 'Currency';

  @override
  String get language => 'Language';

  @override
  String get notification => 'Notification';

  @override
  String get english => 'English';

  @override
  String get sinhala => 'සිංහල';

  @override
  String get tamil => 'தமிழ்';

  @override
  String languageUpdated(Object language) {
    return 'Language updated: $language';
  }

  @override
  String fuelPriceUpdated(Object price) {
    return 'Fuel price updated: $price';
  }

  @override
  String get profileUpdated => 'Profile updated successfully!';

  @override
  String get errorUpdatingProfile => 'Error updating profile';

  @override
  String get unexpectedError => 'Unexpected error occurred';

  @override
  String get loggedInSuccessfully => 'Logged in successfully';

  @override
  String get loggedInWithGoogle => 'Logged in successfully with Google';

  @override
  String get googleSignInCancelled => 'Google sign-in cancelled';

  @override
  String get failedToGetAuthTokens => 'Failed to get authentication tokens';

  @override
  String get enterFuelPrice => 'Enter Fuel Price (LKR)';

  @override
  String get hello => 'Hello';

  @override
  String currentVehicle(Object vehicle) {
    return 'Current Vehicle : $vehicle';
  }

  @override
  String get carbonEmissionMessage =>
      'you saved 20% in carbon emissions this week with eco-friendly drive friendly. Every little bit helps.';

  @override
  String get selectVehicle => 'Select Vehicle';

  @override
  String get addVehicle => 'Add Vehicle';

  @override
  String get vehicleNumber => 'Vehicle Number';

  @override
  String get modelType => 'Model Type';

  @override
  String get tankCapacity => 'Tank Capacity';

  @override
  String get mileage => 'Mileage';

  @override
  String get ownerName => 'Owner Name';

  @override
  String get mobileNumber => 'Mobile Number';

  @override
  String get sendVerificationCode => 'Send Verification Code';

  @override
  String get general => 'General';

  @override
  String get home => 'Home';

  @override
  String get petrolStation => '⛽ Petrol Station';

  @override
  String get media => 'Media';

  @override
  String get stats => 'Stats';

  @override
  String get logoutConfirm => 'Logout Confirm';

  @override
  String get help => 'Help';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get fuelPricePage => 'Fuel Price';

  @override
  String get languagePage => 'Language';

  @override
  String get feedback => 'Feedback';

  @override
  String get reminder => 'Reminder';

  @override
  String get serviceData => 'Service Data';

  @override
  String get petrolStationPage => 'Nearby Petrol Station';

  @override
  String get tripCostCalculator => 'Trip Cost Calculator';

  @override
  String get mediaPage => 'Media';

  @override
  String get mediaAdd => 'Add Media';

  @override
  String get photoUpload => 'Photo Upload';

  @override
  String get videoUpload => 'Video Upload';

  @override
  String get postUpload => 'Post Upload';

  @override
  String get successUpload => 'Success Upload';

  @override
  String get statsPage => 'Stats';

  @override
  String get exportData => 'Export Data';

  @override
  String get share => 'Share';

  @override
  String get keepMeLoggedIn => 'Keep me logged in';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get addNewVehicle => 'Add New Vehicle';

  @override
  String get petrol => 'Petrol';

  @override
  String get diesel => 'Diesel';

  @override
  String get dontReceiveCode => 'Don\'t receive it\'s code. Resend';

  @override
  String get rideBuddy => 'Ride Buddy';

  @override
  String get availableFuelTank => 'Available Fuel Tank';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get confirm => 'Confirm';

  @override
  String get resendCode => 'Resend Code';

  @override
  String get dateOfBirthWithPicker => 'Date of Birth (Year/Month/Day)';

  @override
  String get suggestNewStation => 'Suggest New Station';

  @override
  String get stationName => 'Station Name';

  @override
  String get stationNameHint => 'e.g., ABC Petrol Station';

  @override
  String get phoneNumberHint => 'e.g., +94 11 123 4567';

  @override
  String get type => 'Type';

  @override
  String get serviceCenter => '🔧 Service Center';

  @override
  String get submit => 'Submit';

  @override
  String get searchStations => 'Search Stations';

  @override
  String get searchHint => 'Search for petrol stations or service centers...';

  @override
  String get nearbyStations => 'Nearby Stations';

  @override
  String get noStationsFound => 'No stations found';

  @override
  String get gettingLocation => 'Getting your location...';

  @override
  String get locationPermissionDenied => 'Location permission denied';

  @override
  String get locationServicesDisabled => 'Location services are disabled';

  @override
  String get enableLocationServices => 'Please enable location services';

  @override
  String get searchResults => 'Search Results';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error';

  @override
  String get retry => 'Retry';

  @override
  String get noServiceStationsFound => 'No service stations found nearby';

  @override
  String get locationYourCurrentPosition => 'Location (Your Current Position)';

  @override
  String get latitude => 'Lat:';

  @override
  String get longitude => 'Lng:';

  @override
  String get pleaseFillAllFields => '❌ Please fill all fields';

  @override
  String get suggestionSubmitted =>
      '✅ Thank you! Your suggestion has been submitted for admin review.';

  @override
  String errorSubmitting(Object error) {
    return '❌ Error: $error';
  }

  @override
  String get unableToAccessLocation => 'Unable to access location';

  @override
  String get loadingStations => 'Loading stations...';

  @override
  String get nearbyPetrolStations => 'Nearby Petrol Stations';

  @override
  String get seeAll => 'See all';

  @override
  String get nearbyServiceStations => 'Nearby Service Stations';

  @override
  String get tripCostCalculate => 'Trip Cost Calculate';

  @override
  String get calculateTripCost => 'Calculate Trip Cost';

  @override
  String get suggestStation => 'Suggest Station';
}
