import 'package:demo_app/models/items.dart';

class ItemState {
  final List<Item> items;
  final bool isLoading;
  final bool hasMore;
  final bool hasError;
  final int page;
 

  ItemState({
    required this.items,
    required this.isLoading,
    required this.hasMore,
    required this.hasError,
    required this.page,
   
  });

  factory ItemState.initial() {
    return ItemState(
      items: [],
      isLoading: false,
      hasMore: true,
      hasError: false,
      page: 1,
   
    );
  }

  ItemState copyWith({
    List<Item>? items,
    bool? isLoading,
    bool? hasMore,
    bool? hasError,
    int? page,
  }) {
    return ItemState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      hasMore: hasMore ?? this.hasMore,
      hasError: hasError ?? this.hasError,
      page: page ?? this.page,
    );
  }
}
