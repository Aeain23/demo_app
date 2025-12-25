import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:demo_app/models/item_state.dart';
import 'package:demo_app/services/api_service.dart';

final itemNotifierProvider = StateNotifierProvider<ItemNotifier, ItemState>(
  (ref) => ItemNotifier(),
);

class ItemNotifier extends StateNotifier<ItemState> {
  final ApiService apiService = ApiService();
  ItemNotifier() : super(ItemState.initial());
  Future<void> loadItems({bool refresh = false}) async {
    if (state.isLoading) return;

    if (refresh && state.page == 1) {
      state = ItemState.initial(); // Reset pagination state
    } else if (!state.hasMore) {
      return;
    }
    state = state.copyWith(isLoading: true);
    try {
      final newItems = await apiService.fetchPaginatedItems(state.page);

      if (newItems.isEmpty) {
        state = state.copyWith(isLoading: false, hasMore: false);
      } else {
        state = state.copyWith(
          isLoading: false,
          page: state.page + 1,
          items: [...state.items, ...newItems],
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, hasError: true);
    }
  }
}
