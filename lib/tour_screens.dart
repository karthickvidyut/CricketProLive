import 'dart:math' as math;
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'main.dart';

const _navy = Color(0xff071a3d);
const _blue = Color(0xff176ee8);
const _ink = Color(0xff10213e);

double milesBetween(Place a, Place b) {
  const r = 3958.8;
  final p1 = a.lat * math.pi / 180, p2 = b.lat * math.pi / 180;
  final dp = (b.lat - a.lat) * math.pi / 180, dl = (b.lng - a.lng) * math.pi / 180;
  final h = math.pow(math.sin(dp / 2), 2) + math.cos(p1) * math.cos(p2) * math.pow(math.sin(dl / 2), 2);
  return 2 * r * math.asin(math.sqrt(h));
}
double _legMiles(Place a, Place b) => milesBetween(a, b) * 1.25;
int _legMinutes(Place a, Place b) => math.max(1, (_legMiles(a, b) / 3 * 60).round()).toInt();
Future<void> _openWalk(Place a, Place b) async {
  final u = Uri.parse('https://www.google.com/maps/dir/?api=1&origin=${a.lat},${a.lng}&destination=${b.lat},${b.lng}&travelmode=walking');
  await launchUrl(u, mode: LaunchMode.externalApplication);
}


class WalkingRouteResult {
  final List<List<LatLng>> shapes;
  final List<double> legMiles;
  final List<int> legMinutes;
  final double totalMiles;
  final int totalMinutes;
  const WalkingRouteResult({required this.shapes, required this.legMiles, required this.legMinutes, required this.totalMiles, required this.totalMinutes});
}

class WalkingRouteService {
  static Future<WalkingRouteResult> getRoute(List<Place> stops) async {
    if (stops.length < 2) return const WalkingRouteResult(shapes: [], legMiles: [], legMinutes: [], totalMiles: 0, totalMinutes: 0);
    final response = await http.post(
      Uri.parse('https://valhalla1.openstreetmap.de/route'),
      headers: const {'Content-Type': 'application/json', 'Accept': 'application/json', 'X-Client-Id': 'KarthikNYCTour-personal-android'},
      body: jsonEncode({
        'locations': stops.map((p) => {'lat': p.lat, 'lon': p.lng, 'type': 'break'}).toList(),
        'costing': 'pedestrian',
        'units': 'miles',
        'directions_options': {'units': 'miles'},
      }),
    ).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) throw Exception('Walking route service returned ${response.statusCode}');
    final root = jsonDecode(response.body) as Map<String, dynamic>;
    final trip = root['trip'] as Map<String, dynamic>?;
    final legs = trip?['legs'] as List?;
    if (legs == null || legs.length != stops.length - 1) throw Exception('Incomplete walking route response');
    final shapes = <List<LatLng>>[];
    final distances = <double>[];
    final times = <int>[];
    for (final raw in legs) {
      final leg = raw as Map<String, dynamic>;
      final summary = leg['summary'] as Map<String, dynamic>;
      shapes.add(_decodePolyline6(leg['shape'] as String));
      distances.add((summary['length'] as num).toDouble());
      times.add(((summary['time'] as num).toDouble() / 60).ceil());
    }
    return WalkingRouteResult(
      shapes: shapes, legMiles: distances, legMinutes: times,
      totalMiles: distances.fold<double>(0, (a, b) => a + b),
      totalMinutes: times.fold(0, (a, b) => a + b),
    );
  }

  static List<LatLng> _decodePolyline6(String encoded) {
    final points = <LatLng>[];
    var index = 0, lat = 0, lng = 0;
    while (index < encoded.length) {
      var result = 0, shift = 0, byte = 0;
      do { byte = encoded.codeUnitAt(index++) - 63; result |= (byte & 0x1f) << shift; shift += 5; } while (byte >= 0x20 && index < encoded.length);
      lat += (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      result = 0; shift = 0;
      do { byte = encoded.codeUnitAt(index++) - 63; result |= (byte & 0x1f) << shift; shift += 5; } while (byte >= 0x20 && index < encoded.length);
      lng += (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      points.add(LatLng(lat / 1000000.0, lng / 1000000.0));
    }
    return points;
  }
}

class NycLogo extends StatelessWidget {
  final double size;
  const NycLogo({super.key, this.size = 52});
  @override Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(size * .23),
      gradient: const LinearGradient(colors: [Color(0xff176ee8), Color(0xff06183b)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      border: Border.all(color: Colors.white, width: 2),
      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3))],
    ),
    child: Stack(alignment: Alignment.center, children: [
      Icon(Icons.location_city, size: size * .64, color: Colors.white),
      Positioned(right: size * .08, bottom: size * .07, child: Icon(Icons.location_on, size: size * .32, color: const Color(0xffffca46))),
    ]),
  );
}


class HomeDashboard extends StatefulWidget {
  final List<Place> places;
  final int savedCount, visitedCount;
  final Set<String> saved, visited;
  final ValueChanged<int> onTab;
  final Future<void> Function(Place) onSave, onVisit;
  const HomeDashboard({super.key, required this.places, required this.savedCount, required this.visitedCount, required this.saved, required this.visited, required this.onSave, required this.onVisit, required this.onTab});
  @override State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  late Place start;
  Place? focused;
  GoogleMapController? mapController;
  WalkingRouteResult? road;
  bool routeLoading = false;
  String routeError = '';
  String category = 'All';
  final search = TextEditingController();
  final Set<String> extraStops = {};

  bool _isFood(Place p) => p.category.toLowerCase().contains('food') || p.category.toLowerCase().contains('market') || p.category.toLowerCase().contains('restaurant');
  IconData _iconFor(Place p) {
    final c = p.category.toLowerCase();
    if (_isFood(p)) return Icons.restaurant;
    if (c.contains('museum')) return Icons.museum;
    if (c.contains('park') || c.contains('garden')) return Icons.park;
    if (c.contains('memorial')) return Icons.account_balance;
    if (c.contains('observation')) return Icons.visibility;
    if (c.contains('transit')) return Icons.train;
    if (c.contains('architecture')) return Icons.apartment;
    return Icons.location_city;
  }
  List<Place> get nearby => widget.places.where((p) => p.id != start.id && milesBetween(start, p) <= 2).toList();
  List<Place> get itinerary {
    final pool = nearby.where((p) => !_isFood(p)).toList();
    final result = <Place>[start];
    var current = start;
    while (pool.isNotEmpty && result.length < 8) {
      pool.sort((a, b) => milesBetween(current, a).compareTo(milesBetween(current, b)));
      current = pool.removeAt(0);
      result.add(current);
    }
    for (final id in extraStops) {
      final p = widget.places.where((x) => x.id == id).firstOrNull;
      if (p != null && !result.any((x) => x.id == id) && milesBetween(start, p) <= 2) result.add(p);
    }
    return result;
  }
  @override void initState() {
    super.initState();
    start = widget.places.firstWhere((p) => p.name == 'Port Authority Bus Terminal', orElse: () => widget.places.firstWhere((p) => p.name == 'Times Square', orElse: () => widget.places.first));
    focused = start;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRoadRoute());
  }
  @override void dispose() { search.dispose(); mapController?.dispose(); super.dispose(); }

  Future<void> _loadRoadRoute() async {
    if (!mounted) return;
    setState(() { routeLoading = true; routeError = ''; road = null; });
    try {
      final result = await WalkingRouteService.getRoute(itinerary);
      if (mounted) setState(() => road = result);
    } catch (_) {
      if (mounted) setState(() => routeError = 'Pedestrian route is unavailable. Check your internet and tap Retry. No straight-line line is shown as a road.');
    } finally { if (mounted) setState(() => routeLoading = false); }
  }
  Future<void> _changeStart(String? id) async {
    if (id == null) return;
    setState(() { start = widget.places.firstWhere((p) => p.id == id); focused = start; extraStops.clear(); });
    await _loadRoadRoute();
    await mapController?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(start.lat, start.lng), 15));
  }
  double _markerHue(Place p) {
    if (p.id == start.id) return BitmapDescriptor.hueAzure;
    if (widget.visited.contains(p.id)) return BitmapDescriptor.hueGreen;
    if (_isFood(p)) return BitmapDescriptor.hueOrange;
    if (p.category.toLowerCase().contains('museum')) return BitmapDescriptor.hueViolet;
    return BitmapDescriptor.hueBlue;
  }
  Set<Marker> get _markers {
    final q = search.text.toLowerCase();
    final filtered = nearby.where((p) =>
      (category == 'All' || (category == 'Food' && _isFood(p)) || (category == 'Attractions' && !_isFood(p))) &&
      (q.isEmpty || p.name.toLowerCase().contains(q) || p.category.toLowerCase().contains(q))).toList();
    return <Place>[start, ...filtered].map((p) {
      final stopNumber = itinerary.indexWhere((x) => x.id == p.id);
      final title = p.id == start.id ? 'START · ${p.name}' : stopNumber > 0 ? 'STOP $stopNumber · ${p.name}' : p.name;
      return Marker(markerId: MarkerId(p.id), position: LatLng(p.lat, p.lng), icon: BitmapDescriptor.defaultMarkerWithHue(_markerHue(p)), infoWindow: InfoWindow(title: title, snippet: '${p.category} · ${p.borough}'), onTap: () => setState(() => focused = p));
    }).toSet();
  }
  Set<Polyline> get _polylines {
    if (road == null) return {};
    return {for (var i = 0; i < road!.shapes.length; i++) Polyline(polylineId: PolylineId('road-leg-$i'), points: road!.shapes[i], color: const Color(0xff0878ff), width: 7, startCap: Cap.roundCap, endCap: Cap.roundCap, jointType: JointType.round)};
  }

  @override Widget build(BuildContext context) {
    final selected = focused ?? start;
    final selectedIsFood = _isFood(selected);
    final selectedVisited = widget.visited.contains(selected.id);
    return Scaffold(body: Stack(children: [
      GoogleMap(initialCameraPosition: CameraPosition(target: LatLng(start.lat, start.lng), zoom: 14.5), onMapCreated: (c) => mapController = c, markers: _markers, polylines: _polylines, mapToolbarEnabled: false, zoomControlsEnabled: false, myLocationButtonEnabled: false, compassEnabled: true, onTap: (_) => setState(() => focused = null)),
      SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 0), child: Material(elevation: 8, color: Colors.white, borderRadius: BorderRadius.circular(19), child: Padding(padding: const EdgeInsets.all(12), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [const NycLogo(size: 42), const SizedBox(width: 9), const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Karthik NYC Tour', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: _navy)), Text('Your New York walking companion', style: TextStyle(fontSize: 11, color: Colors.black54))])), IconButton(tooltip: 'NYC AI assistant', onPressed: () => widget.onTab(3), icon: const Icon(Icons.auto_awesome, color: Color(0xff7447c8)))]),
        DropdownButtonFormField<String>(value: start.id, isExpanded: true, decoration: const InputDecoration(isDense: true, labelText: 'Choose starting point', prefixIcon: Icon(Icons.flag), border: OutlineInputBorder()), items: widget.places.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name, overflow: TextOverflow.ellipsis))).toList(), onChanged: _changeStart),
        const SizedBox(height: 7),
        TextField(controller: search, onChanged: (_) => setState(() {}), decoration: const InputDecoration(isDense: true, hintText: 'Search attractions, museums, food…', prefixIcon: Icon(Icons.search), border: OutlineInputBorder())),
        const SizedBox(height: 4),
        Row(children: [for (final c in ['All', 'Attractions', 'Food']) Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(c), selected: category == c, onSelected: (_) => setState(() => category = c))), const Spacer(), Text('${nearby.length} places · 2 mi', style: const TextStyle(fontSize: 11, color: _blue, fontWeight: FontWeight.bold))]),
      ]))))),
      Positioned(left: 10, right: 10, bottom: 10, child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (routeLoading) const LinearProgressIndicator(minHeight: 3),
        if (routeError.isNotEmpty) Card(child: ListTile(leading: const Icon(Icons.wifi_off, color: Colors.deepOrange), title: Text(routeError, style: const TextStyle(fontSize: 11)), trailing: TextButton(onPressed: _loadRoadRoute, child: const Text('Retry')))),
        if (road != null) Card(color: _navy, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: Row(children: [const Icon(Icons.route, color: Color(0xffffd166)), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${road!.totalMiles.toStringAsFixed(1)} mi · ${road!.totalMinutes} min', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)), Text('REAL WALKING ROUTE · ${itinerary.length - 1} stops', style: const TextStyle(color: Color(0xffc8d8f4), fontSize: 9))])), IconButton(onPressed: _loadRoadRoute, icon: const Icon(Icons.refresh, color: Colors.white)), IconButton(onPressed: () => widget.onTab(2), icon: const Icon(Icons.open_in_full, color: Colors.white))]))),
        if (focused != null) Card(elevation: 12, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)), child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [CircleAvatar(backgroundColor: selectedIsFood ? const Color(0xffffeee1) : const Color(0xffe7f0ff), child: Icon(_iconFor(selected), color: selectedIsFood ? const Color(0xffc45a19) : _blue)), const SizedBox(width: 9), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(selected.name, style: const TextStyle(fontWeight: FontWeight.w800, color: _navy)), Text('${selected.category} · ${selected.borough}', style: const TextStyle(fontSize: 10, color: Colors.black54))])), IconButton(onPressed: () => setState(() => focused = null), icon: const Icon(Icons.close))]),
          Text(selected.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
          const SizedBox(height: 7),
          Row(children: [Expanded(child: OutlinedButton.icon(onPressed: () => widget.onVisit(selected), icon: Icon(selectedVisited ? Icons.check_circle : Icons.radio_button_unchecked, color: selectedVisited ? Colors.green : _blue), label: Text(selectedVisited ? 'Visited' : 'Mark visited'))), const SizedBox(width: 5), Expanded(child: OutlinedButton.icon(onPressed: () => widget.onSave(selected), icon: Icon(widget.saved.contains(selected.id) ? Icons.bookmark : Icons.bookmark_add_outlined), label: Text(widget.saved.contains(selected.id) ? 'Saved' : 'Save'))), const SizedBox(width: 5), Expanded(child: FilledButton.icon(onPressed: () async { if (!extraStops.contains(selected.id)) { setState(() => extraStops.add(selected.id)); await _loadRoadRoute(); } }, icon: const Icon(Icons.add_road, size: 16), label: const Text('Add stop')))]),
        ]))),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [const _MapLegend(color: Color(0xff287de5), text: 'Attraction'), const SizedBox(width: 10), const _MapLegend(color: Color(0xffe88a25), text: 'Food'), const SizedBox(width: 10), const _MapLegend(color: Color(0xff26965b), text: 'Visited')]),
      ])),
    ]));
  }
}

class _MapLegend extends StatelessWidget {
  final Color color; final String text;
  const _MapLegend({required this.color, required this.text});
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 4)]), child: Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)), const SizedBox(width: 5), Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600))]));
}

class NearbyFinderPage extends StatefulWidget {
  final List<Place> places; final Set<String> saved; final Future<void> Function(Place) onSave;
  const NearbyFinderPage({super.key, required this.places, required this.saved, required this.onSave});
  @override State<NearbyFinderPage> createState() => _NearbyFinderPageState();
}
class _NearbyFinderPageState extends State<NearbyFinderPage> {
  late Place start; bool mapMode = false, showFood = true;
  final Set<String> selected = {};
  bool selectionMode = false;
  @override void initState() {
    super.initState();
    start = widget.places.firstWhere((p) => p.name == 'Port Authority Bus Terminal', orElse: () => widget.places.firstWhere((p) => p.name == 'Times Square', orElse: () => widget.places.first));
  }
  List<Place> get nearby {
    final pool = widget.places.where((p) => p.id != start.id && milesBetween(start, p) <= 2).toList();
    final ordered = <Place>[]; var current = start;
    while (pool.isNotEmpty) { pool.sort((a, b) => milesBetween(current, a).compareTo(milesBetween(current, b))); current = pool.removeAt(0); ordered.add(current); }
    return ordered;
  }
  List<Place> get foodStops => nearby.where((p) => p.category.toLowerCase().contains('food') || ['Chelsea Market','Chinatown','Little Italy','Stone Street','Union Square'].contains(p.name)).toList();
  List<Place> get tourStops => selectionMode ? nearby.where((p) => selected.contains(p.id)).toList() : nearby;

  @override Widget build(BuildContext context) {
    final list = nearby; final all = <Place>[start, ...tourStops]; double total = 0;
    for (var i=1;i<all.length;i++) { total += _legMiles(all[i-1],all[i]); }
    final totalMin = (total / 3 * 60).round();
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby attractions'), actions: [IconButton(onPressed: () => setState(() => mapMode = !mapMode), icon: Icon(mapMode ? Icons.list : Icons.map))]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(14,12,14,8), child: DropdownButtonFormField<String>(
          value: start.id, isExpanded: true,
          decoration: const InputDecoration(labelText: 'Choose your starting location', prefixIcon: Icon(Icons.place), border: OutlineInputBorder()),
          items: widget.places.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name, overflow: TextOverflow.ellipsis))).toList(),
          onChanged: (id) { if (id != null) setState(() { start = widget.places.firstWhere((p) => p.id == id); selected.clear(); selectionMode = false; }); },
        )),
        Padding(padding: const EdgeInsets.symmetric(horizontal:14,vertical:4), child: Row(children: [
          const Icon(Icons.radar,color:_blue), const SizedBox(width:6), const Expanded(child: Text('Search radius: 2 miles · Walking',style:TextStyle(fontWeight:FontWeight.w700))),
          Text('${list.length} places',style:const TextStyle(color:_blue,fontWeight:FontWeight.bold)),
        ])),
        Card(margin:const EdgeInsets.fromLTRB(12,5,12,8),child:Padding(padding:const EdgeInsets.all(10),child:Row(children:[
          const Icon(Icons.directions_walk,color:_blue),const SizedBox(width:8),
          Expanded(child:Text('${total.toStringAsFixed(1)} estimated route miles · about $totalMin min · ${tourStops.length} stops')),
        ]))),
        Expanded(child: mapMode ? GoogleMap(
          initialCameraPosition: CameraPosition(target:LatLng(start.lat,start.lng),zoom:14),
          markers: {for(var i=0;i<all.length;i++) Marker(markerId:MarkerId(all[i].id),position:LatLng(all[i].lat,all[i].lng),infoWindow:InfoWindow(title:i==0?'START · ${all[i].name}':'$i. ${all[i].name}'))},
          polylines: const {},
        ) : ListView(padding:const EdgeInsets.fromLTRB(12,0,12,14),children:[
          Card(child:ListTile(leading:const CircleAvatar(backgroundColor:_navy,child:Icon(Icons.flag,color:Colors.white)),title:Text(start.name,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:const Text('STARTING POINT'))),
          if (start.name == 'Statue of Liberty' || start.name == 'Ellis Island Museum') const Card(color: Color(0xfffff1d6), child: Padding(padding: EdgeInsets.all(12), child: Text('Ferry access required: nearby island locations are not connected by a normal walking path. Check ferry service before planning this leg.'))),
          for(var i=0;i<list.length;i++) _NearbyStopTile(number:i+1,place:list[i],previous:i==0?start:list[i-1],selected:!selectionMode || selected.contains(list[i].id),saved:widget.saved.contains(list[i].id),onSelect:(v)=>setState(() { if(!selectionMode){selected.addAll(nearby.map((p)=>p.id));selectionMode=true;} if(v){selected.add(list[i].id);}else{selected.remove(list[i].id);} }),onSave:()=>widget.onSave(list[i])),
          SwitchListTile(value:showFood,onChanged:(v)=>setState(()=>showFood=v),title:const Text('Food and bakery stops'),subtitle:const Text('Offline suggestions from the attraction list'),secondary:const Icon(Icons.restaurant)),
          if(showFood) for(final p in foodStops) ListTile(dense:true,leading:const Icon(Icons.restaurant_menu,color:Color(0xffc35a21)),title:Text(p.name),subtitle:Text('${milesBetween(start,p).toStringAsFixed(1)} mi straight-line from start'),trailing:const Icon(Icons.directions_walk),onTap:()=>_openWalk(start,p)),
          const Padding(padding:EdgeInsets.all(10),child:Text('Distance and time are offline estimates: straight-line distance × 1.25 at 3 mph. Use the Home map or Routes tab for the real road-following pedestrian route.',style:TextStyle(fontSize:11,color:Colors.black54))),
        ])),
      ]),
      floatingActionButton:FloatingActionButton.extended(onPressed:()=>setState(()=>mapMode=!mapMode),icon:Icon(mapMode?Icons.list:Icons.map),label:Text(mapMode?'Stop list':'Show connected map')),
    );
  }
}

class _NearbyStopTile extends StatelessWidget {
  final int number; final Place place, previous; final bool selected, saved; final ValueChanged<bool> onSelect; final VoidCallback onSave;
  const _NearbyStopTile({required this.number,required this.place,required this.previous,required this.selected,required this.saved,required this.onSelect,required this.onSave});
  @override Widget build(BuildContext context) {
    final mi=_legMiles(previous,place); final mins=_legMinutes(previous,place);
    return Column(children:[
      Padding(padding:const EdgeInsets.only(left:30,top:3,bottom:3),child:Row(children:[Container(width:3,height:24,color:_blue),const SizedBox(width:10),const Icon(Icons.directions_walk,size:16,color:_blue),const SizedBox(width:5),Text('${mi.toStringAsFixed(1)} mi · about $mins min walk',style:const TextStyle(color:_blue,fontSize:12,fontWeight:FontWeight.w700))])),
      Card(child:ListTile(
        leading:CircleAvatar(backgroundColor:const Color(0xffdceaff),foregroundColor:_blue,child:Text('$number')),
        title:Text(place.name,style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text('${place.borough} · ${place.category}'),
        trailing:Wrap(spacing:0,children:[IconButton(onPressed:onSave,icon:Icon(saved?Icons.bookmark:Icons.bookmark_border,color:_blue)),Checkbox(value:selected,onChanged:(v)=>onSelect(v??false)),IconButton(onPressed:()=>_openWalk(previous,place),icon:const Icon(Icons.directions_walk))]),
      )),
    ]);
  }
}


class RoutePlanPage extends StatefulWidget {
  final List<Place> places;
  const RoutePlanPage({super.key, required this.places});
  @override State<RoutePlanPage> createState() => _RoutePlanPageState();
}
class _RoutePlanPageState extends State<RoutePlanPage> {
  late Place start;
  WalkingRouteResult? routeData;
  bool loading = false;
  String error = '';
  GoogleMapController? mapController;
  List<Place> get stops {
    final pool = widget.places.where((p) => p.id != start.id && !p.category.toLowerCase().contains('food') && milesBetween(start, p) <= 2).toList();
    final result = <Place>[start]; var current = start;
    while (pool.isNotEmpty && result.length < 8) { pool.sort((a,b) => milesBetween(current,a).compareTo(milesBetween(current,b))); current = pool.removeAt(0); result.add(current); }
    return result;
  }
  @override void initState() { super.initState(); start = widget.places.firstWhere((p) => p.name == 'Port Authority Bus Terminal', orElse: () => widget.places.first); WidgetsBinding.instance.addPostFrameCallback((_) => _load()); }
  @override void dispose() { mapController?.dispose(); super.dispose(); }
  Future<void> _load() async {
    setState(() { loading = true; error = ''; routeData = null; });
    try { final result = await WalkingRouteService.getRoute(stops); if (mounted) setState(() => routeData = result); }
    catch (_) { if (mounted) setState(() => error = 'Could not calculate the pedestrian road route. Check internet and retry.'); }
    finally { if (mounted) setState(() => loading = false); }
  }
  @override Widget build(BuildContext context) {
    final list = stops;
    final polylines = <Polyline>{};
    if (routeData != null) { for (var i = 0; i < routeData!.shapes.length; i++) { polylines.add(Polyline(polylineId: PolylineId('route-$i'), points: routeData!.shapes[i], color: _blue, width: 7, startCap: Cap.roundCap, endCap: Cap.roundCap)); } }
    final markers = <Marker>{for (var i = 0; i < list.length; i++) Marker(markerId: MarkerId(list[i].id), position: LatLng(list[i].lat, list[i].lng), icon: BitmapDescriptor.defaultMarkerWithHue(i == 0 ? BitmapDescriptor.hueAzure : BitmapDescriptor.hueBlue), infoWindow: InfoWindow(title: i == 0 ? 'START · ${list[i].name}' : 'STOP $i · ${list[i].name}'))};
    return Scaffold(appBar: AppBar(title: const Text('Walking itinerary'), actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))]), body: Column(children: [
      Padding(padding: const EdgeInsets.all(10), child: DropdownButtonFormField<String>(value: start.id, isExpanded: true, decoration: const InputDecoration(labelText: 'Starting point', prefixIcon: Icon(Icons.flag), border: OutlineInputBorder()), items: widget.places.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name, overflow: TextOverflow.ellipsis))).toList(), onChanged: (id) { if (id != null) { setState(() => start = widget.places.firstWhere((p) => p.id == id)); _load(); } })),
      if (routeData != null) Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [_Metric(value: '${routeData!.totalMiles.toStringAsFixed(1)} mi', label: 'ROAD DISTANCE'), _Metric(value: '${routeData!.totalMinutes} min', label: 'WALK TIME'), _Metric(value: '${list.length - 1}', label: 'STOPS')])),
      if (loading) const LinearProgressIndicator(),
      if (error.isNotEmpty) ListTile(leading: const Icon(Icons.error_outline, color: Colors.deepOrange), title: Text(error), trailing: TextButton(onPressed: _load, child: const Text('Retry'))),
      SizedBox(height: MediaQuery.of(context).size.height * .34, child: GoogleMap(initialCameraPosition: CameraPosition(target: LatLng(start.lat, start.lng), zoom: 14), onMapCreated: (c) => mapController = c, markers: markers, polylines: polylines, mapToolbarEnabled: false, zoomControlsEnabled: false)),
      Expanded(child: ListView.builder(padding: const EdgeInsets.all(10), itemCount: list.length, itemBuilder: (context, i) {
        final distance = i > 0 && routeData != null ? routeData!.legMiles[i - 1] : 0;
        final minutes = i > 0 && routeData != null ? routeData!.legMinutes[i - 1] : 0;
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 38, child: Column(children: [CircleAvatar(radius: 15, backgroundColor: i == 0 ? Colors.green : _blue, child: Text(i == 0 ? 'S' : '$i', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))), if (i < list.length - 1) Container(width: 3, height: 70, color: _blue)])),
          Expanded(child: Card(child: ListTile(leading: Icon(_routeCategoryIcon(list[i]), color: _blue), title: Text(list[i].name, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(i == 0 ? 'START POINT · ${list[i].borough}' : routeData == null ? 'Waiting for road route…' : '${distance.toStringAsFixed(1)} mi · $minutes min walking'), trailing: i == 0 ? null : IconButton(onPressed: () => launchUrl(Uri.parse('https://www.google.com/maps/dir/?api=1&origin=${list[i-1].lat},${list[i-1].lng}&destination=${list[i].lat},${list[i].lng}&travelmode=walking'), mode: LaunchMode.externalApplication), icon: const Icon(Icons.navigation))))),
        ]);
      })),
    ]));
  }
}
IconData _routeCategoryIcon(Place p) { final c = p.category.toLowerCase(); if (c.contains('food') || c.contains('market')) return Icons.restaurant; if (c.contains('museum')) return Icons.museum; if (c.contains('park')) return Icons.park; if (c.contains('memorial')) return Icons.account_balance; if (c.contains('observation')) return Icons.visibility; return Icons.location_city; }
class _Metric extends StatelessWidget { final String value, label; const _Metric({required this.value, required this.label}); @override Widget build(BuildContext context) => Column(children: [Text(value, style: const TextStyle(color: _navy, fontWeight: FontWeight.w800, fontSize: 17)), Text(label, style: const TextStyle(color: Colors.black54, fontSize: 9))]); }

class OfflineAssistantPage extends StatefulWidget{final List<Place> places;const OfflineAssistantPage({super.key,required this.places});@override State<OfflineAssistantPage> createState()=>_OfflineAssistantPageState();}
class _OfflineAssistantPageState extends State<OfflineAssistantPage>{
  final input=TextEditingController();final scroll=ScrollController();final speech=stt.SpeechToText();final tts=FlutterTts();
  final List<_ChatLine> messages=[const _ChatLine(false,'Hello! I am your Karthik NYC offline travel assistant. Ask me for nearby attractions, walking routes, food stops or a place summary.')];
  bool listening=false,speaking=false,speechReady=false;
  @override void initState(){super.initState();_initVoice();}
  Future<void> _initVoice()async{try{speechReady=await speech.initialize(onStatus:(s){if(mounted)setState(()=>listening=s=='listening');},onError:(_){if(mounted)setState(()=>listening=false);});await tts.setLanguage('en-US');await tts.setSpeechRate(0.48);}catch(_){}if(mounted)setState((){});}
  Place? _find(String q){final s=q.toLowerCase();for(final p in widget.places){if(s.contains(p.name.toLowerCase()))return p;}return null;}
  List<Place> _near(Place start){final pool=widget.places.where((p)=>p.id!=start.id&&milesBetween(start,p)<=2).toList();final out=<Place>[];var cur=start;while(pool.isNotEmpty){pool.sort((a,b)=>milesBetween(cur,a).compareTo(milesBetween(cur,b)));cur=pool.removeAt(0);out.add(cur);}return out;}
  String _answer(String q){
    final s=q.toLowerCase();final start=_find(q);
    if(s=='hi'||s=='hello'||s.contains('help')||s.contains('what can you'))return 'I work offline using the attractions bundled in this app. Try “I am at Grand Central Terminal, what is nearby?”, “Find food near Times Square”, “Plan a walking route from Port Authority Bus Terminal”, or ask about Central Park.';
    if(start!=null&&(s.contains('near')||s.contains('around')||s.contains('route')||s.contains('walk')||s.contains('food')||s.contains('at ')||s.contains('from '))){
      final list=_near(start);final food=list.where((p)=>p.category.toLowerCase().contains('food')||['Chelsea Market','Chinatown','Little Italy','Stone Street','Union Square'].contains(p.name)).toList();final use=s.contains('food')?food:list;
      if(use.isEmpty)return 'I could not find matching places within 2 miles of ${start.name} in the offline catalogue.';
      final top=use.take(8).toList();final lines=<String>[];for(var i=0;i<top.length;i++){final prev=i==0?start:top[i-1];lines.add('${i+1}. ${top[i].name} — about ${_legMiles(prev,top[i]).toStringAsFixed(1)} mi / ${_legMinutes(prev,top[i])} min from the previous stop.');}
      return 'Starting at ${start.name}, here are nearby ${s.contains('food')?'food and market stops':'attractions'} within 2 miles, ordered by nearest next stop:\n${lines.join('\n')}\n\nThese are offline estimates, not exact street directions. Open Nearby or Routes for the connected tour.';
    }
    if(start!=null)return '${start.name} is in ${start.borough}. ${start.description} Ask “what is nearby?” to find attractions within 2 miles.';
    if(s.contains('weather'))return 'A fresh weather forecast needs internet. Attraction search and this assistant work offline.';
    if(s.contains('direction')||s.contains('google maps'))return 'I can suggest an offline stop order. Tap the walking icon beside a route leg to open real pedestrian directions in Google Maps.';
    return 'I could not match that to the offline NYC guide. Try Times Square, Grand Central Terminal, Port Authority, Central Park, 9/11 Memorial, Statue of Liberty, or ask for nearby attractions.';
  }
  Future<void> _send([String? value])async{final q=(value??input.text).trim();if(q.isEmpty)return;input.clear();setState((){messages.add(_ChatLine(true,q));messages.add(_ChatLine(false,_answer(q)));});await Future.delayed(const Duration(milliseconds:80));if(scroll.hasClients)scroll.animateTo(scroll.position.maxScrollExtent,duration:const Duration(milliseconds:250),curve:Curves.easeOut);}
  Future<void> _listen()async{if(!speechReady){await _initVoice();if(!speechReady&&mounted){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Speech recognition unavailable. Check microphone permission and install an offline speech pack on Android.')));return;}}if(listening){await speech.stop();setState(()=>listening=false);return;}await speech.listen(onResult:(r){input.text=r.recognizedWords;if(r.finalResult)_send(r.recognizedWords);if(mounted)setState((){});},listenFor:const Duration(seconds:25),pauseFor:const Duration(seconds:3),partialResults:true,localeId:'en_US',onDevice:true);if(mounted)setState(()=>listening=true);}
  Future<void> _speak()async{if(speaking){await tts.stop();setState(()=>speaking=false);return;}final last=messages.lastWhere((m)=>!m.user);setState(()=>speaking=true);await tts.speak(last.text);if(mounted)setState(()=>speaking=false);}
  @override void dispose(){input.dispose();scroll.dispose();speech.stop();tts.stop();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Row(children:[Icon(Icons.smart_toy,color:Color(0xff9ed0ff)),SizedBox(width:9),Text('NYC AI Assistant')]),actions:[Container(margin:const EdgeInsets.only(right:12,top:15,bottom:15),padding:const EdgeInsets.symmetric(horizontal:9,vertical:3),decoration:BoxDecoration(color:const Color(0xff147a45),borderRadius:BorderRadius.circular(20)),child:const Center(child:Text('OFFLINE',style:TextStyle(color:Colors.white,fontSize:10,fontWeight:FontWeight.bold))))]),
    body:Column(children:[
      Expanded(child:ListView.builder(controller:scroll,padding:const EdgeInsets.all(12),itemCount:messages.length,itemBuilder:(context,i){final m=messages[i];return Align(alignment:m.user?Alignment.centerRight:Alignment.centerLeft,child:Container(constraints:BoxConstraints(maxWidth:MediaQuery.of(context).size.width*.86),margin:const EdgeInsets.symmetric(vertical:5),padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:m.user?_blue:Colors.white,borderRadius:BorderRadius.circular(16),boxShadow:const[BoxShadow(color:Color(0x10000000),blurRadius:4,offset:Offset(0,2))]),child:Text(m.text,style:TextStyle(color:m.user?Colors.white:_ink,height:1.35))));})),
      SizedBox(height:46,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:10),children:[ActionChip(label:const Text('Nearby from Grand Central'),onPressed:()=>_send('I am at Grand Central Terminal. What attractions are nearby?')),const SizedBox(width:6),ActionChip(label:const Text('Food near Times Square'),onPressed:()=>_send('Find food near Times Square')),const SizedBox(width:6),ActionChip(label:const Text('Port Authority route'),onPressed:()=>_send('Plan a walking route from Port Authority Bus Terminal'))])),
      SafeArea(top:false,child:Padding(padding:const EdgeInsets.fromLTRB(10,8,10,10),child:Row(children:[
        IconButton.filledTonal(onPressed:_listen,tooltip:'Speak your question',icon:Icon(listening?Icons.stop:Icons.mic,color:listening?Colors.red:_blue)),const SizedBox(width:5),
        Expanded(child:TextField(controller:input,textInputAction:TextInputAction.send,onSubmitted:(_)=>_send(),decoration:const InputDecoration(hintText:'Ask anything about NYC…',border:OutlineInputBorder(borderRadius:BorderRadius.all(Radius.circular(25))),contentPadding:EdgeInsets.symmetric(horizontal:15,vertical:12)))),
        IconButton.filled(onPressed:()=>_send(),icon:const Icon(Icons.send)),IconButton(onPressed:_speak,tooltip:speaking?'Stop speaking':'Read last answer aloud',icon:Icon(speaking?Icons.volume_off:Icons.volume_up,color:_blue)),
      ]))),
    ]),
  );
}
class _ChatLine{final bool user;final String text;const _ChatLine(this.user,this.text);}
