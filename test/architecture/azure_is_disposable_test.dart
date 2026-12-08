import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// ADR-024 term 3: nothing may depend on the Azure spike (#170).
///
/// The ADR wrote its own test down and left it as a sentence:
///
/// > The suite runs with no `RemoteFiles` at all, and every feature passes.
/// > If a test ever needs Azure to be present, term 3 has been broken.
///
/// That was true on the day it was written and nothing ran it for six
/// weeks. The credit it was hedging against lapses on 9 December, which is
/// the one day the answer matters, so it runs now.
///
/// Reading the source rather than the behaviour is deliberate. "Delete it
/// and see" is the honest test and cannot be a test — the suite cannot
/// delete its own files. What it can do is refuse the thing that would make
/// the deletion fail: a reference from somewhere the spike is not allowed
/// to reach.
void main() {
  /// Where the spike is allowed to exist.
  const String seam = 'lib/src/data/sources/remote/';

  /// The one suite that may name it, because it tests it.
  const String itsOwnTest = 'test/data/remote_files_test.dart';

  /// Said plainly so a failure explains itself.
  const Set<String> names = <String>{'RemoteFiles', 'AzureFiles', 'azure'};

  List<File> dartFilesIn(String directory) =>
      Directory(directory)
          .listSync(recursive: true)
          .whereType<File>()
          .where((File f) => f.path.endsWith('.dart'))
          .toList();

  /// Which forbidden names [file] mentions.
  Set<String> mentionsIn(File file) {
    final String source = file.readAsStringSync().toLowerCase();
    return <String>{
      for (final String name in names)
        if (source.contains(name.toLowerCase())) name,
    };
  }

  test('nothing in the app reaches for Azure outside its own seam', () {
    final Map<String, Set<String>> offenders = <String, Set<String>>{};

    for (final File file in dartFilesIn('lib')) {
      if (file.path.contains(seam)) {
        continue;
      }
      final Set<String> found = mentionsIn(file);
      if (found.isNotEmpty) {
        offenders[file.path] = found;
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'ADR-024 term 3: if the credit lapses the Function is gone, and '
          'the app must behave exactly as it does today. Anything here '
          'makes that false.',
    );
  });

  test('and no test needs it to be present', () {
    final Map<String, Set<String>> offenders = <String, Set<String>>{};

    for (final File file in dartFilesIn('test')) {
      final String path = file.path;
      if (path.endsWith(itsOwnTest.split('/').last) && path.contains('data/')) {
        continue;
      }
      if (path.endsWith('azure_is_disposable_test.dart')) {
        continue;
      }
      final Set<String> found = mentionsIn(file);
      if (found.isNotEmpty) {
        offenders[path] = found;
      }
    }

    expect(
      offenders,
      isEmpty,
      reason:
          'ADR-024: "If a test ever needs Azure to be present, term 3 '
          'has been broken."',
    );
  });

  test('the seam it is allowed to live in still exists', () {
    // Otherwise the two tests above pass by having nothing to find, which
    // is this project's oldest mistake.
    expect(File('${seam}remote_files.dart').existsSync(), isTrue);
    expect(File('${seam}azure_files.dart').existsSync(), isTrue);
    expect(File(itsOwnTest).existsSync(), isTrue);
  });

  test('and the composition root has never heard of it', () {
    // The narrowest statement of term 3: `main.dart` wires the app
    // together, so if Azure is not named there, no screen can be holding
    // one.
    expect(mentionsIn(File('lib/main.dart')), isEmpty);
  });
}
