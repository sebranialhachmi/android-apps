/// المدن الجاهزة. الحساب يأخذ توقيت الهاتف (مع التوقيت الصيفي)، وليس utcOffset.
class City {
  const City(this.ar, this.en, this.lat, this.lng);
  final String ar;
  final String en;
  final double lat;
  final double lng;
}

class Country {
  const Country(this.code, this.ar, this.en, this.utcOffset, this.method, this.cities);
  final String code;
  final String ar;
  final String en;
  final double utcOffset;
  final String method;
  final List<City> cities;
}

const countries = <Country>[
  Country('DZ', 'الجزائر', 'Algeria', 1, 'algeria', [
    City('الجزائر العاصمة', 'Algiers', 36.7538, 3.0588),
    City('وهران', 'Oran', 35.6971, -0.6308),
    City('قسنطينة', 'Constantine', 36.3650, 6.6147),
    City('عنابة', 'Annaba', 36.9000, 7.7667),
    City('سطيف', 'Setif', 36.1911, 5.4137),
    City('باتنة', 'Batna', 35.5560, 6.1741),
    City('البليدة', 'Blida', 36.4700, 2.8277),
    City('تيزي وزو', 'Tizi Ouzou', 36.7169, 4.0497),
    City('بجاية', 'Bejaia', 36.7509, 5.0567),
    City('تلمسان', 'Tlemcen', 34.8783, -1.3150),
    City('سيدي بلعباس', 'Sidi Bel Abbes', 35.1899, -0.6308),
    City('الشلف', 'Chlef', 36.1647, 1.3317),
    City('مستغانم', 'Mostaganem', 35.9310, 0.0892),
    City('تيارت', 'Tiaret', 35.3711, 1.3170),
    City('المدية', 'Medea', 36.2642, 2.7539),
    City('الجلفة', 'Djelfa', 34.6704, 3.2630),
    City('المسيلة', 'M\'Sila', 35.7058, 4.5419),
    City('بسكرة', 'Biskra', 34.8500, 5.7333),
    City('سكيكدة', 'Skikda', 36.8762, 6.9092),
    City('جيجل', 'Jijel', 36.8206, 5.7667),
    City('تبسة', 'Tebessa', 35.4040, 8.1242),
    City('الوادي', 'El Oued', 33.3683, 6.8674),
    City('ورقلة', 'Ouargla', 31.9493, 5.3250),
    City('غرداية', 'Ghardaia', 32.4909, 3.6736),
    City('الأغواط', 'Laghouat', 33.8000, 2.8650),
    City('بشار', 'Bechar', 31.6167, -2.2167),
    City('أدرار', 'Adrar', 27.8743, -0.2939),
    City('تمنراست', 'Tamanrasset', 22.7850, 5.5228),
    City('إليزي', 'Illizi', 26.4833, 8.4667),
    City('تندوف', 'Tindouf', 27.6711, -8.1474),
    City('سعيدة', 'Saida', 34.8303, 0.1517),
    City('معسكر', 'Mascara', 35.3967, 0.1403),
    City('عين الدفلى', 'Ain Defla', 36.2639, 1.9679),
    City('البويرة', 'Bouira', 36.3800, 3.9014),
    City('برج بوعريريج', 'Bordj Bou Arreridj', 36.0731, 4.7611),
    City('بومرداس', 'Boumerdes', 36.7664, 3.4772),
    City('تيبازة', 'Tipaza', 36.5897, 2.4475),
    City('ميلة', 'Mila', 36.4503, 6.2644),
    City('أم البواقي', 'Oum El Bouaghi', 35.8775, 7.1136),
    City('خنشلة', 'Khenchela', 35.4358, 7.1433),
    City('سوق أهراس', 'Souk Ahras', 36.2864, 7.9511),
    City('قالمة', 'Guelma', 36.4621, 7.4261),
    City('الطارف', 'El Tarf', 36.7672, 8.3138),
    City('النعامة', 'Naama', 33.2667, -0.3167),
    City('البيض', 'El Bayadh', 33.6831, 1.0192),
    City('عين تموشنت', 'Ain Temouchent', 35.2975, -1.1400),
    City('غليزان', 'Relizane', 35.7372, 0.5558),
    City('تيسمسيلت', 'Tissemsilt', 35.6072, 1.8108),
  ]),
  Country('SA', 'السعودية', 'Saudi Arabia', 3, 'umm_alqura', [
    City('مكة المكرمة', 'Makkah', 21.4225, 39.8262),
    City('المدينة المنورة', 'Madinah', 24.4672, 39.6112),
    City('الرياض', 'Riyadh', 24.7136, 46.6753),
    City('جدة', 'Jeddah', 21.4858, 39.1925),
    City('الدمام', 'Dammam', 26.4207, 50.0888),
    City('الخبر', 'Khobar', 26.2172, 50.1971),
    City('الطائف', 'Taif', 21.2703, 40.4158),
    City('تبوك', 'Tabuk', 28.3998, 36.5700),
    City('بريدة', 'Buraidah', 26.3592, 43.9818),
    City('أبها', 'Abha', 18.2164, 42.5053),
    City('خميس مشيط', 'Khamis Mushait', 18.3000, 42.7333),
    City('حائل', 'Hail', 27.5114, 41.7208),
    City('جازان', 'Jazan', 16.8892, 42.5511),
    City('نجران', 'Najran', 17.4917, 44.1322),
    City('الأحساء', 'Al-Ahsa', 25.3833, 49.5833),
    City('ينبع', 'Yanbu', 24.0895, 38.0618),
    City('الجبيل', 'Jubail', 27.0046, 49.6460),
    City('الباحة', 'Al Bahah', 20.0129, 41.4677),
    City('سكاكا', 'Sakaka', 29.9697, 40.2064),
    City('عرعر', 'Arar', 30.9753, 41.0381),
  ]),
  Country('EG', 'مصر', 'Egypt', 2, 'egypt', [
    City('القاهرة', 'Cairo', 30.0444, 31.2357),
    City('الإسكندرية', 'Alexandria', 31.2001, 29.9187),
    City('الجيزة', 'Giza', 30.0131, 31.2089),
    City('المنصورة', 'Mansoura', 31.0409, 31.3785),
    City('طنطا', 'Tanta', 30.7865, 31.0004),
    City('أسيوط', 'Asyut', 27.1783, 31.1859),
    City('الأقصر', 'Luxor', 25.6872, 32.6396),
    City('أسوان', 'Aswan', 24.0889, 32.8998),
    City('بورسعيد', 'Port Said', 31.2653, 32.3019),
    City('السويس', 'Suez', 29.9668, 32.5498),
    City('الزقازيق', 'Zagazig', 30.5877, 31.5020),
    City('المنيا', 'Minya', 28.1099, 30.7503),
  ]),
  Country('MA', 'المغرب', 'Morocco', 0, 'morocco', [
    City('الدار البيضاء', 'Casablanca', 33.5731, -7.5898),
    City('الرباط', 'Rabat', 34.0209, -6.8416),
    City('فاس', 'Fes', 34.0181, -5.0078),
    City('مراكش', 'Marrakesh', 31.6295, -7.9811),
    City('طنجة', 'Tangier', 35.7595, -5.8340),
    City('أكادير', 'Agadir', 30.4278, -9.5981),
    City('مكناس', 'Meknes', 33.8935, -5.5473),
    City('وجدة', 'Oujda', 34.6814, -1.9086),
    City('تطوان', 'Tetouan', 35.5889, -5.3626),
  ]),
  Country('TN', 'تونس', 'Tunisia', 1, 'tunisia', [
    City('تونس العاصمة', 'Tunis', 36.8065, 10.1815),
    City('صفاقس', 'Sfax', 34.7406, 10.7603),
    City('سوسة', 'Sousse', 35.8256, 10.6084),
    City('القيروان', 'Kairouan', 35.6781, 10.0963),
    City('بنزرت', 'Bizerte', 37.2744, 9.8739),
    City('قابس', 'Gabes', 33.8815, 10.0982),
  ]),
  Country('LY', 'ليبيا', 'Libya', 2, 'egypt', [
    City('طرابلس', 'Tripoli', 32.8872, 13.1913),
    City('بنغازي', 'Benghazi', 32.1167, 20.0667),
    City('مصراتة', 'Misrata', 32.3754, 15.0925),
  ]),
  Country('AE', 'الإمارات', 'UAE', 4, 'dubai', [
    City('دبي', 'Dubai', 25.2048, 55.2708),
    City('أبوظبي', 'Abu Dhabi', 24.4539, 54.3773),
    City('الشارقة', 'Sharjah', 25.3463, 55.4209),
    City('العين', 'Al Ain', 24.2075, 55.7447),
    City('رأس الخيمة', 'Ras Al Khaimah', 25.8007, 55.9762),
  ]),
  Country('KW', 'الكويت', 'Kuwait', 3, 'kuwait', [
    City('مدينة الكويت', 'Kuwait City', 29.3759, 47.9774),
    City('الجهراء', 'Jahra', 29.3375, 47.6581),
  ]),
  Country('QA', 'قطر', 'Qatar', 3, 'qatar', [
    City('الدوحة', 'Doha', 25.2854, 51.5310),
  ]),
  Country('BH', 'البحرين', 'Bahrain', 3, 'umm_alqura', [
    City('المنامة', 'Manama', 26.2285, 50.5860),
  ]),
  Country('OM', 'عُمان', 'Oman', 4, 'mwl', [
    City('مسقط', 'Muscat', 23.5880, 58.3829),
    City('صلالة', 'Salalah', 17.0151, 54.0924),
  ]),
  Country('IQ', 'العراق', 'Iraq', 3, 'mwl', [
    City('بغداد', 'Baghdad', 33.3152, 44.3661),
    City('البصرة', 'Basra', 30.5085, 47.7804),
    City('الموصل', 'Mosul', 36.3350, 43.1189),
    City('أربيل', 'Erbil', 36.1911, 44.0092),
    City('النجف', 'Najaf', 32.0259, 44.3462),
  ]),
  Country('JO', 'الأردن', 'Jordan', 3, 'mwl', [
    City('عمّان', 'Amman', 31.9539, 35.9106),
    City('إربد', 'Irbid', 32.5556, 35.8500),
    City('الزرقاء', 'Zarqa', 32.0728, 36.0880),
  ]),
  Country('PS', 'فلسطين', 'Palestine', 2, 'mwl', [
    City('القدس', 'Jerusalem', 31.7683, 35.2137),
    City('غزة', 'Gaza', 31.5017, 34.4668),
    City('الخليل', 'Hebron', 31.5326, 35.0998),
    City('نابلس', 'Nablus', 32.2211, 35.2544),
  ]),
  Country('SY', 'سوريا', 'Syria', 3, 'mwl', [
    City('دمشق', 'Damascus', 33.5138, 36.2765),
    City('حلب', 'Aleppo', 36.2021, 37.1343),
    City('حمص', 'Homs', 34.7324, 36.7137),
  ]),
  Country('LB', 'لبنان', 'Lebanon', 2, 'mwl', [
    City('بيروت', 'Beirut', 33.8938, 35.5018),
    City('طرابلس', 'Tripoli', 34.4367, 35.8497),
  ]),
  Country('YE', 'اليمن', 'Yemen', 3, 'mwl', [
    City('صنعاء', 'Sanaa', 15.3694, 44.1910),
    City('عدن', 'Aden', 12.7855, 45.0187),
    City('تعز', 'Taiz', 13.5795, 44.0209),
  ]),
  Country('SD', 'السودان', 'Sudan', 2, 'egypt', [
    City('الخرطوم', 'Khartoum', 15.5007, 32.5599),
    City('بورتسودان', 'Port Sudan', 19.6158, 37.2164),
  ]),
  Country('MR', 'موريتانيا', 'Mauritania', 0, 'mwl', [
    City('نواكشوط', 'Nouakchott', 18.0735, -15.9582),
  ]),
];

Country countryByCode(String code) => countries.firstWhere((c) => c.code == code, orElse: () => countries.first);
