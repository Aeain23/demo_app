import 'package:demo_app/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:demo_app/widgets/item_card.dart';
import 'package:demo_app/widgets/item_skeleton.dart';
import 'package:demo_app/providers/item_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_){
    ref.read(itemNotifierProvider.notifier).loadItems();
    });

    _scrollController.addListener(() {
      final state = ref.read(itemNotifierProvider);
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !state.isLoading &&
          state.hasMore) {
        ref.read(itemNotifierProvider.notifier).loadItems();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(itemNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text("Titan Demo"), actions: [
        IconButton(icon: const Icon(Icons.logout), onPressed: (){
          ref.read(authProvider.notifier).logout();
          Navigator.pushReplacementNamed(context,'/login');
        },)
      ],),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(itemNotifierProvider.notifier).loadItems(refresh: true),
        child: state.items.isEmpty && state.isLoading
            ? ListView.builder(
                itemCount: 3,
                itemBuilder: (_, _) => const ItemSkeleton(),
              ):
              state.items.isEmpty
              ? Center(
                  child: state.hasError
                      ? TextButton(
                          onPressed: () => ref.read(itemNotifierProvider.notifier).loadItems(refresh: true),
                          child: const Text(
                            "Server Error. Tap to Retry.",
                            style: TextStyle(color: Colors.teal)),
                          
                        )
                      : 
                      TextButton(
                          onPressed: () => ref.read(itemNotifierProvider.notifier).loadItems(refresh: true),
                          child: const Text(
                            "No data available. Tap Again.",
                            style: TextStyle(color: Colors.teal)),
                          
                      )
                )
            : ListView.builder(
                itemCount: state.items.length + 1,
                itemBuilder: (context, index) {
                  if (index == state.items.length) {
                    if (state.isLoading) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    } else if (state.hasMore) {
                      return TextButton(
                        onPressed: () =>
                            ref.read(itemNotifierProvider.notifier).loadItems(),
                        child: const Text("Load More"),
                      );
                    } else {
                      return  Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: 
                            
                          Text(
                         "No more data",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      );
                    }
                  }
                  return ItemCard(item: state.items[index]);
                },
              ),
      ),
    );
  }
}
