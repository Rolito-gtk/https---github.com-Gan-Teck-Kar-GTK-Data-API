query 70100 GenJnlBatchList
{
    APIGroup = 'GTKAPI';
    APIPublisher = 'GTKIPL';
    APIVersion = 'v2.0';
    Caption = 'GenJnlBatchList';
    EntityCaption = 'GenJnlBatchLists';
    EntityName = 'genjnlbatchlist';
    EntitySetName = 'genjnlbatchlists';
    QueryType = API;

    elements
    {
        dataitem(genJournalBatch; "Gen. Journal Batch")
        {
            column(id; SystemId)
            {
                Caption = 'Id';
            }
            column("code"; Name)
            {
                Caption = 'Code';
            }
            column(displayName; Description)
            {
                Caption = 'Display Name';
            }
            column(templateDisplayName; "Journal Template Name")
            {
                Caption = 'Template Display Name';
            }
            column(templateType; "Template Type")
            {
                Caption = 'Template Type';
            }
            column(lastModifiedDateTime; SystemModifiedAt)
            {
                Caption = 'Last  Modified Date Time';
            }
            column(balancingAccountId; BalAccountId)
            {
                Caption = 'Balancing Account Id';
            }
            column(balancingAccountNumber; "Bal. Account No.")
            {
                Caption = 'Balancing Account No.';
            }
        }
    }

    trigger OnBeforeOpen()
    begin

    end;
}
