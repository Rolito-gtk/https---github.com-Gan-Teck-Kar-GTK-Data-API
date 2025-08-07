pageextension 70102 StandardCustSalesCodesExt extends "Standard Customer Sales Codes"
{
    layout
    {
        addafter("Insert Rec. Lines On Cr. Memos")
        {
            field("Auto Post the Invoice"; Rec."Auto Post the Invoice")
            {
                ApplicationArea = all;
            }
            field("Auto Email the Invoice"; Rec."Auto Email the Invoice")
            {
                ApplicationArea = all;
            }
        }
    }
}
