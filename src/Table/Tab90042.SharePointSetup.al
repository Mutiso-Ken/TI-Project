table 90042 "SharePoint Setup"
{
    Caption = 'SharePoint Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }
        field(2; "Tenant ID"; Text[100])
        {
            Caption = 'Tenant ID';
        }
        field(3; "Client ID"; Text[100])
        {
            Caption = 'Client ID';
        }
        field(4; "SharePoint Host Name"; Text[250])
        {
            Caption = 'SharePoint Host Name';
            ToolTip = 'Specifies the SharePoint host, for example contoso.sharepoint.com.';
        }
        field(5; "Site Path"; Text[250])
        {
            Caption = 'Site Path';
            ToolTip = 'Specifies the site path, for example /sites/ERP. Leave blank for the root site.';
        }
        field(6; "Document Library"; Text[250])
        {
            Caption = 'Document Library';
            ToolTip = 'Specifies the name of the document library. Leave blank for the default library (Documents).';
        }
        field(7; "Local Folder Path"; Text[250])
        {
            Caption = 'Local Folder Path';
            ToolTip = 'Specifies the server folder where attachments are saved before upload.';
        }
        field(8; "Local URL"; Text[250])
        {
            Caption = 'Local URL';
            ToolTip = 'Specifies the web address of the local folder.';
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    var
        ClientSecretKeyTok: Label 'SharePointSetupClientSecret', Locked = true;
        DefaultLocalFolderTok: Label 'C:\inetpub\wwwroot\Staff Portal\Portal\Downloads\', Locked = true;
        DefaultLocalUrlTok: Label 'https://self-service.rckkenya.org\\Downloads\', Locked = true;

    procedure GetSetup()
    begin
        if Get() then
            exit;
        Init();
        "Local Folder Path" := DefaultLocalFolderTok;
        "Local URL" := DefaultLocalUrlTok;
        Insert();
    end;

    [NonDebuggable]
    procedure SetClientSecret(NewSecret: SecretText)
    begin
        if NewSecret.IsEmpty() then begin
            if IsolatedStorage.Contains(ClientSecretKeyTok, DataScope::Company) then
                IsolatedStorage.Delete(ClientSecretKeyTok, DataScope::Company);
            exit;
        end;
        IsolatedStorage.Set(ClientSecretKeyTok, NewSecret, DataScope::Company);
    end;

    [NonDebuggable]
    procedure GetClientSecret() Secret: SecretText
    begin
        if IsolatedStorage.Contains(ClientSecretKeyTok, DataScope::Company) then
            IsolatedStorage.Get(ClientSecretKeyTok, DataScope::Company, Secret);
    end;

    procedure HasClientSecret(): Boolean
    begin
        exit(IsolatedStorage.Contains(ClientSecretKeyTok, DataScope::Company));
    end;
}
