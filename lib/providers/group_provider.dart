import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Key for SharedPreferences
const String _selectedGroupKey = 'selected_dtek_group';

// All available groups
const List<String> availableGroups = [
  '1.1', '1.2', '2.1', '2.2', 
  '3.1', '3.2', '4.1', '4.2', 
  '5.1', '5.2', '6.1', '6.2'
];

class GroupState {
  final String selectedGroup;
  final bool isLoading;

  GroupState({required this.selectedGroup, this.isLoading = false});
  
  String get groupUrl => 'https://t.me/s/dp_dtek_${selectedGroup.replaceAll('.', '_')}';
}

class GroupNotifier extends Notifier<GroupState> {
  SharedPreferences? _prefs;

  @override
  GroupState build() {
    _loadSelectedGroup();
    // Default to '1.1' initially, will be overridden once prefs load
    return GroupState(selectedGroup: '1.1', isLoading: true);
  }

  Future<void> _loadSelectedGroup() async {
    _prefs = await SharedPreferences.getInstance();
    final savedGroup = _prefs?.getString(_selectedGroupKey);
    
    if (savedGroup != null && availableGroups.contains(savedGroup)) {
      state = GroupState(selectedGroup: savedGroup, isLoading: false);
    } else {
      state = GroupState(selectedGroup: '1.1', isLoading: false); // Default if none saved
    }
  }

  Future<void> setGroup(String group) async {
    if (availableGroups.contains(group)) {
      state = GroupState(selectedGroup: group, isLoading: false);
      await _prefs?.setString(_selectedGroupKey, group);
    }
  }
}

final groupProvider = NotifierProvider<GroupNotifier, GroupState>(() {
  return GroupNotifier();
});
