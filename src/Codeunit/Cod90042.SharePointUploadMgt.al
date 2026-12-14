codeunit 90042 "SharePoint Upload Mgt."
{
    // Saves attachments to the local server folder and uploads them to SharePoint
    // through Microsoft Graph, using an app registration (client credentials).
    // The app registration needs the Microsoft Graph application permission
    // Sites.ReadWrite.All (or Sites.Selected with write access to the site).

    var
        GraphBaseUrlTok: Label 'https://graph.microsoft.com/v1.0', Locked = true;
        GraphScopeTok: Label 'https://graph.microsoft.com/.default', Locked = true;
        AuthorityUrlTok: Label 'https://login.microsoftonline.com/%1/oauth2/v2.0/token', Locked = true;
        SelectFileLbl: Label 'Select a file to attach';
        AttachedMsg: Label 'File %1 has been attached. Use Upload to SharePoint to send it.', Comment = '%1 = file name';
        CanceledMsg: Label 'File attachment was canceled.';
        NothingToUploadMsg: Label 'There are no attachments waiting to be uploaded for %1.', Comment = '%1 = document no.';
        UploadResultMsg: Label '%1 file(s) uploaded to SharePoint.', Comment = '%1 = count';
        UploadResultWithErrorsMsg: Label '%1 file(s) uploaded to SharePoint, %2 failed.\\%3', Comment = '%1 = uploaded count, %2 = failed count, %3 = errors';
        ConnectionOkMsg: Label 'Connection succeeded. Site and document library were found.';
        MissingSecretErr: Label 'The client secret has not been set on the SharePoint Setup page.';
        TokenErr: Label 'Could not sign in to Microsoft Graph. Check the tenant ID, client ID and client secret on the SharePoint Setup page.';
        FileNotFoundErr: Label 'The file %1 was not found on the server.', Comment = '%1 = file path';
        GraphErr: Label 'SharePoint returned an error (%1): %2', Comment = '%1 = HTTP status code, %2 = response body';
        LibraryNotFoundErr: Label 'The document library %1 was not found on the SharePoint site.', Comment = '%1 = library name';
        RequestFailedErr: Label 'The request to %1 could not be sent. Check that outgoing HTTP requests are allowed for this extension.', Comment = '%1 = url';
        [NonDebuggable]
        AccessToken: SecretText;
        DriveId: Text;

    /// <summary>
    /// Lets the user pick a file, saves it to the local folder and queues it for SharePoint.
    /// </summary>
    procedure AttachFile(DocumentNo: Code[250]; SharePointFolder: Text)
    var
        SharePointSetup: Record "SharePoint Setup";
        SharePointUpload: Record "SharePoint Intergration";
        FileManagement: Codeunit "File Management";
        TempBlob: Codeunit "Temp Blob";
        InStream: InStream;
        OutStream: OutStream;
        FileName: Text;
        CleanFileName: Text;
        UniqueFileName: Text;
    begin
        SharePointSetup.GetSetup();
        SharePointSetup.TestField("Local Folder Path");

        if not UploadIntoStream(SelectFileLbl, '', '', FileName, InStream) then begin
            Message(CanceledMsg);
            exit;
        end;

        CleanFileName := DelChr(FileManagement.GetFileName(FileName), '=', '''');
        UniqueFileName := DelChr(DocumentNo, '=', '/\') + '_' +
            Format(CurrentDateTime(), 0, '<Year4><Month,2><Day,2><Hours24,2><Minutes,2><Seconds,2>') + '_' + CleanFileName;

        TempBlob.CreateOutStream(OutStream);
        CopyStream(OutStream, InStream);
        FileManagement.BLOBExportToServerFile(TempBlob, SharePointSetup."Local Folder Path" + UniqueFileName);

        SharePointUpload.Init();
        SharePointUpload."Document No" := DocumentNo;
        SharePointUpload.Description := CopyStr(CleanFileName, 1, MaxStrLen(SharePointUpload.Description));
        SharePointUpload."Original File Name" := CopyStr(CleanFileName, 1, MaxStrLen(SharePointUpload."Original File Name"));
        SharePointUpload."File Extension" := CopyStr(FileManagement.GetExtension(CleanFileName), 1, MaxStrLen(SharePointUpload."File Extension"));
        SharePointUpload."Unique File Name" := CopyStr(UniqueFileName, 1, MaxStrLen(SharePointUpload."Unique File Name"));
        SharePointUpload.LocalUrl := CopyStr(SharePointSetup."Local URL" + UniqueFileName, 1, MaxStrLen(SharePointUpload.LocalUrl));
        SharePointUpload.Owner := CopyStr(UserId(), 1, MaxStrLen(SharePointUpload.Owner));
        SharePointUpload."Upload Date" := Today;
        SharePointUpload.Uploaded := true;
        SharePointUpload.Fetch_To_Sharepoint := true;
        SharePointUpload.Base_URL := CopyStr(SharePointFolder, 1, MaxStrLen(SharePointUpload.Base_URL));
        SharePointUpload.Insert(true);

        Message(AttachedMsg, CleanFileName);
    end;

    /// <summary>
    /// Uploads every attachment of the document that has not reached SharePoint yet.
    /// </summary>
    procedure UploadPendingAttachments(DocumentNo: Code[250])
    var
        SharePointSetup: Record "SharePoint Setup";
        SharePointUpload: Record "SharePoint Intergration";
        WebUrl: Text;
        Errors: Text;
        UploadedCount: Integer;
        FailedCount: Integer;
    begin
        SharePointUpload.SetRange("Document No", DocumentNo);
        SharePointUpload.SetRange(Fetch_To_Sharepoint, true);
        SharePointUpload.SetRange(SP_URL_Returned, '');
        if SharePointUpload.IsEmpty() then begin
            Message(NothingToUploadMsg, DocumentNo);
            exit;
        end;

        Connect(SharePointSetup);

        if SharePointUpload.FindSet(true) then
            repeat
                ClearLastError();
                if TryUploadAttachment(SharePointSetup, SharePointUpload, WebUrl) then begin
                    SharePointUpload.SP_URL_Returned := CopyStr(WebUrl, 1, MaxStrLen(SharePointUpload.SP_URL_Returned));
                    SharePointUpload.Fetch_To_Sharepoint := false;
                    SharePointUpload.Polled := true;
                    SharePointUpload.Failure_reason := '';
                    UploadedCount += 1;
                end else begin
                    SharePointUpload.Failure_reason := CopyStr(GetLastErrorText(), 1, MaxStrLen(SharePointUpload.Failure_reason));
                    Errors += SharePointUpload."Original File Name" + ': ' + GetLastErrorText() + '\';
                    FailedCount += 1;
                end;
                SharePointUpload.Modify();
                Commit();
            until SharePointUpload.Next() = 0;

        if FailedCount = 0 then
            Message(UploadResultMsg, UploadedCount)
        else
            Message(UploadResultWithErrorsMsg, UploadedCount, FailedCount, Errors);
    end;

    procedure TestConnection()
    var
        SharePointSetup: Record "SharePoint Setup";
    begin
        Connect(SharePointSetup);
        Message(ConnectionOkMsg);
    end;

    local procedure Connect(var SharePointSetup: Record "SharePoint Setup")
    begin
        SharePointSetup.GetSetup();
        SharePointSetup.TestField("Tenant ID");
        SharePointSetup.TestField("Client ID");
        SharePointSetup.TestField("SharePoint Host Name");
        if not SharePointSetup.HasClientSecret() then
            Error(MissingSecretErr);

        AcquireAccessToken(SharePointSetup);
        DriveId := GetDriveId(SharePointSetup);
    end;

    [NonDebuggable]
    local procedure AcquireAccessToken(SharePointSetup: Record "SharePoint Setup")
    var
        OAuth2: Codeunit OAuth2;
        Scopes: List of [Text];
    begin
        Clear(AccessToken);
        Scopes.Add(GraphScopeTok);
        if not OAuth2.AcquireTokenWithClientCredentials(SharePointSetup."Client ID", SharePointSetup.GetClientSecret(),
            StrSubstNo(AuthorityUrlTok, SharePointSetup."Tenant ID"), '', Scopes, AccessToken)
        then
            Error(TokenErr);
        if AccessToken.IsEmpty() then
            Error(TokenErr);
    end;

    local procedure GetDriveId(SharePointSetup: Record "SharePoint Setup"): Text
    var
        Response: JsonObject;
        DrivesToken: JsonToken;
        DriveToken: JsonToken;
        NameToken: JsonToken;
        SiteId: Text;
        SitePath: Text;
    begin
        // Site: /sites/{host}:{path}  (root site when no path)
        SitePath := DelChr(SharePointSetup."Site Path", '<>', ' ');
        if (SitePath <> '') and (CopyStr(SitePath, 1, 1) <> '/') then
            SitePath := '/' + SitePath;
        if SitePath = '' then
            Response := SendGraphRequest('GET', GraphBaseUrlTok + '/sites/' + SharePointSetup."SharePoint Host Name")
        else
            Response := SendGraphRequest('GET', GraphBaseUrlTok + '/sites/' + SharePointSetup."SharePoint Host Name" + ':' + DelChr(SitePath, '>', '/'));
        SiteId := GetJsonText(Response, 'id');

        // Default library
        if SharePointSetup."Document Library" = '' then begin
            Response := SendGraphRequest('GET', GraphBaseUrlTok + '/sites/' + SiteId + '/drive');
            exit(GetJsonText(Response, 'id'));
        end;

        // Named library
        Response := SendGraphRequest('GET', GraphBaseUrlTok + '/sites/' + SiteId + '/drives?$select=id,name');
        if Response.Get('value', DrivesToken) then
            foreach DriveToken in DrivesToken.AsArray() do
                if DriveToken.AsObject().Get('name', NameToken) then
                    if LowerCase(NameToken.AsValue().AsText()) = LowerCase(SharePointSetup."Document Library") then
                        exit(GetJsonText(DriveToken.AsObject(), 'id'));

        Error(LibraryNotFoundErr, SharePointSetup."Document Library");
    end;

    [TryFunction]
    local procedure TryUploadAttachment(SharePointSetup: Record "SharePoint Setup"; SharePointUpload: Record "SharePoint Intergration"; var WebUrl: Text)
    var
        FileManagement: Codeunit "File Management";
        TempBlob: Codeunit "Temp Blob";
        Client: HttpClient;
        Request: HttpRequestMessage;
        Response: HttpResponseMessage;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        RequestHeaders: HttpHeaders;
        InStream: InStream;
        ResponseJson: JsonObject;
        ResponseText: Text;
        ServerFilePath: Text;
        FileName: Text;
        Url: Text;
    begin
        FileName := SharePointUpload."Unique File Name";
        if FileName = '' then
            FileName := SharePointUpload."Original File Name";

        ServerFilePath := SharePointSetup."Local Folder Path" + FileName;
        if not FileManagement.ServerFileExists(ServerFilePath) then
            Error(FileNotFoundErr, ServerFilePath);
        FileManagement.BLOBImportFromServerFile(TempBlob, ServerFilePath);
        TempBlob.CreateInStream(InStream);

        // PUT /drives/{id}/root:/{folder}/{document no}/{file}:/content
        Url := GraphBaseUrlTok + '/drives/' + DriveId + '/root:/' +
            BuildItemPath(SharePointUpload.Base_URL + '/' + SharePointUpload."Document No" + '/' + FileName) +
            ':/content?@microsoft.graph.conflictBehavior=rename';

        Content.WriteFrom(InStream);
        Content.GetHeaders(ContentHeaders);
        if ContentHeaders.Contains('Content-Type') then
            ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/octet-stream');

        Request.Method := 'PUT';
        Request.SetRequestUri(Url);
        Request.Content := Content;
        Request.GetHeaders(RequestHeaders);
        AddAuthorization(RequestHeaders);

        if not Client.Send(Request, Response) then
            Error(RequestFailedErr, Url);
        Response.Content.ReadAs(ResponseText);
        if not Response.IsSuccessStatusCode() then
            Error(GraphErr, Response.HttpStatusCode(), ResponseText);

        ResponseJson.ReadFrom(ResponseText);
        WebUrl := GetJsonText(ResponseJson, 'webUrl');
    end;

    local procedure SendGraphRequest(Method: Text; Url: Text) ResponseJson: JsonObject
    var
        Client: HttpClient;
        Request: HttpRequestMessage;
        Response: HttpResponseMessage;
        RequestHeaders: HttpHeaders;
        ResponseText: Text;
    begin
        Request.Method := Method;
        Request.SetRequestUri(Url);
        Request.GetHeaders(RequestHeaders);
        AddAuthorization(RequestHeaders);

        if not Client.Send(Request, Response) then
            Error(RequestFailedErr, Url);
        Response.Content.ReadAs(ResponseText);
        if not Response.IsSuccessStatusCode() then
            Error(GraphErr, Response.HttpStatusCode(), ResponseText);
        ResponseJson.ReadFrom(ResponseText);
    end;

    [NonDebuggable]
    local procedure AddAuthorization(var RequestHeaders: HttpHeaders)
    begin
        RequestHeaders.Add('Authorization', SecretStrSubstNo('Bearer %1', AccessToken));
    end;

    local procedure BuildItemPath(RawPath: Text): Text
    var
        Uri: Codeunit Uri;
        Segment: Text;
        Result: Text;
    begin
        // Escape each folder/file name, drop empty segments
        foreach Segment in RawPath.Replace('\', '/').Split('/') do
            if DelChr(Segment, '<>', ' ') <> '' then begin
                if Result <> '' then
                    Result += '/';
                Result += Uri.EscapeDataString(DelChr(Segment, '<>', ' '));
            end;
        exit(Result);
    end;

    local procedure GetJsonText(JsonObj: JsonObject; KeyName: Text): Text
    var
        Token: JsonToken;
    begin
        if JsonObj.Get(KeyName, Token) then
            if Token.IsValue() then
                exit(Token.AsValue().AsText());
        exit('');
    end;
}
