codeunit 70101 SalesEvents
{
    //use for recurring sales invoice
    [EventSubscriber(ObjectType::Table, Database::"Standard Customer Sales Code", 'OnApplyStdCodesToSalesLinesOnAfterValidateType', '', false, false)]
    local procedure OnApplyStdCodesToSalesLinesOnAfterValidateType(var SalesLine: Record "Sales Line"; var StandardSalesLine: Record "Standard Sales Line")
    var
        MonthlyText: Text[30];
        startdatetext, enddatetext : text[15];
    begin
        if StandardSalesLine.Description.Contains('%DR') then begin
            startdatetext := Format(CalcDate('-CM', WorkDate()), 0, '<Day,2>-<Month Text,3>-<Year,2>');
            enddatetext := Format(CalcDate('+CM', WorkDate()), 0, '<Day,2>-<Month Text,3>-<Year,2>');
            StandardSalesLine.Description := StandardSalesLine.Description.Replace('%DR', startdatetext + ' to ' + enddatetext);
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, CodeUnit::"Document-Mailing", 'OnBeforeSendEmail', '', false, false)]
    local procedure OnBeforeSendEmail(var TempEmailItem: Record "Email Item" temporary; var IsFromPostedDoc: Boolean; var PostedDocNo: Code[20]; var HideDialog: Boolean; var ReportUsage: Integer; var EmailSentSuccesfully: Boolean; var IsHandled: Boolean; EmailDocName: Text[250]; SenderUserID: Code[50]; EmailScenario: Enum "Email Scenario")
    var
        Customer: record Customer;
        SalesInv: record "Sales Invoice Header";
        InvNo: text[20];
    begin
        if (ReportUsage = 2) and //sales invoice
           IsFromPostedDoc and (PostedDocNo <> '')
           then begin
            //InvNo := COPYSTR(TempEmailItem.Subject, STRPOS(UPPERCASE(TempEmailItem.Subject), 'SALES INVOICE') + 14, 20);
            InvNo := PostedDocNo;
            if InvNo <> '' then begin
                SalesInv.reset;
                if SalesInv.get(InvNo) then begin
                    if Customer.get(SalesInv."Bill-to Customer No.") then begin
                        if Customer."Email Cc" <> '' then
                            TempEmailItem."Send CC" := Customer."Email Cc";
                        if Customer."Email Bcc" <> '' then
                            TempEmailItem."Send BCC" := Customer."Email Bcc";
                    end;
                end;
            end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Standard Customer Sales Code", 'OnAfterCreateSalesInvoice', '', false, false)]
    local procedure OnAfterCreateSalesInvoice(var SalesHeader: Record "Sales Header"; StandardCustomerSalesCode: Record "Standard Customer Sales Code")
    var
        PreAssignNo: code[20];
        SalesInvoiceHdr: Record "Sales Invoice Header";
    begin
        if StandardCustomerSalesCode."Auto Post the Invoice" then begin
            PreAssignNo := SalesHeader."No.";
            SalesHeader.Invoice := true;

            SalesHeader.SendToPosting(Codeunit::"Sales-Post");

            if StandardCustomerSalesCode."Auto Email the Invoice" then begin
                SalesInvoiceHdr.reset;
                SalesInvoiceHdr.SetCurrentKey("Pre-Assigned No.");
                SalesInvoiceHdr.SetRange("Pre-Assigned No.", PreAssignNo);
                if SalesInvoiceHdr.FindFirst() then
                    SendPostedSalesInvoicePDF(SalesInvoiceHdr."No.");
            end;
        end;
    end;

    procedure SendPostedSalesInvoicePDF(InvoiceNo: Code[20])
    var
        SalesInvoiceHeader: Record "Sales Invoice Header";
        Customer: Record Customer;
        EmailMessage: Codeunit "Email Message";
        Email: Codeunit Email;
        TempBlob: Codeunit "Temp Blob";
        OutStream: OutStream;
        InStream: InStream;
        EmailSubject, EmailBody, EmailSubjectTemp : Text;
        ToEmailAddress: Text;
        recref: RecordRef;
        Companyinfo: record "Company Information";
        ToRecipientsList, CcRecipientsList, BccRecipientsList : List of [Text]; // List for 'To' recipients    
        RecipientEmail: Text; // Temporary variable for parsing   
        FormatAddress: Codeunit "Format Address";
        CompAddrArray: array[8] of Text[100];
    begin
        Companyinfo.FindFirst();
        FormatAddress.Company(CompAddrArray, Companyinfo);
        // 1. Get the Posted Sales Invoice Header
        SalesInvoiceHeader.reset;
        SalesInvoiceHeader.SetRange("No.", InvoiceNo);
        if not SalesInvoiceHeader.FindFirst() then
            Error('Posted Sales Invoice %1 not found.', InvoiceNo);
        SalesInvoiceHeader.CalcFields("Amount Including VAT");
        recref.GetTable(SalesInvoiceHeader);

        // 2. Get the Customer's Email Address (or other recipient)
        if not Customer.Get(SalesInvoiceHeader."Bill-to Customer No.") then
            Error('Customer %1 not found.', SalesInvoiceHeader."Bill-to Customer No.");

        if Customer."E-Mail" = '' then
            Error('Customer %1 has no email address defined.', Customer."No.");

        ToEmailAddress := Customer."E-Mail";
        clear(RecipientEmail);
        if Customer."E-Mail".Contains(';') then begin

            foreach RecipientEmail in Customer."E-Mail".Split(';') do begin
                if RecipientEmail.Trim() <> '' then
                    ToRecipientsList.Add(RecipientEmail.Trim());
            end;

        end
        else
            ToRecipientsList.Add(Customer."E-Mail");

        if Customer."Email Cc" <> '' then begin
            clear(RecipientEmail);
            if Customer."EMail Cc".Contains(';') then begin
                foreach RecipientEmail in Customer."EMail Cc".Split(';') do begin
                    if RecipientEmail.Trim() <> '' then
                        CcRecipientsList.Add(RecipientEmail.Trim());
                end;
            end
            else
                CcRecipientsList.Add(Customer."EMail Cc");
        end;

        if Customer."Email BCc" <> '' then begin
            clear(RecipientEmail);
            if Customer."EMail BCc".Contains(';') then begin
                foreach RecipientEmail in Customer."EMail BCc".Split(';') do begin
                    if RecipientEmail.Trim() <> '' then
                        BCcRecipientsList.Add(RecipientEmail.Trim());
                end;
            end
            else
                BCcRecipientsList.Add(Customer."EMail BCc");
        end;

        // 3. Generate the Report (PDF) into a Temp Blob using Report.SaveAs
        TempBlob.CreateOutStream(OutStream);

        // Report.SaveAs(ReportID, Parameters_XML, Format, OutStream, RecordRef);
        // For a single record, you can pass the RecordRef directly,
        // and the Parameters XML can be empty if no specific filters/options are needed beyond the record.
        Report.SaveAs(
            //REPORT::"Standard Sales - Invoice", // The report ID
            REPORT::"SalesInvoiceGTK", // The report ID
            '',                               // Empty parameters XML (as we're passing a RecordRef)
            ReportFormat::Pdf,                // Output format
            OutStream,                        // The output stream
            recref     // The RecordRef pointing to the specific invoice
        );

        TempBlob.CreateInStream(InStream); // Get an InStream to read from the populated Temp Blob

        // 4. Prepare Email Subject and Body
        EmailSubject := StrSubstNo('GTKPL - Rental Invoice - %1', FORMAT(SalesInvoiceHeader."Document Date", 0, '<Month Text,3> <Year4>'));
        /* ORIGINAL
        EmailBody := StrSubstNo(
            '<p>Dear %1,</p>' +
            '<p style="margin-bottom: 0;">Please find attached your Sales Invoice <strong>%2</strong> for the amount of %3 %4.</p>' +
            '<p style="margin-top: 0;margin-bottom: 0;">The due date for this invoice is %5.</p>' +
            '<p style="margin-top: 0;">Thank you for your business.</p>' +
            '<br>' +
            '<p>Sincerely,</p>' +
            '<p style="margin-bottom: 0;">%6</p>' +
            '<p style="margin-top: 0;margin-bottom: 0;">%7</p>' +
            '<p style="margin-top: 0;">%8</p>'
            ,
            Customer.Name,
            SalesInvoiceHeader."No.",
            SalesInvoiceHeader."Currency Code",
            Format(SalesInvoiceHeader."Amount Including VAT"),
            Format(SalesInvoiceHeader."Due Date"),
            CompAddrArray[1],
            CompAddrArray[2],
            CompAddrArray[3]
        );
        */

        EmailBody := StrSubstNo(
            '<p>Dear Sir/Madam,</p>' +
            '<p>Please find attached rental invoice for the month of %1 for your onward settlement.</p>' +
            '<p>Hardcopy of the rental invoice will not be issued.</p>' +
            '<p>For remittance advice, kindly contact us via accounts@gtk.com.sg.</p>' +
            '<br>' +
            '<br>' +
            'Thank you.' +
            '<br>' +
            '<br>' +
            '<p>Best regards,</p>' +
            '<p style="margin-bottom: 0;">%2</p>' +
            '<p style="margin-top: 0;margin-bottom: 0;">%3</p>' +
            '<p style="margin-top: 0;margin-bottom: 0;">%4</p>' +
            '<p style="margin-top: 0;">%5</p>'
            ,
            FORMAT(SalesInvoiceHeader."Document Date", 0, '<Month Text,3> <Year4>'), //%1
            CompAddrArray[1], //%2
            CompAddrArray[2], //%3
            CompAddrArray[3], //%4
            CompAddrArray[4]  //%5
        );

        // 5. Create the Email Message
        //EmailMessage.Create(ToEmailAddress, EmailSubject, EmailBody, true);
        EmailMessage.Create(ToRecipientsList, EmailSubject, EmailBody, true, CcRecipientsList, BccRecipientsList);

        // 6. Add the Attachment directly to EmailMessage using its AddAttachment method
        // EmailMessage.AddAttachment(InStream, FileName, MimeType);
        EmailMessage.AddAttachment(
            StrSubstNo('%1_%2_%3.pdf', SalesInvoiceHeader."No.", Customer.Name, FORMAT(SalesInvoiceHeader."Document Date", 0, '<Day,2>-<Month,2>-<Year4>')),
            'application/pdf', // Mime type for PDF
            InStream
        );

        // 7. Send the Email
        Email.Send(EmailMessage);

        if GuiAllowed then
            Message('Posted Sales Invoice %1 successfully sent to %2.', InvoiceNo, ToEmailAddress);
    end;

}
