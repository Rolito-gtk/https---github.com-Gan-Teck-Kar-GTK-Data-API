tableextension 70104 StandardCustSalesCodeExt extends "Standard Customer Sales Code"
{
    fields
    {
        field(70100; "Auto Post the Invoice"; Boolean)
        {
            Caption = 'Auto Post the Invoice';
            DataClassification = ToBeClassified;
        }
        field(70101; "Auto Email the Invoice"; Boolean)
        {
            Caption = 'Auto Email the Invoice';
            DataClassification = ToBeClassified;
        }
    }
}
