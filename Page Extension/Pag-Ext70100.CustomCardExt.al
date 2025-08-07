pageextension 70100 CustomCardExt extends "Customer Card"
{
    layout
    {
        addafter("E-Mail")
        {
            field("Email Cc"; Rec."Email Cc") { ApplicationArea = All; ToolTip = 'Enter Email Cc'; }
            field("Email Bcc"; Rec."Email Bcc") { ApplicationArea = All; ToolTip = 'Enter Email Bcc'; }
        }
    }
}
