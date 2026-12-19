import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../cities.dart';
import '../config.dart';
import '../state.dart';

/// اختيار البلد والمدينة، أو موقع الجهاز.
class PlacePicker extends StatefulWidget {
  const PlacePicker({super.key, required this.state, this.firstRun = false});
  final AppState state;
  final bool firstRun;

  @override
  State<PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends State<PlacePicker> {
  Country? country;
  String query = '';
  bool locating = false;

  void _pick(Country c, City city) {
    widget.state.setPlace(Place(name: city.ar, lat: city.lat, lng: city.lng, utcOffset: c.utcOffset, country: c.code));
    if (!widget.firstRun) Navigator.pop(context);
  }

  Future<void> _gps() async {
    setState(() => locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _fail('شغّل الموقع (GPS) في هاتفك ثم حاول مرة أخرى.');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        _fail('لم تسمح بالموقع. اختر مدينتك من القائمة.');
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 20)),
      );
      // أقرب مدينة نعرفها، لنعرف البلد وطريقة الحساب.
      Country? bestC;
      City? best;
      var bestKm = double.infinity;
      for (final c in countries) {
        for (final city in c.cities) {
          final km = _km(pos.latitude, pos.longitude, city.lat, city.lng);
          if (km < bestKm) {
            bestKm = km;
            best = city;
            bestC = c;
          }
        }
      }
      final offset = DateTime.now().timeZoneOffset.inMinutes / 60;
      final near = bestKm < 80 && best != null;
      widget.state.setPlace(
        Place(
          name: near ? 'موقعي (قرب ${best.ar})' : 'موقعي الحالي',
          lat: pos.latitude,
          lng: pos.longitude,
          utcOffset: offset,
          country: near ? bestC!.code : '',
          gps: true,
        ),
        keepMethod: !near,
      );
      if (mounted && !widget.firstRun) Navigator.pop(context);
    } catch (_) {
      _fail('تعذر تحديد موقعك الآن. اختر مدينتك من القائمة.');
    } finally {
      if (mounted) setState(() => locating = false);
    }
  }

  void _fail(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  static double _km(double a1, double o1, double a2, double o2) {
    double r(double d) => d * math.pi / 180;
    final dl = r(a2 - a1), dg = r(o2 - o1);
    final h = math.pow(math.sin(dl / 2), 2) + math.cos(r(a1)) * math.cos(r(a2)) * math.pow(math.sin(dg / 2), 2);
    return 6371 * 2 * math.asin(math.sqrt(h));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = country;
    final cities = c == null ? <City>[] : c.cities.where((x) => query.isEmpty || x.ar.contains(query) || x.en.toLowerCase().contains(query.toLowerCase())).toList();
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.firstRun || c != null,
        leading: c != null ? IconButton(icon: const Icon(Icons.arrow_forward_rounded), onPressed: () => setState(() => country = null)) : null,
        title: Text(c == null ? 'اختر بلدك' : c.ar),
      ),
      body: BrandBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (widget.firstRun && c == null) ...[
              Center(child: appConfig.mark(56)),
              const SizedBox(height: 8),
              Text('أين تصوم هذا العام؟', textAlign: TextAlign.center, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
            ],
            if (c == null) ...[
              FilledButton.icon(
                onPressed: locating ? null : _gps,
                icon: locating
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.my_location_rounded),
                label: const Text('استعمل موقعي الحالي'),
              ),
              const SizedBox(height: 16),
              for (final x in countries)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: Brand.mint, child: Text(x.code, style: TextStyle(color: Brand.greenDark, fontWeight: FontWeight.w700, fontSize: 13))),
                    title: Text(x.ar),
                    subtitle: Text('${x.cities.length} مدينة'),
                    trailing: const Icon(Icons.chevron_left_rounded),
                    onTap: () => setState(() {
                      country = x;
                      query = '';
                    }),
                  ),
                ),
            ] else ...[
              TextField(
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'ابحث عن مدينتك'),
                onChanged: (v) => setState(() => query = v.trim()),
              ),
              const SizedBox(height: 12),
              for (final city in cities)
                Card(
                  child: ListTile(
                    leading: Icon(Icons.location_on_rounded, color: Brand.green),
                    title: Text(city.ar),
                    trailing: const Icon(Icons.chevron_left_rounded),
                    onTap: () => _pick(c, city),
                  ),
                ),
              if (cities.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('مدينتك ليست في القائمة؟ اختر أقرب مدينة، أو استعمل موقعك الحالي.', textAlign: TextAlign.center, style: t.bodyMedium),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
