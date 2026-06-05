import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'providers/station_provider.dart';
import 'screens/map_screen.dart';
import 'providers/route_provider.dart';

// ============================================================
// EXERCISE: Map with Markers
//
// Build a map screen showing transit stations:
// 1. Show Google Maps centered on a default location
// 2. Add markers for multiple transit stations
// 3. Different marker colors for different transit types
// 4. Show station info when marker is tapped
//
// Follow the TODO comments below!
// ============================================================

Future<void> main() async{

  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  runApp(const MyApp());

}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context){

    return MultiProvider(

      providers: [

        ChangeNotifierProvider(
          create: (_) => StationProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => RouteProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => RouteProvider(),
        ),
      ],

      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Map App Journey Planner',
        home: MapScreen(),
      ),
    );
  } 
}

  