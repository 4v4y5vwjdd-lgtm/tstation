import '../enums/applicant_type.dart';
import '../enums/service_type.dart';

class FilterOptions{
  final ServiceType? serviceType;
  final ApplicantType? applicantType;

  FilterOptions({this.serviceType, this.applicantType});

  FilterOptions copyWith({ServiceType? serviceType, ApplicantType? applicantType}) {
    return FilterOptions(
      serviceType: serviceType ?? this.serviceType,
      applicantType: applicantType ?? this.applicantType
    );
  }
}