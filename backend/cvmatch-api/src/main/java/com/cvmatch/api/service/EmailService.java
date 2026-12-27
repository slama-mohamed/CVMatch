package com.cvmatch.api.service;

import jakarta.mail.MessagingException;
import jakarta.mail.internet.MimeMessage;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.MailPreparationException;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

@Service
public class EmailService {

    private final JavaMailSender mailSender;
    private final String from;

    public EmailService(
            JavaMailSender mailSender,
            @Value("${cvmatch.mail.from}") String from) {

        this.mailSender = mailSender;
        this.from = from;
    }

    public void sendPasswordResetCode(
            String to, String code, long validMinutes) {

        String text = """
                Hello,

                We received a request to reset your CVMatch password.

                Your verification code is: %s

                This code expires in %d minutes and can be used only once.
                If you did not request this, you can ignore this email. Your password will not change.

                The CVMatch team
                """.formatted(code, validMinutes);

        String html = """
                <div style="font-family:Arial,sans-serif;max-width:480px;margin:auto;color:#172033">
                  <h2 style="color:#2563EB">Reset your password</h2>
                  <p>Hello,</p>
                  <p>We received a request to reset your CVMatch password. Your verification code is:</p>
                  <p style="font-size:32px;font-weight:bold;letter-spacing:8px;text-align:center;background:#EAF1FF;border-radius:12px;padding:16px">%s</p>
                  <p>This code expires in %d minutes and can be used only once.</p>
                  <p style="color:#64748B;font-size:13px">If you did not request this, you can ignore this email. Your password will not change.</p>
                  <p>The CVMatch team</p>
                </div>
                """.formatted(code, validMinutes);

        try {
            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper =
                    new MimeMessageHelper(message, true, "UTF-8");

            helper.setFrom(from);
            helper.setTo(to);
            helper.setSubject("Your CVMatch password reset code");
            helper.setText(text, html);

            mailSender.send(message);

        } catch (MessagingException e) {
            throw new MailPreparationException(e);
        }
    }
}
