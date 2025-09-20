// email_service.dart
import 'package:intl/intl.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

class EmailService {
  static final String _smtpUsername = 'ungms-wm22@student.tarc.edu.my';
  static final String _smtpPassword = 'jindspdwjjxlhvsc';
  static final String _fromEmail = 'ungms-wm22@student.tarc.edu.my';
  static final String _fromName = 'Workshop Manager';

  static final SmtpServer _smtpServer = gmail(_smtpUsername, _smtpPassword);

  static Future<bool> sendJobAssignmentEmail({
    required String toEmail,
    required String mechanicName,
    required String jobType,
    required String jobDescription,
    required List<String> mechanicNames,
    required DateTime assignDateTime,
    bool isReassign = false,
    String reassignNotes = '',
  }) async {
    try {
      final message = Message()
        ..from = Address(_fromEmail, _fromName)
        ..recipients.add(toEmail)
        ..subject = isReassign
            ? 'Job Reassignment Notice'
            : 'New Job Assignment'
        ..html = _buildEmailContent(
          mechanicName: mechanicName,
          jobType: jobType,
          jobDescription: jobDescription,
          mechanicNames: mechanicNames,
          assignDateTime: assignDateTime,
          isReassign: isReassign,
          reassignNotes: reassignNotes,
        );

      try {
        // Send the email
        final sendReport = await send(message, _smtpServer);
        // If send() does not throw, consider email sent
        return true;
      } catch (e) {
        print('Email sending failed: $e');
        return false;
      }
    } catch (e) {
      print('Email sending failed: $e');
      return false;
    }
  }

  static String _buildEmailContent({
    required String mechanicName,
    required String jobType,
    required String jobDescription,
    required List<String> mechanicNames,
    required DateTime assignDateTime,
    required bool isReassign,
    String reassignNotes = '',
  }) {
    // Format the date and time with AM/PM
    final formattedDate = DateFormat('dd MMM yyyy').format(assignDateTime);
    final formattedTime = DateFormat('hh:mm a').format(assignDateTime);
    final formattedDateTime = '$formattedDate at $formattedTime';

    String reassignNotesSection = '';
    if (isReassign && reassignNotes.isNotEmpty) {
      reassignNotesSection =
          '''
        <div class="job-detail">
          <span class="job-label">Reassignment Notes:</span> $reassignNotes
        </div>
      ''';
    }

    return '''
    <!DOCTYPE html>
    <html>
    <head>
      <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { background-color: #f8f9fa; padding: 20px; text-align: center; }
        .content { padding: 20px; background-color: #fff; }
        .footer { padding: 20px; text-align: center; font-size: 12px; color: #666; }
        .job-detail { margin-bottom: 10px; }
        .job-label { font-weight: bold; color: #2c5282; }
      </style>
    </head>
    <body>
      <div class="container">
        <div class="header">
          <h2>${isReassign ? 'Job Reassignment' : 'New Job Assignment'}</h2>
        </div>
        <div class="content">
          <p>Hi ${mechanicName},</p>
          <p>${isReassign ? 'A job has been reassigned to you' : 'Here is your new job assignment'}:</p>
          
          <div class="job-detail">
            <span class="job-label">Job Type:</span> $jobType
          </div>
          <div class="job-detail">
            <span class="job-label">Job Description:</span> $jobDescription
          </div>
          <div class="job-detail">
            <span class="job-label">Mechanics Involved:</span> ${mechanicNames.join(', ')}
          </div>
          <div class="job-detail">
            <span class="job-label">Job Assign Date and Time:</span> $formattedDateTime
          </div>
           $reassignNotesSection
          <p>Please take notice and proceed accordingly.</p>
        </div>
        <div class="footer">
          <p>This is an automated message. Please do not reply to this email.</p>
        </div>
      </div>
    </body>
    </html>
    ''';
  }
}
