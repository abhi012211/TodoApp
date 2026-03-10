import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/responsive_layout.dart';
import 'task_list_screen.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const TaskListScreen(),
    const AddTaskScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Use Future.microtask to delay the task loading
    Future.microtask(() {
      _loadTasks();
    });
  }

  Future<void> _loadTasks() async {
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      await context.read<TaskProvider>().fetchTasks(user.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: _buildMobileLayout(),
      tablet: _buildTabletLayout(),
      desktop: _buildDesktopLayout(),
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentIndex == 0 ? 'My Tasks' : 'Add Task'),
        actions: [
          if (_currentIndex == 0) ...[
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: _showSearchDialog,
            ),
            PopupMenuButton<String>(
              onSelected: _handleMenuSelection,
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'all',
                  child: Text('All Tasks'),
                ),
                const PopupMenuItem(
                  value: 'completed',
                  child: Text('Completed'),
                ),
                const PopupMenuItem(
                  value: 'pending',
                  child: Text('Pending'),
                ),
                const PopupMenuItem(
                  value: 'sort_date',
                  child: Text('Sort by Date'),
                ),
                const PopupMenuItem(
                  value: 'sort_title',
                  child: Text('Sort by Title'),
                ),
              ],
            ),
          ],
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _showLogoutDialog,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadTasks,
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Tasks',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'Add',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                setState(() {
                  _currentIndex = 1;
                });
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildTabletLayout() {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentIndex == 0 ? 'My Tasks' : 'Add Task'),
        actions: [
          if (_currentIndex == 0) ...[
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: _showSearchDialog,
            ),
            PopupMenuButton<String>(
              onSelected: _handleMenuSelection,
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'all',
                  child: Text('All Tasks'),
                ),
                const PopupMenuItem(
                  value: 'completed',
                  child: Text('Completed'),
                ),
                const PopupMenuItem(
                  value: 'pending',
                  child: Text('Pending'),
                ),
                const PopupMenuItem(
                  value: 'sort_date',
                  child: Text('Sort by Date'),
                ),
                const PopupMenuItem(
                  value: 'sort_title',
                  child: Text('Sort by Title'),
                ),
              ],
            ),
          ],
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _showLogoutDialog,
          ),
        ],
      ),
      body: Row(
        children: [
          // Navigation Rail
          NavigationRail(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            extended: false,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.list),
                label: Text('Tasks'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.add),
                label: Text('Add'),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          // Main Content
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadTasks,
              child: _screens[_currentIndex],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _showSearchDialog,
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuSelection,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Text('All Tasks'),
              ),
              const PopupMenuItem(
                value: 'completed',
                child: Text('Completed'),
              ),
              const PopupMenuItem(
                value: 'pending',
                child: Text('Pending'),
              ),
              const PopupMenuItem(
                value: 'sort_date',
                child: Text('Sort by Date'),
              ),
              const PopupMenuItem(
                value: 'sort_title',
                child: Text('Sort by Title'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _showLogoutDialog,
          ),
        ],
      ),
      body: Row(
        children: [
          // Side Navigation
          SizedBox(
            width: 250,
            child: NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              extended: true,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.list),
                  label: Text('My Tasks'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.add),
                  label: Text('Add Task'),
                ),
              ],
            ),
          ),
          const VerticalDivider(thickness: 1, width: 1),
          // Main Content
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadTasks,
              child: _screens[_currentIndex],
            ),
          ),
        ],
      ),
    );
  }

  void _handleMenuSelection(String value) {
    final taskProvider = context.read<TaskProvider>();
    
    switch (value) {
      case 'all':
      case 'completed':
      case 'pending':
        taskProvider.filterTasks(value);
        break;
      case 'sort_date':
        taskProvider.sortTasksByDate();
        break;
      case 'sort_title':
        taskProvider.sortTasksByTitle();
        break;
    }
  }

  void _showSearchDialog() {
    final searchController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Tasks'),
        content: TextField(
          controller: searchController,
          decoration: const InputDecoration(
            hintText: 'Enter search term...',
            prefixIcon: Icon(Icons.search),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (searchController.text.isNotEmpty) {
                Navigator.of(context).pop();
                _performSearch(searchController.text);
              }
            },
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  Future<void> _performSearch(String query) async {
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      final taskProvider = context.read<TaskProvider>();
      final searchResults = await taskProvider.searchTasks(user.uid, query);
      
      // Show search results
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Search Results for "$query"'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: searchResults.isEmpty
                ? const Center(child: Text('No tasks found'))
                : ListView.builder(
                    itemCount: searchResults.length,
                    itemBuilder: (context, index) {
                      final task = searchResults[index];
                      return ListTile(
                        title: Text(task.title),
                        subtitle: Text(task.description),
                        trailing: Icon(
                          task.isCompleted ? Icons.check_circle : Icons.circle_outlined,
                          color: task.isCompleted ? Colors.green : Colors.grey,
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await context.read<AuthProvider>().signOut();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
