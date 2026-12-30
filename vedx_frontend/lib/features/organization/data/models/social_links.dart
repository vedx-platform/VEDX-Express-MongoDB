import 'package:vedx_frontend/shared/utils/json_utils.dart';

class SocialLinks {
  final String? website;
  final String? facebook;
  final String? instagram;
  final String? twitter;
  final String? linkedin;
  final String? youtube;
  final String? whatsapp;
  final String? telegram;
  final String? email;
  final String? phone;
  final String? alternatePhone;
  final String? googleMaps;

  const SocialLinks({
    this.website,
    this.facebook,
    this.instagram,
    this.twitter,
    this.linkedin,
    this.youtube,
    this.whatsapp,
    this.telegram,
    this.email,
    this.phone,
    this.alternatePhone,
    this.googleMaps,
  });

  factory SocialLinks.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    return SocialLinks(
      website: m['website'],
      facebook: m['facebook'],
      instagram: m['instagram'],
      twitter: m['twitter'],
      linkedin: m['linkedin'],
      youtube: m['youtube'],
      whatsapp: m['whatsapp'],
      telegram: m['telegram'],
      email: m['email'],
      phone: m['phone'],
      alternatePhone: m['alternatePhone'],
      googleMaps: m['googleMaps'],
    );
  }

  factory SocialLinks.fromForm(Map<String, dynamic>? f) => f == null
      ? const SocialLinks()
      : SocialLinks(
          website: f['website'],
          facebook: f['facebook'],
          instagram: f['instagram'],
          twitter: f['twitter'],
          linkedin: f['linkedin'],
          youtube: f['youtube'],
          whatsapp: f['whatsapp'],
          telegram: f['telegram'],
          email: f['email'],
          phone: f['phone'],
          alternatePhone: f['alternatePhone'],
          googleMaps: f['googleMaps'],
        );

  Map<String, dynamic> toJson() => {
    'website': website,
    'facebook': facebook,
    'instagram': instagram,
    'twitter': twitter,
    'linkedin': linkedin,
    'youtube': youtube,
    'whatsapp': whatsapp,
    'telegram': telegram,
    'email': email,
    'phone': phone,
    'alternatePhone': alternatePhone,
    'googleMaps': googleMaps,
  };

  Map<String, dynamic> toForm() => toJson();
}
