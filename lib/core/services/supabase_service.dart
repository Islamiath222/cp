import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://panuwfwqaidpireabtta.supabase.co';
const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBhbnV3ZndxYWlkcGlyZWFidHRhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg2Njg2NjgsImV4cCI6MjA5NDI0NDY2OH0.I8zx0Ur8jFtCPY8BO-5QClC_pjPoeZusVpq2Now1-rU';

SupabaseClient get supabase => Supabase.instance.client;
