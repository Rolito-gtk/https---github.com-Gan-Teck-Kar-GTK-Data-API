tableextension 70103 CustomerExt extends Customer
{
    fields
    {
        field(70100; "Email Cc"; Text[250])
        {
            Caption = 'Email Cc';
            OptimizeForTextSearch = true;
            ExtendedDatatype = EMail;
            trigger OnValidate()
            var
                MailManagement: Codeunit "Mail Management";
            begin
                if "Email Cc" <> '' then
                    MailManagement.CheckValidEmailAddresses("EMail Cc");
            end;
        }
        field(70101; "Email Bcc"; Text[250])
        {
            Caption = 'Email Bcc';
            OptimizeForTextSearch = true;
            ExtendedDatatype = EMail;
            trigger OnValidate()
            var
                MailManagement: Codeunit "Mail Management";
            begin
                if "Email Bcc" <> '' then
                    MailManagement.CheckValidEmailAddresses("EMail Bcc");
            end;
        }
    }
}
