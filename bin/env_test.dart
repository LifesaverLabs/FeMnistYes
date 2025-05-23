import 'dart:io';

void main() {
  final envFile = File('.env');
  // print('Env file exists? ${envFile.existsSync()}');

  if (envFile.existsSync()) {
    final contents = envFile.readAsStringSync();
    // print('Contents of .env:\n$contents');
  }
}
