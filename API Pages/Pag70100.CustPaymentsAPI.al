page 70100 "CustPayments API"
{
    APIGroup = 'GTKAPI';
    APIPublisher = 'GTKIPL';
    APIVersion = 'v2.0';
    ApplicationArea = All;
    ODataKeyFields = SystemId;
    Caption = 'custPayment';
    EntityCaption = 'custPayments';
    DelayedInsert = true;
    EntityName = 'custpayment';
    EntitySetName = 'custpayments';
    PageType = API;
    SourceTable = "Gen. Journal Line";
    Extensible = false;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                    Editable = false;
                }
                field(journalBatchId; Rec."Journal Batch Id")
                {
                    Caption = 'Journal Id';

                    trigger OnValidate()
                    var
                        GenJnlBatch: record "Gen. Journal Batch";
                        GenJnlTemp: record "Gen. Journal Template";
                    begin
                        /* if (not IsNullGuid(xRec."Journal Batch Id")) and (xRec."Journal Batch Id" <> Rec."Journal Batch Id") then
                            Error(CannotEditJournalIdErr); */
                        if (not IsNullGuid(Rec."Journal Batch Id")) then
                            if not GenJnlBatch.GetBySystemId(Rec."Journal Batch Id") then
                                Error('Journal Batch ID does not exist Gen. Journal Batch table.')
                            else begin
                                GenJnlBatch.CalcFields(GenJnlBatch."Template Type");
                                if (GenJnlBatch."Template Type" <> GenJnlBatch."Template Type"::"Cash Receipts") then
                                    Error('%1 Batch ID [%2 - %3] is not a Cash Receipts journal batch',
                                          Rec."Journal Batch Id", GenJnlBatch."Journal Template Name",
                                          GenJnlBatch.Name);
                                Rec."Journal Template Name" := GenJnlBatch."Journal Template Name";
                                Rec."Journal Batch Name" := GenJnlBatch.Name;
                                /* if GenJnlTemp.get(GenJnlBatch."Journal Template Name") then
                                    CashOrPayment := GenJnlTemp."Type"; */
                            end;
                        RegisterFieldSet(Rec.FieldNo("Journal Batch Id"));
                        RegisterFieldSet(Rec.FieldNo("Journal Template Name"));
                        RegisterFieldSet(Rec.FieldNo("Journal Batch Name"));
                    end;
                }
                field(journalTemplateName; Rec."Journal Template Name") //this is required if you dont pass the batch id and use the batch name instead
                {
                    Caption = 'Journal Template Name';

                    trigger OnValidate()
                    var
                        GenJnlTemplate: record "Gen. Journal Template";
                    begin
                        if not GenJnlTemplate.get(Rec."Journal Template Name") then
                            error('General Journal Template %1 does not exist', Rec."Journal Template Name");
                        if (GenJnlTemplate.Type <> GenJnlTemplate.Type::"Cash Receipts") then
                            error('General Journal Template with Cash Receipts is only allowed.');
                        //CashOrPayment := GenJnlTemplate.Type;
                        RegisterFieldSet(Rec.FieldNo("Journal Template Name"));
                    end;
                }
                /* field(cashorpayment; CashOrPayment)
                {
                    Caption = 'Cash Receipts or Payments';
                } */
                field(journalDisplayName; Rec."Journal Batch Name")
                {
                    Caption = 'Journal Display Name';

                    trigger OnValidate()
                    var
                        GenJnlBatch: record "Gen. Journal Batch";
                    begin
                        /* if (xRec."Journal Batch Name" <> '') and (xRec."Journal Batch Name" <> Rec."Journal Batch Name") then
                            Error(CannotEditBatchNameErr); */
                        if not GenJnlBatch.get(Rec."Journal Template Name", Rec."Journal Batch Name") then
                            error('General Journal Batch %1 - %2 does not exist', Rec."Journal Template Name", Rec."Journal Batch Name");
                        GenJnlBatch.CalcFields("Template Type");
                        if (GenJnlBatch."Template Type" <> GenJnlBatch."Template Type"::"Cash Receipts") then
                            Error('Journal Batch [%1 - %2] is not a Cash Receipts journal batch',
                                  GenJnlBatch."Journal Template Name", GenJnlBatch.Name);
                        Rec."Journal Batch Id" := GenJnlBatch.SystemId;
                        RegisterFieldSet(Rec.FieldNo("Journal Batch Name"));
                    end;
                }
                field(lineNumber; Rec."Line No.")
                {
                    Caption = 'Line No.';
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Line No."));
                    end;
                }
                field(documentType; Rec."Document Type")
                {
                    Caption = 'Document Type'; //Payment for Invoice or Refund for Credit Memo
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Document Type"));
                    end;
                }
                field(customerId; Rec."Customer Id")
                {
                    Caption = 'Customer Id';

                    trigger OnValidate()
                    begin
                        if Rec."Customer Id" = BlankGUID then begin
                            Rec."Account No." := '';
                            exit;
                        end;

                        if not Customer.GetBySystemId(Rec."Customer Id") then
                            Error(CustomerIdDoesNotMatchACustomerErr);

                        RegisterFieldSet(Rec.FieldNo("Account Type"));
                        RegisterFieldSet(Rec.FieldNo("Account No."));
                        RegisterFieldSet(Rec.FieldNo("Customer ID"));

                        Rec."Account No." := Customer."No.";
                    end;
                }
                field(accountType; Rec."Account Type")
                {
                    Caption = 'Account Type';

                    trigger OnValidate()
                    begin
                        /*  if (Rec."Account Type" = Rec."Account Type"::Customer) and
                            (CashOrPayment <> CashOrPayment::"Cash Receipts") then
                             Error('Journal Batch [%1 - %2] cannot be used for Cash Receipts Journal. Please enter Cash Receipt journal batch.', Rec."Journal Template Name", Rec."Journal Batch Name");
                         if (Rec."Account Type" = Rec."Account Type"::Vendor) and
                            (CashOrPayment <> CashOrPayment::"Payments") then
                             Error('Journal Batch [%1 - %2] cannot be used for Vendor Payment Journal. Please enter Cash Receipt journal batch.', Rec."Journal Template Name", Rec."Journal Batch Name"); */
                        RegisterFieldSet(Rec.FieldNo("Account Type"));
                    end;
                }
                field(accountNumber; Rec."Account No.")
                {
                    Caption = 'Account No.';
                    //TableRelation = Customer;                    
                    trigger OnValidate()
                    begin
                        case Rec."Account Type" of
                            Rec."Account Type"::Customer:
                                begin
                                    if Customer."No." <> '' then begin
                                        if Customer."No." <> Rec."Account No." then
                                            Error(CustomerValuesDontMatchErr);
                                        exit;
                                    end;

                                    if Rec."Account No." = '' then begin
                                        Rec."Customer Id" := BlankGUID;
                                        exit;
                                    end;

                                    if not Customer.Get(Rec."Account No.") then
                                        Error(CustomerNumberDoesNotMatchACustomerErr);

                                    Rec."Customer Id" := Customer.SystemId;
                                end;
                            Rec."Account Type"::Vendor:
                                begin
                                    if Vendor."No." <> '' then begin
                                        if Vendor."No." <> Rec."Account No." then
                                            Error(VendorValuesDontMatchErr);
                                        exit;
                                    end;

                                    if Rec."Account No." = '' then begin
                                        Rec."Vendor Id" := BlankGUID;
                                        exit;
                                    end;

                                    if not Vendor.Get(Rec."Account No.") then
                                        Error(VendorNumberDoesNotMatchAVendorErr);

                                    Rec."Vendor Id" := Vendor.SystemId;
                                end;
                        end;

                        RegisterFieldSet(Rec.FieldNo("Account No."));
                    end;
                }
                field(paymentMethod; Rec."Payment Method Code")
                {
                    Caption = 'Payment Method';
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Payment Method Code"));
                    end;
                }
                field(balAccountType; Rec."Bal. Account Type")
                {
                    Caption = 'Bal. Account Type';

                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Bal. Account Type"));
                    end;
                }
                field(balAccountNumber; Rec."Bal. Account No.")
                {
                    Caption = 'Bal. Account No.';
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Bal. Account No."));
                    end;
                }

                field(postingDate; Rec."Posting Date")
                {
                    Caption = 'Posting Date';
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Posting Date"));
                    end;
                }
                field(documentNumber; Rec."Document No.")
                {
                    Caption = 'Document No.';
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Document No."));
                    end;
                }
                field(externalDocumentNumber; Rec."External Document No.")
                {
                    Caption = 'External Document No.';
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("External Document No."));
                    end;
                }
                field(amount; Rec.Amount)
                {
                    Caption = 'Amount'; //Payment is negative amount or Refund is positive amount
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Amount"));
                    end;
                }
                field(appliesToDocType; Rec."Applies-to Doc. Type")
                {
                    Caption = 'Applies To Document Type';
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Applies-to Doc. Type"));
                    end;

                }
                field(appliesToInvoiceId; AppliesToInvoiceIdText)
                {
                    Caption = 'Applies To Invoice Id';

                    trigger OnValidate()
                    var
                        SalesInvoiceAggregator: Codeunit "Sales Invoice Aggregator";
                        PurchaseInvoiceAggregator: Codeunit "Purch. Inv. Aggregator";
                    begin
                        Rec."Applies-to Invoice Id" := AppliesToInvoiceIdText;
                        if Rec."Applies-to Invoice Id" = BlankGUID then begin
                            AppliesToInvoiceNumberText := '';
                            exit;
                        end;

                        //customer
                        if (Rec."Account Type" = Rec."Account Type"::Customer) and
                           (Rec."Applies-to Doc. Type" = Rec."Applies-to Doc. Type"::Invoice) then begin
                            SalesInvoiceHeader.Reset();
                            if not SalesInvoiceAggregator.GetSalesInvoiceHeaderFromId(Format(AppliesToInvoiceIdText), SalesInvoiceHeader) then
                                Error(AppliesToInvoiceIdDoesNotMatchAnInvoiceErr);

                            AppliesToInvoiceNumberText := SalesInvoiceHeader."No.";

                            if Rec."Account No." = '' then
                                if SalesInvoiceHeader."Bill-to Customer No." <> '' then
                                    Rec."Account No." := SalesInvoiceHeader."Bill-to Customer No."
                                else
                                    Rec."Account No." := SalesInvoiceHeader."Sell-to Customer No.";
                        end;

                        //vendor
                        if (Rec."Account Type" = Rec."Account Type"::Vendor) and
                           (Rec."Applies-to Doc. Type" = Rec."Applies-to Doc. Type"::Invoice) then begin
                            PurchInvHeader.Reset();
                            if not PurchaseInvoiceAggregator.GetPurchaseInvoiceHeaderFromId(Format(AppliesToInvoiceIdText), PurchInvHeader) then
                                Error(AppliesToInvoiceIdDoesNotMatchAnInvoiceErr);

                            AppliesToInvoiceNumberText := PurchInvHeader."No.";

                            if Rec."Account No." = '' then
                                if PurchInvHeader."Pay-to Vendor No." <> '' then
                                    Rec."Account No." := PurchInvHeader."Pay-to Vendor No."
                                else
                                    Rec."Account No." := PurchInvHeader."Buy-from Vendor No.";
                        end;

                        RegisterFieldSet(Rec.FieldNo("Applies-to Invoice Id"));
                    end;
                }
                field(appliesToInvoiceNumber; AppliesToInvoiceNumberText)
                {
                    Caption = 'Applies To Invoice No.';

                    trigger OnValidate()
                    var
                        SalesInvoiceAggregator: Codeunit "Sales Invoice Aggregator";
                        PurchaseInvoiceAggregator: Codeunit "Purch. Inv. Aggregator";
                        BlankGUID: Guid;
                    begin
                        Rec."Applies-to Doc. No." := AppliesToInvoiceNumberText;

                        //assign customer no. from invoice if account no. is blank
                        if (Rec."Account Type" = Rec."Account Type"::Customer) and
                           (Rec."Applies-to Doc. Type" = Rec."Applies-to Doc. Type"::Invoice) then begin
                            /* is this necessary???
                            if SalesInvoiceHeader."No." <> '' then begin
                                if SalesInvoiceHeader."No." <> AppliesToInvoiceNumberText then
                                    Error(AppliesToDocValuesDontMatchErr);
                                exit;
                            end;
                            */

                            if SalesInvoiceHeader.Get(AppliesToInvoiceNumberText) then begin
                                AppliesToInvoiceIdText := SalesInvoiceAggregator.GetSalesInvoiceHeaderId(SalesInvoiceHeader);
                                if Rec."Account No." = '' then
                                    if SalesInvoiceHeader."Bill-to Customer No." <> '' then
                                        Rec."Account No." := SalesInvoiceHeader."Bill-to Customer No."
                                    else
                                        Rec."Account No." := SalesInvoiceHeader."Sell-to Customer No.";
                            end else
                                AppliesToInvoiceIdText := BlankGUID;
                        end;

                        //assign vendor no. from invoice if account no. is blank
                        if (Rec."Account Type" = Rec."Account Type"::Vendor) and
                           (Rec."Applies-to Doc. Type" = Rec."Applies-to Doc. Type"::Invoice) then begin
                            /* is this necessary???
                            if PurchInvHeader."No." <> '' then begin
                                if PurchInvHeader."No." <> AppliesToInvoiceNumberText then
                                    Error(AppliesToDocValuesDontMatchErr);
                                exit;
                            end;
                            */

                            if PurchInvHeader.Get(AppliesToInvoiceNumberText) then begin
                                AppliesToInvoiceIdText := PurchaseInvoiceAggregator.GetPurchaseInvoiceHeaderId(PurchInvHeader);
                                if Rec."Account No." = '' then
                                    if PurchInvHeader."Pay-to Vendor No." <> '' then
                                        Rec."Account No." := PurchInvHeader."Pay-to Vendor No."
                                    else
                                        Rec."Account No." := PurchInvHeader."Buy-from Vendor No.";
                            end else
                                AppliesToInvoiceIdText := BlankGUID;
                        end;
                        RegisterFieldSet(Rec.FieldNo("Applies-to Doc. No."));
                    end;
                }
                field(currencyCode; Rec."Currency Code")
                {
                    Caption = 'Currency Code';
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Currency Code"));
                    end;
                }
                field(description; Rec.Description)
                {
                    Caption = 'Description';
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Description"));
                    end;
                }
                field(comment; Rec.Comment)
                {
                    Caption = 'Comment';
                    trigger OnValidate()
                    begin
                        RegisterFieldSet(Rec.FieldNo("Comment"));
                    end;
                }
                field(lastModifiedDateTime; Rec.SystemModifiedAt)
                {
                    Caption = 'Last Modified Date';
                    Editable = false;
                }

                /*
                part(dimensionSetLines; "APIV2 - Dimension Set Lines")
                {
                    Caption = 'Dimension Set Lines';
                    EntityName = 'dimensionSetLine';
                    EntitySetName = 'dimensionSetLines';
                    SubPageLink = "Parent Id" = field(SystemId), "Parent Type" = const("Journal Line");
                }
                */
            }
        }
    }

    actions
    {
    }

    trigger OnAfterGetCurrRecord()
    begin
        if not FiltersChecked then begin
            CheckFilters();
            FiltersChecked := true;
        end;
    end;

    trigger OnAfterGetRecord()
    begin
        SetCalculatedFields();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        TempGenJournalLine: Record "Gen. Journal Line" temporary;
        JournalBatchId: Guid;
        JournalBatchIdFilter: Text;
        GraphMgtJournalLines: Codeunit "Graph Mgt - Journal Lines";
    begin
        if IsNullGuid(Rec."Journal Batch Id") then begin
            JournalBatchIdFilter := Rec.GetFilter("Journal Batch Id");
            if JournalBatchIdFilter = '' then
                Error(FiltersNotSpecifiedErr);
            JournalBatchId := JournalBatchIdFilter;
        end else begin
            JournalBatchIdFilter := Rec.GetFilter("Journal Batch Id");
            if (JournalBatchIdFilter <> '') then begin
                JournalBatchId := JournalBatchIdFilter;
                if (JournalBatchId <> Rec."Journal Batch Id") then
                    Error(JournalBatchIdNameNotMatchErr)
            end else
                JournalBatchId := Rec."Journal Batch Id";
        end;

        ProcessAppliesToInvoiceNumberAndId();

        /* TempGenJournalLine.Reset();
        TempGenJournalLine.Copy(Rec);

        Clear(Rec);

        GraphMgtCustomerPayments.SetCustomerPaymentsTemplateAndBatch(
          Rec, LibraryAPIGeneralJournal.GetBatchNameFromId(JournalBatchId));

        LibraryAPIGeneralJournal.InitializeLine(
          Rec, TempGenJournalLine."Line No.", TempGenJournalLine."Document No.", TempGenJournalLine."External Document No.");
        TransferGeneratedFieldsFromInitializeLine(TempGenJournalLine);

        GraphMgtCustomerPayments.SetCustomerPaymentsValues(Rec, TempGenJournalLine); */

        if Rec."Payment Method Code" = '' then
            Error('Payment Method cannot be blank.');
        if Rec."Line No." = 0 then Rec."Line No." := GetNextLineNo();

        SetCalculatedFields();
    end;

    trigger OnModifyRecord(): Boolean
    var
        GenJournalLine: Record "Gen. Journal Line";
    begin
        ProcessAppliesToInvoiceNumberAndId();

        GenJournalLine.GetBySystemId(Rec.SystemId);

        if Rec."Line No." = GenJournalLine."Line No." then
            Rec.Modify(true)
        else begin
            GenJournalLine.TransferFields(Rec, false);
            GenJournalLine.Rename(Rec."Journal Template Name", Rec."Journal Batch Name", Rec."Line No.");
            Rec.TransferFields(GenJournalLine, true);
        end;

        SetCalculatedFields();

        exit(false);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        ClearCalculatedFields();

        //Rec."Document Type" := Rec."Document Type"::Payment;
        //Rec."Account Type" := Rec."Account Type"::Customer; check account type field
        //Rec."Applies-to Doc. Type" := Rec."Applies-to Doc. Type"::Invoice; check applies-to doc. type field
    end;

    trigger OnOpenPage()
    begin
        //GraphMgtCustomerPayments.SetCustomerPaymentsFilters(Rec);
    end;

    local procedure GetNextLineNo(): Integer
    var
        GenJournalLine: Record "Gen. Journal Line";
        LastLineNo: Integer;
        StartingLineNo: Integer;
        IncrementBy: Integer;
    begin
        StartingLineNo := 10000;
        IncrementBy := 100;
        GenJournalLine.SetRange("Journal Template Name", Rec."Journal Template Name");
        GenJournalLine.SetRange("Journal Batch Name", Rec."Journal Batch Name");
        if not GenJournalLine.FindLast() then exit(StartingLineNo);
        LastLineNo := GenJournalLine."Line No.";
        if LastLineNo < StartingLineNo then exit(StartingLineNo);
        exit(LastLineNo + IncrementBy);
    end;

    var
        Customer: Record Customer;
        SalesInvoiceHeader: Record "Sales Invoice Header";
        GraphMgtCustomerPayments: Codeunit "Graph Mgt - Customer Payments";
        GraphMgtVendorPayments: Codeunit "Graph Mgt - Vendor Payments";
        LibraryAPIGeneralJournal: Codeunit "Library API - General Journal";
        AppliesToInvoiceNumberText: Code[20];
        AppliesToInvoiceIdText: Guid;
        FiltersNotSpecifiedErr: Label 'You must specify a journal batch ID or a journal ID to get a journal line.';
        JournalBatchIdNameNotMatchErr: Label 'The Journal Id and Journal Display Name do not match.';
        CannotEditBatchNameErr: Label 'The Journal Batch Display Name cannot be changed.';
        CannotEditJournalIdErr: Label 'The Journal Id cannot be changed.';
        CustomerValuesDontMatchErr: Label 'The customer values do not match to a specific Customer.';
        CustomerIdDoesNotMatchACustomerErr: Label 'The "customerId" does not match to a Customer.', Comment = 'customerId is a field name and should not be translated.';
        CustomerNumberDoesNotMatchACustomerErr: Label 'The "customerNumber" does not match to a Customer.', Comment = 'customerNumber is a field name and should not be translated.';
        AppliesToDocValuesDontMatchErr: Label 'The Applies To Invoice values do not match to the same Invoice.';
        AppliesToInvoiceIdDoesNotMatchAnInvoiceErr: Label 'The "appliesToInvoiceId" should be the ID of an Open, Paid, Corrective, or Canceled Invoice.', Comment = 'appliesToInvoiceId is a field name and should not be translated.';
        FiltersChecked: Boolean;
        BlankGUID: Guid;
        Vendor: record Vendor;
        PurchInvHeader: Record "Purch. Inv. Header";
        VendorValuesDontMatchErr: Label 'The vendor values do not match to a specific Vendor.';
        VendorIdDoesNotMatchAVendorErr: Label 'The "vendorId" does not match to a Vendor.', Comment = 'vendorId is a field name and should not be translated.';
        VendorNumberDoesNotMatchAVendorErr: Label 'The "vendorNumber" does not match to a Vendor.', Comment = 'vendorNumber is a field name and should not be translated.';


    local procedure TransferGeneratedFieldsFromInitializeLine(var GenJournalLine: Record "Gen. Journal Line")
    begin
        if GenJournalLine."Document No." = '' then
            GenJournalLine."Document No." := Rec."Document No.";
    end;

    local procedure SetCalculatedFields()
    begin
        AppliesToInvoiceNumberText := Rec."Applies-to Doc. No.";
        AppliesToInvoiceIdText := Rec."Applies-to Invoice Id";
    end;

    local procedure ClearCalculatedFields()
    begin
        Clear(AppliesToInvoiceIdText);
        Clear(AppliesToInvoiceNumberText);
    end;

    local procedure ProcessAppliesToInvoiceNumberAndId()
    begin
        if AppliesToInvoiceNumberText <> '' then
            Rec."Applies-to Doc. No." := AppliesToInvoiceNumberText;
        Rec."Applies-to Invoice Id" := AppliesToInvoiceIdText;
    end;

    local procedure CheckFilters()
    begin
        if (Rec.GetFilter("Journal Batch Id") = '') and
           (Rec.GetFilter(SystemId) = '')
        then
            Error(FiltersNotSpecifiedErr);
    end;

    local procedure RegisterFieldSet(FieldNo: Integer)
    begin
        if TempFieldSet.Get(Database::"Gen. Journal Line", FieldNo) then exit;
        TempFieldSet.Init();
        TempFieldSet.TableNo := Database::"Gen. Journal Line";
        TempFieldSet.Validate("No.", FieldNo);
        TempFieldSet.Insert(true);
        if FirstEntryNo = 0 then FirstEntryNo := TempFieldSet."No.";
    end;

    var
        TempFieldSet: Record "Field" temporary;
        FirstEntryNo: Integer;
    //CashOrPayment: enum "Gen. Journal Template Type";
}
