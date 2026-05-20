import 'package:Archies_user/common/models/address_model.dart';
import 'package:Archies_user/common/models/api_response_model.dart';
import 'package:Archies_user/common/models/response_model.dart';
import 'package:Archies_user/features/address/domain/models/place_details_model.dart';
import 'package:Archies_user/features/address/domain/reposotories/location_repo.dart';
import 'package:Archies_user/helper/api_checker_helper.dart';
import 'package:Archies_user/localization/language_constrants.dart';
import 'package:Archies_user/main.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationProvider with ChangeNotifier {
  final SharedPreferences sharedPreferences;
  final LocationRepo locationRepo;

  LocationProvider(
      {required this.sharedPreferences, required this.locationRepo});

  bool _isLoading = false;

  Position _currentPosition = Position(
      longitude: 0,
      latitude: 0,
      timestamp: DateTime.now(),
      accuracy: 1,
      altitude: 1,
      heading: 1,
      speed: 1,
      speedAccuracy: 1,
      altitudeAccuracy: 1,
      headingAccuracy: 1);

  Position _pickPosition = Position(
      longitude: 0,
      latitude: 0,
      timestamp: DateTime.now(),
      accuracy: 1,
      altitude: 1,
      heading: 1,
      speed: 1,
      speedAccuracy: 1,
      altitudeAccuracy: 1,
      headingAccuracy: 1);

  String? _address;
  String? _pickAddress = '';
  bool _willUpdatePosition = true;
  bool _changeAddress = true;
  String? _pickedAddressLatitude;
  String? _pickedAddressLongitude;

  bool get isLoading => _isLoading;
  Position get currentPosition => _currentPosition;
  Position get pickPosition => _pickPosition;
  String? get address => _address;
  String? get pickAddress => _pickAddress;

  List<AddressModel>? _addressList;
  String? get pickedAddressLatitude => _pickedAddressLatitude;
  String? get pickedAddressLongitude => _pickedAddressLongitude;

  set setAddress(String? addressValue) => _address = addressValue;

  // ----------------------------
  // FIXED: Safe geocode parsing
  // ----------------------------
  Future<String> getAddressFromGeocode(LatLng latLng) async {
    try {
      ApiResponseModel? response =
          await locationRepo.getAddressFromGeocode(latLng);

      final data = response.response?.data;

      if (response.response?.statusCode == 200 &&
          data is Map &&
          data['status'] == 'OK' &&
          data['results'] is List &&
          data['results'].isNotEmpty) {
        return data['results'][0]['formatted_address']?.toString() ??
            getTranslated('unknown_location_found', Get.context!);
      }
    } catch (e) {
      debugPrint("Geocode parse error: $e");
    }

    return getTranslated('unknown_location_found', Get.context!);
  }

  // ----------------------------
  // No behavior change here
  // ----------------------------
  void getCurrentLocation(BuildContext context, bool fromAddress,
      {GoogleMapController? mapController}) async {
    Position position;

    _isLoading = true;
    notifyListeners();

    try {
      position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
    } catch (e) {
      position = Position(
        latitude: 0,
        longitude: 0,
        timestamp: DateTime.now(),
        accuracy: 1,
        altitude: 1,
        heading: 1,
        speed: 1,
        speedAccuracy: 1,
        altitudeAccuracy: 1,
        headingAccuracy: 1,
      );
    }

    if (fromAddress) {
      _currentPosition = position;
    } else {
      _pickPosition = position;
    }

    if (mapController != null) {
      mapController.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(
            target: LatLng(position.latitude, position.longitude), zoom: 16),
      ));
    }

    if (fromAddress) {
      _address = await getAddressFromGeocode(
          LatLng(position.latitude, position.longitude));
    }

    _isLoading = false;
    notifyListeners();
  }

  void setPickedAddressLatLon(String? lat, String? lon,
      {bool isUpdate = true}) {
    _pickedAddressLatitude = lat;
    _pickedAddressLongitude = lon;
    if (isUpdate) notifyListeners();
  }

  // ----------------------------
  // FIXED: Safe updatePosition
  // ----------------------------
  void updatePosition(CameraPosition? cameraPosition, bool fromAddress,
      String? address, bool forceNotify) async {
    if (_willUpdatePosition || forceNotify) {
      _isLoading = true;
      notifyListeners();

      try {
        if (cameraPosition == null) return;

        Position position = Position(
          latitude:
              double.parse(cameraPosition.target.latitude.toStringAsFixed(7)),
          longitude:
              double.parse(cameraPosition.target.longitude.toStringAsFixed(7)),
          timestamp: DateTime.now(),
          heading: 1,
          accuracy: 1,
          altitude: 1,
          speedAccuracy: 1,
          speed: 1,
          altitudeAccuracy: 1,
          headingAccuracy: 1,
        );

        if (fromAddress) {
          _currentPosition = position;
        } else {
          _pickPosition = position;
        }

        if (_changeAddress) {
          String addressFromGeocode = await getAddressFromGeocode(
            LatLng(position.latitude, position.longitude),
          );

          if (fromAddress) {
            _address = addressFromGeocode;
          } else {
            _pickAddress = addressFromGeocode;
          }
        } else {
          _changeAddress = true;
        }
      } catch (e) {
        debugPrint('updatePosition error ==> $e');
      }

      _isLoading = false;
      notifyListeners();
    } else {
      _willUpdatePosition = true;
    }
  }

  // ----------------------------
  // FIXED: Safe place details parsing
  // ----------------------------
  void setLocation(
    String? placeID,
    String? address,
    GoogleMapController? mapController,
  ) async {
    if (placeID == null || placeID.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      ApiResponseModel response = await locationRepo.getPlaceDetails(placeID);

      final data = response.response?.data;

      if (data == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      /// ✅ parse using REAL google structure
      final lat = (data['result']?['geometry']?['location']?['lat'] as num?)
              ?.toDouble() ??
          0;

      final lng = (data['result']?['geometry']?['location']?['lng'] as num?)
              ?.toDouble() ??
          0;

      print("📍 SELECTED PLACE LAT LNG => $lat , $lng");

      if (lat == 0 || lng == 0) {
        print("❌ Invalid lat/lng from place details");
        _isLoading = false;
        notifyListeners();
        return;
      }

      final LatLng latLng = LatLng(lat, lng);

      _pickPosition = Position(
        longitude: lng,
        latitude: lat,
        timestamp: DateTime.now(),
        accuracy: 1,
        altitude: 1,
        heading: 1,
        speed: 1,
        speedAccuracy: 1,
        altitudeAccuracy: 1,
        headingAccuracy: 1,
      );

      _pickAddress = address;
      _address = address;

      await mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: latLng, zoom: 16),
        ),
      );

      /// sync provider + marker + reverse geocode
      updatePosition(
        CameraPosition(target: latLng, zoom: 16),
        false,
        address,
        true,
      );
    } catch (e) {
      debugPrint("setLocation error: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  void setLocationData(bool isUpdate) {
    _currentPosition = _pickPosition;
    _address = _pickAddress;
    _willUpdatePosition = false;
    if (isUpdate) notifyListeners();
  }

  void setPickData() {
    _pickPosition = _currentPosition;
    _pickAddress = _address;
  }

  Future<ResponseModel?> initAddressList() async {
    ResponseModel? responseModel;
    _addressList = null;

    ApiResponseModel apiResponse = await locationRepo.getAllAddress();

    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200 &&
        apiResponse.response!.data is List) {
      _addressList = [];
      apiResponse.response!.data.forEach(
          (address) => _addressList!.add(AddressModel.fromJson(address)));

      responseModel = ResponseModel(true, 'successful');
    } else {
      _addressList = [];
      ApiCheckerHelper.checkApi(apiResponse);
    }

    notifyListeners();
    return responseModel;
  }
}
