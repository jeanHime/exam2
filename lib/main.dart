import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Add any state management imports here
// ── Data models ─────────────────────────────────────────────────────────
class Article {
  final String id;
  final String title;
  final String author;
  final String preview;
  const Article({
    required this.id,
    required this.title,
    required this.author,
    required this.preview,
  });
}

class SaveResult {
  final String articleId;
  final bool saved;
  const SaveResult({required this.articleId, required this.saved});
}

// ── Mock data ────────────────────────────────────────────────────────────
final List<Article> mockArticles = [
  Article(
      id: 'a1',
      title: 'Getting started with async Dart',
      author: 'Jane Smith',
      preview: 'Futures, streams, and why they matter...'),
  Article(
      id: 'a2',
      title: 'Flutter performance tips for 2025',
      author: 'Tom Lee',
      preview: 'const widgets, RepaintBoundary, and more...'),
  Article(
      id: 'a3',
      title: 'Designing APIs that last',
      author: 'Priya Rao',
      preview: 'Versioning, pagination, and errorcontracts...'),
];
// ── Simulated API — do not modify ────────────────────────────────────────
// Succeeds ~80% of the time, fails ~20%.
Future<SaveResult> saveArticle(String articleId) async {
  await Future.delayed(const Duration(milliseconds: 800));
  if (DateTime.now().millisecondsSinceEpoch % 10 < 2) {
    throw Exception('Network error — please try again');
  }

  return SaveResult(articleId: articleId, saved: true);
}

// ── Your implementation ───────────────────────────────────────────────────
// TODO: Build ArticleCard and wire it into the list below.
// ── Riverpod State Management ────────────────────────────────────────────

// Represents the UI state of a single article's "Save" button
enum SaveStatus { idle, loading, saved, error }

class ArticleSaveNotifier extends StateNotifier<SaveStatus> {
  final String articleId;

  ArticleSaveNotifier(this.articleId) : super(SaveStatus.idle);

  Future<void> triggerSave() async {
    // Prevent overlapping concurrent API hits
    if (state == SaveStatus.loading || state == SaveStatus.saved) return;

    state = SaveStatus.loading;
    try {
      final result = await saveArticle(articleId);
      if (result.saved) {
        state = SaveStatus.saved;
      } else {
        state = SaveStatus.error;
      }
    } catch (e) {
      state = SaveStatus.error;
    }
  }
}

final articleSaveProvider = StateNotifierProvider.family<ArticleSaveNotifier, SaveStatus, String>((ref, articleId) {
  return ArticleSaveNotifier(articleId);
});

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Article Feed',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: Scaffold(
        appBar: AppBar(title: const Text('For You')),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: mockArticles.length,
          itemBuilder: (context, index) {
            return ArticleCard(article: mockArticles[index],);
          },
        ),
      ),
    );
  }
}

// ── ArticleCard Implementation ───────────────────────────────────────────
class ArticleCard extends ConsumerWidget {
  final Article article;

  const ArticleCard({super.key, required this.article});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saveStatus = ref.watch(articleSaveProvider(article.id));

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              article.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'By ${article.author}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              article.preview,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: _buildSaveButton(context, ref, saveStatus),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context, WidgetRef ref, SaveStatus status) {
    final notifier = ref.read(articleSaveProvider(article.id).notifier);

    switch (status) {
      case SaveStatus.loading:
        return const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        );

      case SaveStatus.saved:
        return TextButton.icon(
          onPressed: null, // Disabled when already saved
          icon: const Icon(Icons.check, color: Colors.green),
          label: const Text('Saved', style: TextStyle(color: Colors.green)),
        );

      case SaveStatus.error:
        return ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.errorContainer,
            foregroundColor: Theme.of(context).colorScheme.onErrorContainer,
          ),
          onPressed: () => notifier.triggerSave(),
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        );

      case SaveStatus.idle:
      default:
        return ElevatedButton.icon(
          onPressed: () => notifier.triggerSave(),
          icon: const Icon(Icons.bookmark_border),
          label: const Text('Save'),
        );
    }
  }
}