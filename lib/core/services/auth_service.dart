import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/models.dart';
import 'supabase_service.dart';

class AuthService {
  User? get currentUser => supabase.auth.currentUser;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  }) async {
    final roleStr = role == UserRole.craftsman ? 'craftsman' : 'customer';

    final response = await supabase.auth.signUp(
      email: email,
      password: password,
      data: {'name': name, 'role': roleStr},
    );

    final user = response.user;
    if (user == null) throw Exception('Sign up failed — please try again.');

    // Upsert so this is idempotent if a trigger already created the row
    await supabase.from('users').upsert({
      'id': user.id,
      'name': name,
      'email': email,
      'role': roleStr,
      'photo_url': '',
      'location_name': '',
      'rating_average': 0.0,
      'rating_count': 0,
      'onboarding_step': 0,
      'skills': [],
    });

    return response;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) =>
      supabase.auth.signInWithPassword(email: email, password: password);

  Future<void> signOut() => supabase.auth.signOut();

  Future<void> resetPassword(String email) =>
      supabase.auth.resetPasswordForEmail(email);
}
