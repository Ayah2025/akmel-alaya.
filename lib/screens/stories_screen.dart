import 'package:material_ui/material_ui.dart';

import '../ayah_audio.dart';
import '../stories/story.dart';
import '../theme.dart';
import 'story_screen.dart';

/// The children's stories list.
class StoriesScreen extends StatelessWidget {
  final AyahPlayer audio;

  const StoriesScreen({super.key, required this.audio});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('قصص الأنبياء والصحابة')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final story in allStories)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () {
                          audio.stop();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  StoryScreen(story: story, audio: audio),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: kLine),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(17),
                                ),
                                child: AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: Image.asset(
                                    story.cover,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            story.title,
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: kGreen,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            story.subtitle,
                                            style: const TextStyle(
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${story.pages.length} صفحات',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_left,
                                      color: kGreen,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'حكايات من القرآن والسيرة، بصوت واضح وصور، من غير ما حد يشوف الأنبياء.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, height: 1.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
