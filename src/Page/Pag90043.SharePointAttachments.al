page 90043 "SharePoint Attachments"
{
    Caption = 'SharePoint Attachments';
    PageType = ListPart;
    SourceTable = "SharePoint Intergration";
    SourceTableView = sorting("Entry No", "Document No") order(descending);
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
                    ToolTip = 'Specifies the name of the attached file.';

                    trigger OnDrillDown()
                    begin
                        OpenFile();
                    end;
                }
                field(UploadStatus; UploadStatus)
                {
                    ApplicationArea = All;
                    Caption = 'Status';
                    StyleExpr = StatusStyle;
                    ToolTip = 'Specifies whether the file has been uploaded to SharePoint.';
                }
                field("Upload Date"; Rec."Upload Date")
                {
                    ApplicationArea = All;
                    Caption = 'Attached On';
                    ToolTip = 'Specifies when the file was attached.';
                }
                field(Owner; Rec.Owner)
                {
                    ApplicationArea = All;
                    Caption = 'Attached By';
                    ToolTip = 'Specifies the user who attached the file.';
                }
                field(SP_URL_Returned; Rec.SP_URL_Returned)
                {
                    ApplicationArea = All;
                    Caption = 'SharePoint Link';
                    ExtendedDatatype = URL;
                    ToolTip = 'Specifies the link to the file in SharePoint.';
                }
                field(Failure_reason; Rec.Failure_reason)
                {
                    ApplicationArea = All;
                    Caption = 'Error';
                    ExtendedDatatype = None;
                    Style = Unfavorable;
                    ToolTip = 'Specifies why the last upload of the file failed.';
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
                ToolTip = 'Open the file in SharePoint, or the local copy if it has not been uploaded yet.';

                trigger OnAction()
                begin
                    OpenFile();
                end;
            }
            action(Remove)
            {
                ApplicationArea = All;
                Caption = 'Remove';
                Image = Delete;
                Scope = Repeater;
                ToolTip = 'Remove a file that has not been uploaded to SharePoint yet.';

                trigger OnAction()
                var
                    SharePointSetup: Record "SharePoint Setup";
                    FileManagement: Codeunit "File Management";
                    ServerFilePath: Text;
                begin
                    if Rec.SP_URL_Returned <> '' then
                        Error(AlreadyUploadedErr, Rec."Original File Name");
                    if not Confirm(RemoveQst, false, Rec."Original File Name") then
                        exit;

                    SharePointSetup.GetSetup();
                    if (SharePointSetup."Local Folder Path" <> '') and (Rec."Unique File Name" <> '') then begin
                        ServerFilePath := SharePointSetup."Local Folder Path" + Rec."Unique File Name";
                        if FileManagement.ServerFileExists(ServerFilePath) then
                            FileManagement.DeleteServerFile(ServerFilePath);
                    end;
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        SetStatus();
    end;

    var
        UploadStatus: Text[30];
        StatusStyle: Text;
        UploadedTxt: Label 'Uploaded';
        PendingTxt: Label 'Pending upload';
        FailedTxt: Label 'Failed';
        NoLinkMsg: Label 'There is no link for this file yet.';
        RemoveQst: Label 'Remove %1 from this document?', Comment = '%1 = file name';
        AlreadyUploadedErr: Label '%1 is already in SharePoint. Remove it from SharePoint instead.', Comment = '%1 = file name';

    local procedure SetStatus()
    begin
        case true of
            Rec.SP_URL_Returned <> '':
                begin
                    UploadStatus := UploadedTxt;
                    StatusStyle := 'Favorable';
                end;
            Rec.Failure_reason <> '':
                begin
                    UploadStatus := FailedTxt;
                    StatusStyle := 'Unfavorable';
                end;
            else begin
                UploadStatus := PendingTxt;
                StatusStyle := 'Ambiguous';
            end;
        end;
    end;

    local procedure OpenFile()
    begin
        if Rec.SP_URL_Returned <> '' then
            Hyperlink(Rec.SP_URL_Returned)
        else
            if Rec.LocalUrl <> '' then
                Hyperlink(Rec.LocalUrl)
            else
                Message(NoLinkMsg);
    end;
}
