import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// The base of the repo layer: shared Firestore access for every other repo.
///
/// The repo files in lib/repo are the only place that talks to Firebase.
/// Services and screens call the repos, so swapping or testing the backend
/// only touches this folder.
///
/// Everything a person saves lives under their own folder, users/{uid}:
///
///   users/{uid}                              name, email, profile
///   users/{uid}/people/me                    current measurements
///   users/{uid}/people/me/scans/{scanId}     scan history
///   users/{uid}/notifications/{id}           notifications
///   feedback/{id}, brandRequests/{id}        sent to the team (write only)
///
/// The security rules in firestore.rules only let a signed-in person read and
/// write their own folder, so nobody can see another account's data.
///
/// Firestore keeps a copy on the phone, so the app still works offline and
/// sends changes when the connection comes back. Because of that, writes are
/// not awaited: an awaited write would wait until the phone is online again.
class FirebaseRepo {
  FirebaseRepo._();

  static FirebaseFirestore get db => FirebaseFirestore.instance;

  /// The signed-in account, or null before login.
  static String? get uid => FirebaseAuth.instance.currentUser?.uid;

  /// users/{uid}. Null when nobody is signed in, so callers can skip quietly.
  static DocumentReference<Map<String, dynamic>>? userDoc() {
    final id = uid;
    return id == null ? null : db.collection('users').doc(id);
  }

  /// users/{uid}/people/{owner}. Sprint 3 only uses 'me'.
  static DocumentReference<Map<String, dynamic>>? person(String owner) =>
      userDoc()?.collection('people').doc(owner);

  /// Starts a write and returns at once. Firestore applies it to the phone's
  /// copy straight away, so the next read already sees it.
  static void write(Future<void> pending, String what) {
    pending.then<void>((_) {}, onError: (Object e) {
      debugPrint('Firestore write failed ($what): $e');
    });
  }

  /// How long a read waits for the server before using the phone's copy.
  static const Duration serverWait = Duration(seconds: 4);

  /// Paths already refreshed from the server since the app opened. A HashSet,
  /// so the check is O(1), and each path is fetched from the server at most
  /// once per session instead of on every screen.
  static final Set<String> _refreshed = <String>{};

  /// Reads one document. Cache first, so a read the phone already has takes a
  /// few milliseconds instead of a network round trip:
  ///
  /// 1. The phone's copy, which already includes our own unsent writes.
  ///    A background fetch from the server then updates that copy once, so
  ///    changes made on another phone show up on the next read.
  /// 2. Not on the phone yet (first login on this phone): the server, waiting
  ///    at most [serverWait] so a slow connection can't freeze a button.
  ///
  /// Returns null when the document doesn't exist or can't be read.
  static Future<Map<String, dynamic>?> read(DocumentReference<Map<String, dynamic>>? ref) async {
    if (ref == null) return null;
    try {
      final cached = await ref.get(const GetOptions(source: Source.cache));
      _refreshOnce(ref.path, () => ref.get(const GetOptions(source: Source.server)));
      return cached.data();
    } catch (_) {
      // Not on the phone yet.
    }
    try {
      final snap = await ref.get(const GetOptions(source: Source.server)).timeout(serverWait);
      _refreshed.add(ref.path);
      return snap.data();
    } catch (e) {
      debugPrint('Firestore read failed (${ref.path}): $e');
      return null;
    }
  }

  /// Reads one document from the server, for the rare screen that must see a
  /// change made somewhere else right now (a shop approved by the team).
  /// Falls back to the phone's copy when offline.
  static Future<Map<String, dynamic>?> readFresh(DocumentReference<Map<String, dynamic>> ref) async {
    try {
      final snap = await ref.get(const GetOptions(source: Source.server)).timeout(serverWait);
      _refreshed.add(ref.path);
      return snap.data();
    } catch (_) {
      return read(ref);
    }
  }

  /// Runs a query, cache first like [read]. [key] names the query for the
  /// once-per-session refresh; the collection path is a good key.
  ///
  /// An empty answer from the phone can mean "nothing saved" or "never
  /// fetched", so an empty cache still asks the server once.
  /// [fresh] skips the phone's copy, for deletes that must see every document.
  static Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> query(
    Query<Map<String, dynamic>>? q, {
    required String key,
    bool fresh = false,
  }) async {
    if (q == null) return [];
    if (!fresh) {
      try {
        final cached = await q.get(const GetOptions(source: Source.cache));
        if (cached.docs.isNotEmpty || _refreshed.contains(key)) {
          _refreshOnce(key, () => q.get(const GetOptions(source: Source.server)));
          return cached.docs;
        }
      } catch (_) {
        // Nothing on the phone yet.
      }
    }
    try {
      final snap = await q.get(const GetOptions(source: Source.server)).timeout(serverWait);
      _refreshed.add(key);
      return snap.docs;
    } catch (e) {
      debugPrint('Firestore query failed ($key): $e');
      return [];
    }
  }

  /// Starts one background fetch for [key] per session. The result goes into
  /// the phone's copy, which the next read picks up.
  static void _refreshOnce(String key, Future<Object?> Function() fetch) {
    if (!_refreshed.add(key)) return; // add returns false when it was already there
    // then(onError:) rather than catchError: the real future holds a snapshot,
    // and catchError's handler would have to return one too.
    fetch().then<void>((_) {}, onError: (Object e) {
      _refreshed.remove(key); // try again next time
      debugPrint('Firestore refresh failed ($key): $e');
    });
  }

  /// Forgets which paths were refreshed. Called on log out, so the next
  /// account starts clean.
  static void reset() => _refreshed.clear();
}
