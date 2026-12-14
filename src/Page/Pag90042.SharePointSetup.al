page 90042 "SharePoint Setup"
{
    Caption = 'SharePoint Setup';
    PageType = Card;
    SourceTable = "SharePoint Setup";
    ApplicationArea = All;
    UsageCategory = Administration;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Authentication)
            {
                Caption = 'Microsoft Entra App Registration';

                field("Tenant ID"; Rec."Tenant ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Microsoft Entra tenant ID (Directory ID).';
                }
                field("Client ID"; Rec."Client ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Application (client) ID of the app registration.';
                }
                field(ClientSecret; ClientSecretText)
                {
                    ApplicationArea = All;
                    Caption = 'Client Secret';
                    ExtendedDatatype = Masked;
                    ToolTip = 'Specifies the client secret of the app registration. It is stored in isolated storage.';

                    trigger OnValidate()
                    begin
                        Rec.SetClientSecret(ClientSecretText);
                        SetSecretPlaceholder();
                    end;
                }
            }
            group(SharePoint)
            {
                Caption = 'SharePoint';

                field("SharePoint Host Name"; Rec."SharePoint Host Name")
                {
                    ApplicationArea = All;
                }
                field("Site Path"; Rec."Site Path")
                {
                    ApplicationArea = All;
                }
                field("Document Library"; Rec."Document Library")
                {
                    ApplicationArea = All;
                }
            }
            group(Local)
            {
                Caption = 'Local Storage';

                field("Local Folder Path"; Rec."Local Folder Path")
                {
                    ApplicationArea = All;
                }
                field("Local URL"; Rec."Local URL")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TestConnection)
            {
                ApplicationArea = All;
                Caption = 'Test Connection';
                Image = TestFile;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ToolTip = 'Sign in to Microsoft Graph and look up the configured site and document library.';

                trigger OnAction()
                var
                    SharePointUploadMgt: Codeunit "SharePoint Upload Mgt.";
                begin
                    CurrPage.SaveRecord();
                    SharePointUploadMgt.TestConnection();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.GetSetup();
        SetSecretPlaceholder();
    end;

    var
        [NonDebuggable]
        ClientSecretText: Text;

    local procedure SetSecretPlaceholder()
    begin
        if Rec.HasClientSecret() then
            ClientSecretText := '********'
        else
            ClientSecretText := '';
    end;
}
