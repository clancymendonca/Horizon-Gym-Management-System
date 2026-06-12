import "package:mailer/mailer.dart" as mailer;
import "package:mailer/smtp_server.dart";

import "../config/env.dart";

class EmailService {
  /// Whether SMTP delivery is configured via environment variables.
  bool get isConfigured => Env.smtpHost.trim().isNotEmpty && Env.smtpFrom.trim().isNotEmpty;

  SmtpServer _smtpServer() {
    return SmtpServer(
      Env.smtpHost,
      port: Env.smtpPort,
      username: Env.smtpUsername.isEmpty ? null : Env.smtpUsername,
      password: Env.smtpPassword.isEmpty ? null : Env.smtpPassword,
      ssl: Env.smtpSsl,
      allowInsecure: !Env.smtpSsl,
    );
  }

  /// Sends a plain-text email. Throws on delivery failure.
  Future<void> send({
    required String to,
    required String subject,
    required String body,
  }) async {
    final message = mailer.Message()
      ..from = mailer.Address(Env.smtpFrom, Env.smtpFromName)
      ..recipients.add(to)
      ..subject = subject
      ..text = body;
    await mailer.send(message, _smtpServer());
  }
}
