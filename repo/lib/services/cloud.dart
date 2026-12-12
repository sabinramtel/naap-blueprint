import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Shared helpers for Cloud Firestore.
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
class Cloud {
  Cloud._();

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

  /// Sends something to the team: Help feedback (US-023) or a brand request
  /// (US-015). These go in shared collections the team reads in the Firebase
  /// console. Apps can add to them but never read them.
  static void sendToTeam(String collection, Map<String, dynamic> data) {
    final id = uid;
    if (id == null) return;
    final user = FirebaseAuth.instance.currentUser;
    Cloud.write(
      db.collection(collection).doc().set({
        ...data,
        'uid': id,
        'email': user?.email,
        'sentAt': FieldValue.serverTimestamp(),
      }),
      collection,
    );
  }

  /// Starts a write and returns at once. Firestore applies it to the phone's
  /// copy straight away, so the next read already sees it.
  static void write(Future<void> pending, String what) {
    pending.catchError((Object e) {
      debugPrint('Firestore write failed ($what): $e');
    });
  }

  /// Reads one document, falling back to the phone's copy when offline.
  /// Returns null when it doesn't exist or can't be read at all.
  static Future<Map<String, dynamic>?> read(DocumentReference<Map<String, dynamic>>? ref) async {
    if (ref == null) return null;
    try {
      return (await ref.get()).data();
    } catch (_) {
      try {
        return (await ref.get(const GetOptions(source: Source.cache))).data();
      } catch (e) {
        debugPrint('Firestore read failed (${ref.path}): $e');
        return null;
      }
    }
  }

  /// Runs a query, falling back to the phone's copy when offline.
  static Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> query(Query<Map<String, dynamic>>? q) async {
    if (q == null) return [];
    try {
      return (await q.get()).docs;
    } catch (_) {
      try {
        return (await q.get(const GetOptions(source: Source.cache))).docs;
      } catch (e) {
        debugPrint('Firestore query failed: $e');
        return [];
      }
    }
  }
}
