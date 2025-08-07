pageextension 70101 PostedSalesInvoiceExt extends "Posted Sales Invoice"
{
    actions
    {
        addafter(AttachAsPDF)
        {
            action(EmailToCustomer)
            {
                ApplicationArea = Basic, Suite;
                Caption = '&Email Rental Invoice';
                Image = Email;
                trigger OnAction()
                var
                    SalesEvents: Codeunit SalesEvents;
                begin
                    SalesEvents.SendPostedSalesInvoicePDF(Rec."No.");
                end;
            }
        }
        addafter(AttachAsPDF_Promoted)
        {
            actionref(EmailInvoice_Promoted; EmailToCustomer) { }
        }
    }
}
