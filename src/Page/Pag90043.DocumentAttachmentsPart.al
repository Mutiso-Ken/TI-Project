page 90043 "Document Attachments Part"
{
    Caption = 'Attachments';
    PageType = ListPart;
    SourceTable = "Portal Documents";
    SourceTableView = sorting("Line No") order(descending);
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Files)
            {
                field("Original File Name"; Rec."Original File Name")
                {
                    ApplicationArea = All;
                    Caption = 'File Name';
                    ToolTip = 'Specifies the name of the attached file. Click it to open the file.';

                    trigger OnDrillDown()
                    begin
                        PortalDocumentMgt.OpenFile(Rec);
                    end;
                }
                field("File Extension"; Rec."File Extension")
                {
                    ApplicationArea = All;
                    Caption = 'Type';
                    ToolTip = 'Specifies the file type.';
                }
                field(SystemCreatedAt; Rec.SystemCreatedAt)
                {
                    ApplicationArea = All;
                    Caption = 'Attached On';
                    ToolTip = 'Specifies when the file was attached.';
                }
                field("Local Url"; Rec."Local Url")
                {
                    ApplicationArea = All;
                    Caption = 'Link';
                    Visible = false;
                    ExtendedDatatype = URL;
                    ToolTip = 'Specifies the link to the file.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Open)
            {
                ApplicationArea = All;
                Caption = 'Open';
                Image = View;
                Scope = Repeater;
                ToolTip = 'Open the selected file.';

                trigger OnAction()
                begin
                    PortalDocumentMgt.OpenFile(Rec);
                end;
            }
            action(Remove)
            {
                ApplicationArea = All;
                Caption = 'Remove';
                Image = Delete;
                Scope = Repeater;
                ToolTip = 'Remove the selected file from this document.';

                trigger OnAction()
                begin
                    if PortalDocumentMgt.RemoveFile(Rec) then
                        CurrPage.Update(false);
                end;
            }
        }
    }

    var
        PortalDocumentMgt: Codeunit "Portal Document Mgt.";
}
