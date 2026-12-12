import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/proximity_service.dart';
import '../../companies/presentation/companies_tab.dart';
import '../../favourites/presentation/favourites_tab.dart';
import '../../hotels/presentation/hotels_tab.dart';
import '../../places/logic/places_cubit.dart';
import '../../plan/presentation/plan_tab.dart';
import 'home_tab.dart';

/// The main screen after login, with the bottom bar:
/// Home, Companies, Hotels, Plan, Favourites (Flutter Basics - Session 6).
/// Settings opens from the gear button on the Home tab.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _homeTab = 0;
  static const int _hotelsTab = 2;

  int _index = _homeTab;

  void _goTo(int index) => setState(() => _index = index);

  @override
  void initState() {
    super.initState();
    _watchPlaces(context.read<PlacesCubit>().state);
  }

  /// Gives every place in the chosen country to the "near a place" alerts.
  /// The list comes from PlacesCubit, which already loaded it, so the app does
  /// not read the same country from Firestore a second time.
  void _watchPlaces(PlacesState state) {
    if (state is! PlacesLoaded) return;
    context.read<ProximityService>().setPlaces(state.all);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PlacesCubit, PlacesState>(
      listener: (_, state) => _watchPlaces(state),
      child: _buildScaffold(),
    );
  }

  Widget _buildScaffold() {
    return Scaffold(
      // IndexedStack keeps each tab's scroll position when switching tabs.
      body: IndexedStack(
        index: _index,
        children: [
          const HomeTab(),
          const CompaniesTab(),
          const HotelsTab(),
          PlanTab(onOpenHotels: () => _goTo(_hotelsTab)),
          FavouritesTab(onExplore: () => _goTo(_homeTab)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.luggage_outlined),
            selectedIcon: Icon(Icons.luggage_rounded),
            label: 'Companies',
          ),
          NavigationDestination(
            icon: Icon(Icons.hotel_outlined),
            selectedIcon: Icon(Icons.hotel_rounded),
            label: 'Hotels',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note_rounded),
            label: 'Plan',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favourites',
          ),
        ],
      ),
    );
  }
}
