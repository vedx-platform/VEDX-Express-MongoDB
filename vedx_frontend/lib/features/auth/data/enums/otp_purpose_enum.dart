/// Strongly typed enum for OTP Purposes matching backend OtpPurpose enum.
enum OtpPurpose {
  register('REGISTER'),
  login('LOGIN'),
  forgotPassword('FORGOT_PASSWORD'),
  changePhone('CHANGE_PHONE'),
  changeEmail('CHANGE_EMAIL'),
  changeAadhaar('CHANGE_AADHAAR'),
  contactVerification('CONTACT_VERIFICATION');

  final String value;
  const OtpPurpose(this.value);

  static OtpPurpose fromString(String val) {
    return OtpPurpose.values.firstWhere(
      (e) => e.value.toUpperCase() == val.toUpperCase(),
      orElse: () => OtpPurpose.contactVerification,
    );
  }
}
