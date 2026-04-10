import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/memo.dart';
import '../services/database_service.dart';
import '../services/file_service.dart';

final databaseServiceProvider = Provider<DatabaseService>(
  (_) => DatabaseService(),
);

final fileServiceProvider = Provider<FileService>(
  (_) => FileService(),
);

class MemoListNotifier extends AsyncNotifier<List<Memo>> {
  DatabaseService get _db => ref.read(databaseServiceProvider);

  @override
  Future<List<Memo>> build() async {
    return _db.getAllMemos();
  }

  Future<void> addMemo(Memo memo) async {
    await _db.insertMemo(memo);
    state = AsyncData([memo, ...state.requireValue]);
  }

  Future<void> updateMemo(Memo memo) async {
    await _db.updateMemo(memo);
    state = AsyncData(
      state.requireValue.map((m) => m.id == memo.id ? memo : m).toList(),
    );
  }

  Future<void> deleteMemo(String id) async {
    final fileService = ref.read(fileServiceProvider);
    final memo = state.requireValue.firstWhere((m) => m.id == id);
    await _db.deleteMemo(id);
    await fileService.deleteFile(memo.audioPath);
    await fileService.deleteFile(memo.ttsAudioPath);
    state = AsyncData(state.requireValue.where((m) => m.id != id).toList());
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _db.getAllMemos());
  }
}

final memoListProvider =
    AsyncNotifierProvider<MemoListNotifier, List<Memo>>(
  MemoListNotifier.new,
);

final searchQueryProvider = StateProvider<String>((ref) => '');

final filteredMemosProvider = Provider<List<Memo>>((ref) {
  final memosAsync = ref.watch(memoListProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();
  return memosAsync.when(
    data: (memos) {
      if (query.isEmpty) return memos;
      return memos.where((m) {
        return m.title.toLowerCase().contains(query) ||
            (m.transcript?.toLowerCase().contains(query) ?? false);
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
