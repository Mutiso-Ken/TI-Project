codeunit 50090 Notifications
{
    trigger OnRun()
    begin

    end;


    procedure fnSendemail(recipientName: Text;
    subject: Text;
    body: text;
    recipientEmail: Text;
    addCC: Text;
    addBcc: text;
    hasAttachment: Boolean;
    attachmentName: Text;
    attachmentType: Text;
    attachmentBase64: Text;
    Scenario: Enum "Email Scenario"
) res: Text
    var
        Companyinforec: Record "Company Information";
        CuEmail: Codeunit Email;
        CuEmailMessage: Codeunit "Email Message";
        EmailReceipientType: Enum "Email Recipient Type";
        Response: JsonObject;
        InputTkn: JsonToken;
        EmailAccount: Record "Email Account";
        templobCu: Codeunit "Temp Blob";
    begin
        Companyinforec.GET;

        CuEmailMessage.Create('', Subject, '');
        CuEmailMessage.SetBodyHTMLFormatted(true);
        CuEmailMessage.SetRecipients(EmailReceipientType::"To", RecipientEmail);
        if AddCC <> '' then
            CuEmailMessage.SetRecipients(EmailReceipientType::CC, AddCC);
        if AddBcc <> '' then
            CuEmailMessage.SetRecipients(EmailReceipientType::BCC, AddBcc);
        if hasAttachment then begin
            CuEmailMessage.AddAttachment(AttachmentName, AttachmentType, AttachmentBase64);
        end;
        CuEmailMessage.AppendToBody(BuildEmailHtml(Companyinforec, recipientName, subject, body));

        if CuEmail.Send(CuEmailMessage, Scenario) then begin
            Response.Add('sent', true);
            Response.Add('status', '200');
            Response.Add('message', 'Email Sent Successfully');
        end else begin
            Response.Add('sent', false);
            Response.Add('status', '400');
            Response.Add('message', 'Email Not Sent');
            Response.Add('error', GetLastErrorText());
        end;
        Response.WriteTo(res);
        exit(res);
    end;






    // One layout for every email. Tables and inline styles, because Outlook ignores most style sheets.
    local procedure BuildEmailHtml(CompanyInfo: Record "Company Information"; RecipientName: Text; Subject: Text; Body: Text): Text
    var
        Html: TextBuilder;
        Accent: Text;
    begin
        // Blue by default, green for approvals and red for rejections
        Accent := '#0067B0';
        if Subject.StartsWith('APPROVED') then
            Accent := '#1E8E3E';
        if Subject.StartsWith('REJECTED') then
            Accent := '#C5221F';

        Html.Append('<html><body style="margin:0;padding:0;background-color:#F2F5F9;">');
        Html.Append('<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" bgcolor="#F2F5F9">');
        Html.Append('<tr><td align="center" style="padding:24px 12px;">');
        Html.Append('<table role="presentation" width="600" cellpadding="0" cellspacing="0" border="0" bgcolor="#FFFFFF" ');
        Html.Append('style="width:600px;max-width:100%;font-family:Calibri,Arial,Tahoma,sans-serif;color:#2B2F33;">');

        // Header
        Html.Append('<tr><td bgcolor="' + Accent + '" style="padding:20px 28px;color:#FFFFFF;">');
        Html.Append('<div style="font-size:13px;">' + HtmlEncode(CompanyInfo.Name) + '</div>');
        Html.Append('<div style="font-size:21px;font-weight:bold;padding-top:4px;">' + HtmlEncode(Subject) + '</div>');
        Html.Append('</td></tr>');

        // System generated tag
        Html.Append('<tr><td bgcolor="#FFF4D6" style="padding:8px 28px;font-size:12px;font-weight:bold;color:#7A5600;">');
        Html.Append('SYSTEM GENERATED EMAIL - PLEASE DO NOT REPLY');
        Html.Append('</td></tr>');

        // Message. The callers pass the name and body as HTML.
        Html.Append('<tr><td style="padding:24px 28px;font-size:15px;line-height:22px;">');
        Html.Append('Dear ' + RecipientName + ',<br><br>');
        Html.Append(Body);
        Html.Append('<br><br>Kind Regards,<br><b>' + HtmlEncode(CompanyInfo.Name) + '</b>');
        Html.Append('</td></tr>');

        // Contact details
        Html.Append('<tr><td bgcolor="#EAF3FA" style="padding:16px 28px;font-size:13px;line-height:19px;border-top:3px solid ' + Accent + ';">');
        AppendLine(Html, CompanyInfo.Address);
        if CompanyInfo."Phone No." <> '' then
            AppendLine(Html, 'Tel: ' + CompanyInfo."Phone No.");
        AppendLine(Html, CompanyInfo."E-Mail");
        AppendLine(Html, CompanyInfo."Home Page");
        Html.Append('</td></tr>');

        // Confidentiality notice
        Html.Append('<tr><td style="padding:16px 28px;font-size:11px;line-height:16px;color:#6B7280;">');
        Html.Append('<b>This is a system generated email. It is CONFIDENTIAL, please do not reply to this address.</b><br><br>');
        Html.Append('This e-mail and any attachments are confidential. ' +
            'They may contain privileged information and are intended for the named addressee(s) only. ' +
            'Unless expressly stated, opinions in this e-mail are those of the individual sender and not of Transparency International Kenya. ' +
            'Any review, retransmission, dissemination, or other use of, or taking of any action in reliance upon this ' +
            'information by persons or entities other than the intended recipient is prohibited. ' +
            'If you are not the intended recipient, please notify the sender and delete this message and ' +
            'any attachments immediately.');
        Html.Append('</td></tr></table></td></tr></table></body></html>');
        exit(Html.ToText());
    end;

    local procedure AppendLine(var Html: TextBuilder; Value: Text)
    begin
        if Value <> '' then
            Html.Append(HtmlEncode(Value) + '<br>');
    end;

    local procedure HtmlEncode(Value: Text): Text
    begin
        exit(Value.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;'));
    end;

    var
        myInt: Integer;
}