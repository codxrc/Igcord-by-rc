import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const IgcordApp());
}

class IgcordApp extends StatelessWidget {
  const IgcordApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Igcord',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF090909),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE1306C),
          brightness: Brightness.dark,
        ),
      ),
      home: const IgcordHome(),
    );
  }
}

class IgcordHome extends StatefulWidget {
  const IgcordHome({super.key});

  @override
  State<IgcordHome> createState() => _IgcordHomeState();
}

class _IgcordHomeState extends State<IgcordHome> {
  int selectedIndex = 0;

  File? background;
  String? musicName;

  final AudioPlayer player = AudioPlayer();

  bool musicPlaying = false;

  final List<String> pages = [
    'Home',
    'Explore',
    'Reels',
    'Messages',
    'Profile',
  ];

  Future<void> changeBackground() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (image != null) {
      setState(() {
        background = File(image.path);
      });
    }
  }

  Future<void> chooseMusic() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
    );

    if (result == null || result.files.single.path == null) {
      return;
    }

    final path = result.files.single.path!;

    await player.stop();

    await player.setReleaseMode(ReleaseMode.loop);

    await player.play(DeviceFileSource(path));

    setState(() {
      musicName = result.files.single.name;
      musicPlaying = true;
    });
  }

  Future<void> toggleMusic() async {
    if (musicPlaying) {
      await player.pause();

      setState(() {
        musicPlaying = false;
      });
    } else if (musicName != null) {
      await player.resume();

      setState(() {
        musicPlaying = true;
      });
    } else {
      await chooseMusic();
    }
  }

  Future<void> removeMusic() async {
    await player.stop();

    setState(() {
      musicName = null;
      musicPlaying = false;
    });
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Igcord',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        actions: [
          IconButton(
            onPressed: openCustomization,
            icon: const Icon(Icons.palette_outlined),
          ),
          IconButton(
            onPressed: toggleMusic,
            icon: Icon(
              musicPlaying ? Icons.pause : Icons.music_note,
            ),
          ),
        ],
      ),

      body: Stack(
        fit: StackFit.expand,
        children: [
          if (background != null)
            Image.file(
              background!,
              fit: BoxFit.cover,
            )
          else
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF171020),
                    Color(0xFF080808),
                    Color(0xFF25101D),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),

          Container(
            color: Colors.black.withOpacity(0.55),
          ),

          SafeArea(
            child: Column(
              children: [
                if (musicName != null)
                  Container(
                    margin: const EdgeInsets.all(12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.music_note),
                        const SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            musicName!,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        IconButton(
                          onPressed: toggleMusic,
                          icon: Icon(
                            musicPlaying
                                ? Icons.pause
                                : Icons.play_arrow,
                          ),
                        ),

                        IconButton(
                          onPressed: removeMusic,
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),

                Expanded(
                  child: buildPage(),
                ),
              ],
            ),
          ),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.black,
        selectedIndex: selectedIndex,

        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.video_library_outlined),
            label: 'Reels',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_outlined),
            label: 'DM',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget buildPage() {
    switch (selectedIndex) {
      case 0:
        return homePage();

      case 1:
        return const Center(
          child: Text('Explore'),
        );

      case 2:
        return const Center(
          child: Text('Reels'),
        );

      case 3:
        return messagesPage();

      case 4:
        return profilePage();

      default:
        return homePage();
    }
  }

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        const Text(
          'Stories',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 15),

        SizedBox(
          height: 90,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              story('Your story'),
              story('Alex'),
              story('Riya'),
              story('Sam'),
              story('Noah'),
            ],
          ),
        ),

        const SizedBox(height: 20),

        postCard('rc.frr', 'Welcome to Igcord!'),
        postCard('creator', 'Your style. Your experience.'),
      ],
    );
  }

  Widget story(String name) {
    return Container(
      width: 75,
      margin: const EdgeInsets.only(right: 10),
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFE1306C),
                width: 3,
              ),
            ),
            child: const Icon(
              Icons.person,
              size: 35,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            name,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget postCard(String username, String caption) {
    return Card(
      color: Colors.black.withOpacity(0.65),
      margin: const EdgeInsets.only(bottom: 20),

      child: Column(
        children: [
          ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.person),
            ),
            title: Text(username),
            trailing: const Icon(Icons.more_horiz),
          ),

          Container(
            height: 200,
            width: double.infinity,
            color: const Color(0xFF252030),
            child: const Icon(
              Icons.image,
              size: 70,
              color: Colors.white54,
            ),
          ),

          ListTile(
            leading: const Icon(Icons.favorite_border),
            title: Text(caption),
          ),
        ],
      ),
    );
  }

  Widget messagesPage() {
    return ListView(
      padding: const EdgeInsets.all(15),
      children: const [
        Text(
          'Messages',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),

        ListTile(
          leading: CircleAvatar(
            child: Icon(Icons.person),
          ),
          title: Text('Alex'),
          subtitle: Text('Hello!'),
        ),

        ListTile(
          leading: CircleAvatar(
            child: Icon(Icons.person),
          ),
          title: Text('Riya'),
          subtitle: Text('Photo sent'),
        ),

        SizedBox(height: 25),

        Text(
          'Message deleted',
          style: TextStyle(
            color: Colors.redAccent,
            fontWeight: FontWeight.bold,
          ),
        ),

        Text(
          'Deleted-message preview is supported only '
          'for messages recorded by Igcord itself.',
        ),
      ],
    );
  }

  Widget profilePage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          CircleAvatar(
            radius: 45,
            child: Icon(
              Icons.person,
              size: 45,
            ),
          ),

          SizedBox(height: 15),

          Text(
            'Igcord',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            'Developer Rc.frr',
            style: TextStyle(
              color: Colors.white60,
            ),
          ),
        ],
      ),
    );
  }

  void openCustomization() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF171717),

      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'IGCORD CUSTOMIZATION',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                ListTile(
                  leading: const Icon(Icons.image),
                  title: const Text('Change Background'),

                  onTap: () {
                    Navigator.pop(context);
                    changeBackground();
                  },
                ),

                ListTile(
                  leading: const Icon(Icons.music_note),
                  title: const Text('Choose Background Music'),

                  onTap: () {
                    Navigator.pop(context);
                    chooseMusic();
                  },
                ),

                ListTile(
                  leading: const Icon(Icons.restore),
                  title: const Text('Reset Background'),

                  onTap: () {
                    Navigator.pop(context);

                    setState(() {
                      background = null;
                    });
                  },
                ),

                const SizedBox(height: 10),

                const Text(
                  'Developer Rc.frr',
                  style: TextStyle(
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
