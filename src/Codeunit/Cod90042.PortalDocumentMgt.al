codeunit 90042 "Portal Document Mgt."
{
    // Stores attachments the same way the staff portal does (see "PortalEntry".UploadDocument):
    // the file is saved in the portal's PortalDocuments folder on the server and a
    // "Portal Documents" record links it to the document number, so the portal sees it too.

    var
        PortalFolderTok: Label 'C:\inetpub\wwwroot\StaffPortal\Portal\PortalDocuments\PVDocuments', Locked = true;
        PortalUrlTok: Label 'https://self-service.tikenya.org\PortalDocuments\PVDocuments', Locked = true;
        SelectFileLbl: Label 'Select a file to attach';
        AttachedMsg: Label 'File %1 has been attached.', Comment = '%1 = file name';
        CanceledMsg: Label 'File attachment was canceled.';
        RemoveQst: Label 'Remove %1 from this document?', Comment = '%1 = file name';
        NoLinkMsg: Label 'There is no link for this file.';
        PortalFolderMissingErr: Label 'The portal documents folder %1 was not found on the Business Central server. Make sure the folder exists on the server running the Business Central service and that the service account can write to it.', Comment = '%1 = folder path';

    procedure AttachFile(DocumentNo: Code[100])
    var
        PortalDocument: Record "Portal Documents";
        FileManagement: Codeunit "File Management";
        TempBlob: Codeunit "Temp Blob";
        InStream: InStream;
        OutStream: OutStream;
        FileName: Text;
        CleanFileName: Text;
        DocumentFolder: Text;
        SavedPath: Text;
    begin
        if not UploadIntoStream(SelectFileLbl, '', '', FileName, InStream) then begin
            Message(CanceledMsg);
            exit;
        end;

        // The portal folder must already exist on the machine running the BC service.
        // Do not create it here: if BC runs on another server it would end up in the wrong place.
        if not FileManagement.ServerDirectoryExists(PortalFolderTok) then
            Error(PortalFolderMissingErr, PortalFolderTok);

        // Each document gets its own folder: PVDocuments\<Document No>\
        DocumentFolder := GetDocumentFolder(DocumentNo);
        if not FileManagement.ServerDirectoryExists(DocumentFolder) then
            FileManagement.ServerCreateDirectory(DocumentFolder);

        // Keep the original name; add a timestamp only if that name is already taken
        CleanFileName := DelChr(FileManagement.GetFileName(FileName), '=', '''');
        SavedPath := DocumentFolder + '\' + CleanFileName;
        if FileManagement.ServerFileExists(SavedPath) then begin
            CleanFileName := FileManagement.GetFileNameWithoutExtension(CleanFileName) + '_' +
                Format(CurrentDateTime(), 0, '<Year4><Month,2><Day,2><Hours24,2><Minutes,2><Seconds,2>');
            if FileManagement.GetExtension(FileName) <> '' then
                CleanFileName += '.' + FileManagement.GetExtension(FileName);
            SavedPath := DocumentFolder + '\' + CleanFileName;
        end;

        TempBlob.CreateOutStream(OutStream);
        CopyStream(OutStream, InStream);
        FileManagement.BLOBExportToServerFile(TempBlob, SavedPath);

        PortalDocument.Init();
        PortalDocument."Original File Name" := CopyStr(CleanFileName, 1, MaxStrLen(PortalDocument."Original File Name"));
        PortalDocument."File Extension" := CopyStr(FileManagement.GetExtension(CleanFileName), 1, MaxStrLen(PortalDocument."File Extension"));
        PortalDocument."Original File Path" := CopyStr(SavedPath, 1, MaxStrLen(PortalDocument."Original File Path"));
        PortalDocument."Document Number" := DocumentNo;
        PortalDocument."Local Url" := CopyStr(SavedPath.Replace(PortalFolderTok, PortalUrlTok), 1, MaxStrLen(PortalDocument."Local Url"));
        PortalDocument.Insert(true);

        Message(AttachedMsg, CleanFileName);
    end;

    /// <summary>
    /// Copies the attachment records of one document to another. Like the requisition -> RFQ
    /// copy, only the record is copied: both documents point to the same file on the server.
    /// </summary>
    procedure CopyDocuments(FromDocumentNo: Code[100]; ToDocumentNo: Code[100]): Integer
    var
        SourceDocument: Record "Portal Documents";
        NewDocument: Record "Portal Documents";
        CopiedCount: Integer;
    begin
        SourceDocument.SetRange("Document Number", FromDocumentNo);
        if SourceDocument.FindSet() then
            repeat
                NewDocument.Init();
                // Init keeps the primary key: reset it so each copy gets its own auto-increment number
                NewDocument."Line No" := 0;
                NewDocument.TransferFields(SourceDocument, false);
                NewDocument."Document Number" := ToDocumentNo;
                NewDocument."Source Document No." := FromDocumentNo;
                NewDocument."Shared With Vendors" := false;
                NewDocument."Shared By" := '';
                NewDocument."Shared On" := 0D;
                NewDocument.Insert(true);
                CopiedCount += 1;
            until SourceDocument.Next() = 0;
        exit(CopiedCount);
    end;

    procedure GetDocumentFolder(DocumentNo: Code[100]): Text
    var
        FolderName: Text;
    begin
        FolderName := DelChr(DocumentNo, '=', '/\:*?"<>|');
        exit(PortalFolderTok + '\' + FolderName);
    end;

    procedure OpenFile(PortalDocument: Record "Portal Documents")
    var
        FileManagement: Codeunit "File Management";
        TempBlob: Codeunit "Temp Blob";
        InStream: InStream;
        FileName: Text;
    begin
        // Read the file from the server folder: the portal link requires a portal login,
        // which BC users may not have. The link is only used if BC cannot reach the file.
        if PortalDocument."Original File Path" <> '' then
            if FileManagement.ServerFileExists(PortalDocument."Original File Path") then begin
                FileManagement.BLOBImportFromServerFile(TempBlob, PortalDocument."Original File Path");
                TempBlob.CreateInStream(InStream);
                FileName := PortalDocument."Original File Name";
                DownloadFromStream(InStream, '', '', '', FileName);
                exit;
            end;

        if PortalDocument."Local Url" = '' then begin
            Message(NoLinkMsg);
            exit;
        end;
        Hyperlink(PortalDocument."Local Url");
    end;

    procedure RemoveFile(var PortalDocument: Record "Portal Documents"): Boolean
    var
        OtherDocument: Record "Portal Documents";
        FileManagement: Codeunit "File Management";
    begin
        if not Confirm(RemoveQst, false, PortalDocument."Original File Name") then
            exit(false);

        // Records copied to other documents (e.g. requisition -> RFQ) share the same file;
        // only delete the file when no other record points to it.
        if PortalDocument."Original File Path" <> '' then begin
            OtherDocument.SetFilter("Line No", '<>%1', PortalDocument."Line No");
            OtherDocument.SetRange("Original File Path", PortalDocument."Original File Path");
            if OtherDocument.IsEmpty() then
                if FileManagement.ServerFileExists(PortalDocument."Original File Path") then
                    FileManagement.DeleteServerFile(PortalDocument."Original File Path");
        end;

        PortalDocument.Delete();
        exit(true);
    end;
}
