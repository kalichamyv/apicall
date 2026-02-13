import 'package:flutter/material.dart';
import 'package:vktodotest1/model/user_data_model.dart';
import 'package:vktodotest1/screens/get_method_listview.dart';
import '../service/api_service.dart';
import 'post_method.dart';
import 'history_screen.dart';

class MyHomeScreen extends StatefulWidget {
  const MyHomeScreen({super.key});

  @override
  State<MyHomeScreen> createState() => _MyHomeScreenState();
}

class _MyHomeScreenState extends State<MyHomeScreen> {

  int _page = 1;
  final int _limit = 5; /// page loading
  bool _isLoadingMore = false;
  bool _hasMore = true;

  final ScrollController _scrollController = ScrollController();
  int _currentIndex = 0; /// navigate

  late Future<List<FetchUserData>>
  futureData; // 3 storing the fetch data in the list and showing the model to the data

  final TextEditingController searchController = TextEditingController();

  List<FetchUserData> allData = []; /// all data in the list
  List<FetchUserData> filteredData = []; /// search using the title of the list

  int? selectedUserId; /// short list the user id

  final ApiService fetchData =
      ApiService(); //1 fetch data customised name and api server is class name

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    futureData = fetchData.getDataFromAPI(
      page: _page,
      limit: _limit,
    ); // 2 call the fetch data
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        loadMoreData();
      }
    });
  }

  Future<void> loadMoreData() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;    /// if any one conditions get false loading more became true page ++
    _page++;

    final newData = await fetchData.getDataFromAPI(page: _page, limit: _limit);/// and again it will load and display the 5 list

    setState(() {
      if (newData.length < _limit) { /// if user is scrolled 4 has more is still false only it became true length = limit
        _hasMore = false;
      }

      allData.addAll(newData);
      filteredData = List.from(allData);
      _isLoadingMore = false;
    });
  }

  List<int> getUserIds() {
    return allData
        .map((e) => e.userId)
        /// MAP WILL TAKE SOMETHING FROM THE LIST WHICH IS USERID
        .toSet()
        ///REMOVE DUPLICATE VALUES
        .toList()
      /// PUT THEM IN LIST
      ..sort();

    ///ARRANGE THEM IN LIST ORDER
  }

  //  ADDED: filter by userId
  void filterByUserId(int? userId) {
    setState(() {
      selectedUserId = userId;

      if (userId != null) {
        /// IT SHOWS ALL LIST WHEN THE USER ID WAS NOT SELECTED
        filteredData = allData.where((item) => item.userId == userId).toList();
      } else {
        filteredData = allData;
        /// IT WILL DISPLAY USER SELECTED ID MATCH TO USER ID AND IT WILL DISPLAY IT
      }
    });
  }

  Column _homeView() {
    return Column(
      children: [
        _searchBar(),
        Expanded(
          child: FutureBuilder<List<FetchUserData>>(
            future: futureData,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.red),
                );
              }

              if (snapshot.hasError) {
                return Center(child: Text(snapshot.error.toString()));
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No data found'));
              }

              if (allData.isEmpty) {
                allData = snapshot.data!;
                filteredData = List.from(allData);
                return const SizedBox();
              }

              return ListView.separated(
                controller: _scrollController,
                itemCount: filteredData.length,
                separatorBuilder: (context, index) => const SizedBox(height: 6),
                itemBuilder: (context, index) {
                  final user = filteredData[index];
                  return Card(
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      title: Text(
                        user.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.arrow_forward_ios, size: 16),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailsPage(
                                title: user.title,
                                body: user.body,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
 Widget _searchBar() {
    final userIds = getUserIds();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: searchController,
              cursorHeight: 30,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                suffixIcon: const Icon(Icons.search, color: Colors.grey),
                labelText: 'Search',
              ),
              onChanged: (value) {
                setState(() {
                  if (value.isEmpty) {
                    filteredData = allData;
                  } else {
                    filteredData = allData
                        .where(
                          (item) => item.title.toLowerCase().contains(
                            value.toLowerCase(),
                          ),
                        )
                        .toList();
                  }
                });
              },
            ),
          ),

          const SizedBox(width: 8),

          // ARROW ICON DROPDOWN
          DropdownButton<int?>(
            /// int? WHICH MEANS NULL OR int VALUE
            value: selectedUserId,
            elevation: 10,
            borderRadius: BorderRadius.circular(5),
            dropdownColor: Colors.grey.shade100,
            underline: const SizedBox(),
            hint: const Icon(Icons.arrow_drop_down),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('All Users', selectionColor: Colors.grey),
              ),
              ...userIds.map(
                (id) =>
                    DropdownMenuItem<int?>(value: id, child: Text('User $id')),
              ),
            ],
            onChanged: filterByUserId,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API + FLUTTER'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [_homeView(), HistoryPage()],
      ),
      backgroundColor: Colors.grey.shade100,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        shape: const CircleBorder(side: BorderSide(color: Colors.green)),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPostPage()),
          );
        },
        child: const Text('+',),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
        ],
      ),
    );
  }
}
