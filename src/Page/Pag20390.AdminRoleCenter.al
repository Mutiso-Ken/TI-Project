#pragma warning disable AA0005, AA0008, AA0018, AA0021, AA0072, AA0137, AA0201, AA0204, AA0206, AA0218, AA0228, AL0254, AL0424, AS0011, AW0006 // ForNAV settings
Page 50390 "Admin Role Center"
{
    Caption = 'Admin Role Center', Comment = '{Dependency=Match,"ProfileDescription_SMALLBUSINESS"}';
    PageType = RoleCenter;

    layout
    {
        area(rolecenter)
        {
            part(Control139; "Headline RC Business Manager")
            {
                ApplicationArea = Basic, Suite;
                Visible = false;
            }
            part(Control16; "O365 Activities")
            {
                AccessByPermission = TableData "Activities Cue" = I;
                ApplicationArea = Basic, Suite;
            }

            part(Control46; "Team Member Activities No Msgs")
            {
                ApplicationArea = Suite;
            }

            part(ApprovalsActivities; "Approvals Activities")
            {
                ApplicationArea = all;
            }
            part(AppraisalApprovalsActivities; "Appraisal Approvals Activities")
            {
                ApplicationArea = all;
            }
        }
    }

    actions
    {
        area(creation)
        {
            action("Sales Quote")
            {
                Visible = False;
                AccessByPermission = TableData "Sales Header" = IMD;
                ApplicationArea = Basic, Suite;
                Caption = 'Sales Quote';
                Image = NewSalesQuote;
                RunObject = Page "Sales Quote";
                RunPageMode = Create;
                ToolTip = 'Offer items or services to a customer.';
            }
            action("Sales Order")
            {
                Visible = False;
                AccessByPermission = TableData "Sales Header" = IMD;
                ApplicationArea = Basic, Suite;
                Caption = 'Sales Order';
                Image = NewOrder;
                RunObject = Page "Sales Order";
                RunPageMode = Create;
                ToolTip = 'Create a new sales order for items or services.';
            }
            action("Sales Invoice")
            {
                Visible = False;
                AccessByPermission = TableData "Sales Header" = IMD;
                ApplicationArea = Basic, Suite;
                Caption = 'Sales Invoice';
                Image = NewSalesInvoice;
                RunObject = Page "Sales Invoice";
                RunPageMode = Create;
                ToolTip = 'Create a new invoice for the sales of items or services. Invoice quantities cannot be posted partially.';
            }
            action("Purchase Quote")
            {
                Visible = False;
                AccessByPermission = TableData "Purchase Header" = IMD;
                ApplicationArea = Suite;
                Caption = 'Purchase Quote';
                Image = NewSalesQuote;
                RunObject = Page "Purchase Quote";
                RunPageMode = Create;
                ToolTip = 'Create a new purchase quote.';
            }
            action("<Page Purchase Order>")
            {
                Visible = False;
                AccessByPermission = TableData "Purchase Header" = IMD;
                ApplicationArea = Suite;
                Caption = 'Purchase Order';
                Image = NewOrder;
                RunObject = Page "Purchase Order";
                RunPageMode = Create;
                ToolTip = 'Create a new purchase order.';
            }
            action("Purchase Invoice")
            {
                Visible = False;
                //  AccessByPermission = TableData "Purchase Header" = IMD;
                ApplicationArea = Basic, Suite;
                Caption = 'Purchase Invoice';
                Image = NewPurchaseInvoice;
                RunObject = Page "Purchase Invoice";
                RunPageMode = Create;
                ToolTip = 'Create purchase invoices to mirror sales documents that vendors send to you. This enables you to record the cost of purchases and to track accounts payable. Posting purchase invoices dynamically updates inventory levels so that you can minimize inventory costs and provide better customer service. Purchase invoices can be created automatically from PDF or image files from your vendors by using the Incoming Documents feature.';
            }
        }
        area(processing)
        {
            group(New)
            {
                Visible = False;
                Caption = 'New';
                Image = New;
                action(Customer)
                {
                    AccessByPermission = TableData Customer = IMD;
                    ApplicationArea = Basic, Suite;
                    Caption = 'Customer';
                    Image = Customer;
                    RunObject = Page "Customer Card";
                    RunPageMode = Create;
                    ToolTip = 'Register a new customer.';
                }
                action(Vendor)
                {
                    AccessByPermission = TableData Vendor = IMD;
                    ApplicationArea = Basic, Suite;
                    Caption = 'Vendor';
                    Image = Vendor;
                    RunObject = Page "Vendor Card";
                    RunPageMode = Create;
                    ToolTip = 'Register a new vendor.';
                }
            }
            group(Payments)
            {
                Visible = False;
                Caption = 'Payments';
                action("Payment Reconciliation Journals")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Reconcile Imported Payments';
                    Image = ApplyEntries;
                    RunObject = Codeunit "Pmt. Rec. Journals Launcher";
                    ToolTip = 'Reconcile your bank account by importing transactions and applying them, automatically or manually, to open customer ledger entries, open vendor ledger entries, or open bank account ledger entries.';
                }
                action("Import Bank Transactions")
                {
                    AccessByPermission = TableData "Bank Export/Import Setup" = IMD;
                    ApplicationArea = Basic, Suite;
                    Caption = 'Import Bank Transactions...';
                    Image = Import;
                    RunObject = Codeunit "Pmt. Rec. Jnl. Import Trans.";
                    ToolTip = 'To start the process of reconciling new payments, import a bank feed or electronic file containing the related bank transactions.';
                }
                action("Register Customer Payments")
                {
                    AccessByPermission = TableData "Payment Registration Setup" = IMD;
                    ApplicationArea = Basic, Suite;
                    Caption = 'Register Customer Payments';
                    Image = Payment;
                    RunObject = Page "Payment Registration";
                    ToolTip = 'Process your customer payments by matching amounts received on your bank account with the related unpaid sales invoices, and then post the payments.';
                }
                action("Create Vendor Payments")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Create Vendor Payments';
                    Image = SuggestVendorPayments;
                    RunObject = Page "Vendor Ledger Entries";
                    RunPageView = where("Document Type" = filter(Invoice),
                                        "Remaining Amount" = filter(< 0),
                                        "Applies-to ID" = filter(''));
                    ToolTip = 'Opens vendor ledger entries for all vendors with invoices that have not been paid yet.';
                }
            }
            group(Reports)
            {
                Caption = 'Reports';
                group("Financial Statements")
                {
                    Visible = False;
                    Caption = 'Financial Statements';
                    Image = ReferenceData;
                    action("Balance Sheet")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Balance Sheet';
                        Image = "Report";
                        Promoted = true;
                        PromotedCategory = "Report";
                        PromotedIsBig = true;
                        RunObject = Report "Balance Sheet";
                        ToolTip = 'View your company''s assets, liabilities, and equity.';
                    }
                    action("Income Statement")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Income Statement';
                        Image = "Report";
                        Promoted = true;
                        PromotedCategory = "Report";
                        PromotedIsBig = true;
                        RunObject = Report "Income Statement";
                        ToolTip = 'View your company''s income and expenses.';
                    }
                    action("Statement of Cash Flows")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Statement of Cash Flows';
                        Image = "Report";
                        Promoted = true;
                        PromotedCategory = "Report";
                        PromotedIsBig = true;
                        RunObject = Report "Statement of Cashflows";
                        ToolTip = 'View a financial statement that shows how changes in balance sheet accounts and income affect the company''s cash holdings, displayed for operating, investing, and financing activities respectively.';
                    }
                    action("Statement of Retained Earnings")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Statement of Retained Earnings';
                        Image = "Report";
                        Promoted = true;
                        PromotedCategory = "Report";
                        PromotedIsBig = true;
                        RunObject = Report "Retained Earnings Statement";
                        ToolTip = 'View a report that shows your company''s changes in retained earnings for a specified period by reconciling the beginning and ending retained earnings for the period, using information such as net income from the other financial statements.';
                    }
                }
            }
            group(Setup)
            {
                Visible = False;
                Caption = 'Setup';
                Image = Setup;
                action("Company Settings")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Company Settings';
                    Image = CompanyInformation;
                    RunObject = Page "Company Information";
                    ToolTip = 'Enter the company name, address, and bank information that will be inserted on your business documents.';
                }
                action("Assisted Setup")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Assisted Setup';
                    Image = QuestionaireSetup;
                    RunObject = Page "Assisted Setup";
                    ToolTip = 'Set up core functionality such as sales tax, sending documents as email, and approval workflow by running through a few pages that guide you through the information.';
                }
                group("Services & Extensions")
                {
                    Caption = 'Services & Extensions';
                    Image = ServiceSetup;
                    action(Extensions)
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Extensions';
                        Image = NonStockItemSetup;
                        RunObject = Page "Extension Management";
                        ToolTip = 'Install Extensions for greater functionality of the system.';
                    }
                    action("Service Connections")
                    {
                        ApplicationArea = Service;
                        Caption = 'Service Connections';
                        Image = ServiceTasks;
                        RunObject = Page "Service Connections";
                        ToolTip = 'Enable and configure external services, such as exchange rate updates, Microsoft Social Engagement, and electronic bank integration.';
                    }
                }
            }
        }
        area(reporting)
        {
            group("Excel Reports")
            {
                Visible = False;
                Caption = 'Excel Reports';
                Image = Excel;
                action(ExcelTemplatesBalanceSheet)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Balance Sheet';
                    Image = "Report";
                    Promoted = true;
                    PromotedCategory = "Report";
                    PromotedIsBig = true;
                    RunObject = Codeunit "Run Template Balance Sheet";
                    ToolTip = 'Open a spreadsheet that shows your company''s assets, liabilities, and equity.';
                }
                action(ExcelTemplateIncomeStmt)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Income Statement';
                    Image = "Report";
                    Promoted = true;
                    PromotedCategory = "Report";
                    PromotedIsBig = true;
                    RunObject = Codeunit "Run Template Income Stmt.";
                    ToolTip = 'Open a spreadsheet that shows your company''s income and expenses.';
                }
                action(ExcelTemplateCashFlowStmt)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Cash Flow Statement';
                    Image = "Report";
                    Promoted = true;
                    PromotedCategory = "Report";
                    PromotedIsBig = true;
                    RunObject = Codeunit "Run Template CashFlow Stmt.";
                    ToolTip = 'Open a spreadsheet that shows how changes in balance sheet accounts and income affect the company''s cash holdings.';
                }
                action(ExcelTemplateRetainedEarn)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Retained Earnings Statement';
                    Image = "Report";
                    Promoted = true;
                    PromotedCategory = "Report";
                    PromotedIsBig = true;
                    RunObject = Codeunit "Run Template Retained Earn.";
                    ToolTip = 'Open a spreadsheet that shows your company''s changes in retained earnings based on net income from the other financial statements.';
                }
                action(ExcelTemplateTrialBalance)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Trial Balance';
                    Image = "Report";
                    Promoted = true;
                    PromotedCategory = "Report";
                    PromotedIsBig = true;
                    RunObject = Codeunit "Run Template Trial Balance";
                    ToolTip = 'Open a spreadsheet that shows a summary trial balance by account.';
                }
                action(ExcelTemplateAgedAccPay)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Aged Accounts Payable';
                    Image = "Report";
                    Promoted = true;
                    PromotedCategory = "Report";
                    PromotedIsBig = true;
                    RunObject = Codeunit "Run Template Aged Acc. Pay.";
                    ToolTip = 'Open a spreadsheet that shows a list of aged remaining balances for each vendor by period.';
                }
                action(ExcelTemplateAgedAccRec)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Aged Accounts Receivable';
                    Image = "Report";
                    Promoted = true;
                    PromotedCategory = "Report";
                    PromotedIsBig = true;
                    RunObject = Codeunit "Run Template Aged Acc. Rec.";
                    ToolTip = 'Open a spreadsheet that shows when customer payments are due or overdue by period.';
                }
            }
        }
        area(embedding)
        {
            ToolTip = 'Manage your business. See KPIs, trial balance, and favorite customers.';
            action(Customers)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Customers';
                RunObject = Page "Customer List";
                ToolTip = 'View or edit detailed information for the customers that you trade with. From each customer card, you can open related information, such as sales statistics and ongoing orders, and you can define special prices and line discounts that you grant if certain conditions are met.';
            }
            action(VendorsPage)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Vendors';
                RunObject = Page "Vendor List";
                ToolTip = 'View or edit detailed information for the vendors that you trade with. From each vendor card, you can open related information, such as purchase statistics and ongoing orders, and you can define special prices and line discounts that the vendor grants you if certain conditions are met.';
            }
            action(Items)
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Items';
                RunObject = Page "Item List";
                ToolTip = 'View or edit detailed information for the products that you trade in. The item card can be of type Inventory or Service to specify if the item is a physical unit or a labor time unit. Here you also define if items in inventory or on incoming orders are automatically reserved for outbound documents and whether order tracking links are created between demand and supply to reflect planning actions.';
            }
            action("Bank Accounts")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Bank Accounts';
                Image = BankAccount;
                RunObject = Page "Bank Account List";
                ToolTip = 'View or set up detailed information about your bank account, such as which currency to use, the format of bank files that you import and export as electronic payments, and the numbering of checks.';
            }
            action("Chart of Accounts")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Chart of Accounts';
                RunObject = Page "Chart of Accounts";
                ToolTip = 'View or organize the general ledger accounts that store your financial data. All values from business transactions or internal adjustments end up in designated G/L accounts. Business Central includes a standard chart of accounts that is ready to support businesses in your country, but you can change the default accounts and add new ones.';
            }
            action("Approvals")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Requests To Approve';
                RunObject = Page "Requests to Approve";
                ToolTip = 'View or organize the general ledger accounts that store your financial data. All values from business transactions or internal adjustments end up in designated G/L accounts. Business Central includes a standard chart of accounts that is ready to support businesses in your country, but you can change the default accounts and add new ones.';
            }
        }
        area(sections)
        {
            group(Finance)
            {
                Caption = 'Finance';
                Image = Journals;
                ToolTip = 'Collect and make payments, prepare statements, and reconcile bank accounts.';
                action(Action3)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Chart of Accounts';
                    RunObject = Page "Chart of Accounts";
                    ToolTip = 'View or organize the general ledger accounts that store your financial data. All values from business transactions or internal adjustments end up in designated G/L accounts. Business Central includes a standard chart of accounts that is ready to support businesses in your country, but you can change the default accounts and add new ones.';
                }
                action(GeneralJournals)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'General Journals';
                    Image = Journal;
                    RunObject = Page "General Journal Batches";
                    RunPageView = where("Template Type" = const(General),
                                        Recurring = const(false));
                    ToolTip = 'Post financial transactions directly to general ledger accounts and other accounts, such as bank, customer, vendor, and employee accounts. Posting with a general journal always creates entries on general ledger accounts. This is true even when, for example, you post a journal line to a customer account, because an entry is posted to a general ledger receivables account through a posting group.';
                }
                action("G/L Budgets")
                {
                    ApplicationArea = Suite;
                    Caption = 'G/L Budgets';
                    RunObject = Page "G/L Budget Names";
                    ToolTip = 'View summary information about the amount budgeted for each general ledger account in different time periods.';
                }
                action("Fixed Assets")
                {
                    ApplicationArea = FixedAssets;
                    Caption = 'Fixed Assets';
                    RunObject = Page "Fixed Asset List";
                    ToolTip = 'Manage periodic depreciation of your machinery or machines, keep track of your maintenance costs, manage insurance policies related to fixed assets, and monitor fixed asset statistics.';
                }
                action("Account Schedules")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Account Schedules';
                    RunObject = Page "Financial Reports";
                    ToolTip = 'Get insight into the financial data stored in your chart of accounts. Account schedules analyze figures in G/L accounts, and compare general ledger entries with general ledger budget entries. For example, you can view the general ledger entries as percentages of the budget entries. Account schedules provide the data for core financial statements and views, such as the Cash Flow chart.';
                }

                action("Sales Budgets")
                {
                    ApplicationArea = SalesBudget;
                    Caption = 'Sales Budgets';
                    RunObject = Page "Budget Names Sales";
                    ToolTip = 'Enter item sales values of type amount, quantity, or cost for expected item sales in different time periods. You can create sales budgets by items, customers, customer groups, or other dimensions in your business. The resulting sales budgets can be reviewed here or they can be used in comparisons with actual sales data in sales analysis reports.';
                    Visible = False;
                }
                action("Purchase Budgets")
                {
                    ApplicationArea = PurchaseBudget;
                    Caption = 'Purchase Budgets';
                    RunObject = Page "Budget Names Purchase";
                    ToolTip = 'Enter item purchases values of type amount, quantity, or cost for expected item purchases in different time periods. You can create purchase budgets by items, vendors, vendor groups, or other dimensions in your business. The resulting purchase budgets can be reviewed here or they can be used in comparisons with actual purchases data in purchase analysis reports.';
                    Visible = False;
                }
                action("Sales Analysis Reports")
                {
                    ApplicationArea = SalesAnalysis;
                    Caption = 'Sales Analysis Reports';
                    RunObject = Page "Analysis Report Sale";
                    ToolTip = 'Analyze the dynamics of your sales according to key sales performance indicators that you select, for example, sales turnover in both amounts and quantities, contribution margin, or progress of actual sales against the budget. You can also use the report to analyze your average sales prices and evaluate the sales performance of your sales force.';
                    Visible = False;
                }
                action("Purchase Analysis Reports")
                {
                    ApplicationArea = PurchaseAnalysis;
                    Caption = 'Purchase Analysis Reports';
                    RunObject = Page "Analysis Report Purchase";
                    ToolTip = 'Analyze the dynamics of your purchase volumes. You can also use the report to analyze your vendors'' performance and purchase prices.';
                    Visible = False;
                }
                action("Inventory Analysis Reports")
                {
                    ApplicationArea = InventoryAnalysis;
                    Caption = 'Inventory Analysis Reports';
                    RunObject = Page "Analysis Report Inventory";
                    ToolTip = 'Analyze the dynamics of your inventory according to key performance indicators that you select, for example inventory turnover. You can also use the report to analyze your inventory costs, in terms of direct and indirect costs, as well as the value and quantities of your different types of inventory.';
                    Visible = False;
                }
                action("VAT Reports")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'VAT Reports';
                    RunObject = Page "VAT Report List";
                    ToolTip = 'View VAT Reports.';
                    Visible = False;
                }
                action(Currencies)
                {
                    ApplicationArea = Suite;
                    Caption = 'Currencies';
                    Image = Currency;
                    RunObject = Page Currencies;
                    ToolTip = 'View the different currencies that you trade in or update the exchange rates by getting the latest rates from an external service provider.';
                }
                action(Employees)
                {
                    ApplicationArea = BasicHR;
                    Caption = 'Employees';
                    RunObject = Page "Employee List";
                    ToolTip = 'View or modify employees'' details and related information, such as qualifications and pictures, or register and analyze employee absence. Keeping up-to-date records about your employees simplifies personnel tasks. For example, if an employee''s address changes, you register this on the employee card.';
                    Visible = False;
                }
                action("VAT Statements")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'VAT Statements';
                    RunObject = Page "VAT Statement Names";
                    ToolTip = 'View a statement of posted VAT amounts, calculate your VAT settlement amount for a certain period, such as a quarter, and prepare to send the settlement to the tax authorities.';
                    Visible = False;
                }
                action(Dimensions)
                {
                    ApplicationArea = Suite;
                    Caption = 'Dimensions';
                    RunObject = Page Dimensions;
                    ToolTip = 'View or edit dimensions, such as area, project, or department, that you can assign to sales and purchase documents to distribute costs and analyze transaction history.';
                }
                action(AccountingPeriods)
                {
                    ApplicationArea = Suite;
                    Caption = 'Accounting Periods';
                    RunObject = Page "Accounting Periods";
                    // ToolTip = 'View or edit dimensions, such as area, project, or department, that you can assign to sales and purchase documents to distribute costs and analyze transaction history.';
                }
            }
            group("Cash Management")
            {
                Caption = 'Cash Management';
                ToolTip = 'Process incoming and outgoing payments. Set up bank accounts and service connections for electronic banking.';
                action(Action23)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Bank Accounts';
                    Image = BankAccount;
                    RunObject = Page "Bank Account List";
                    ToolTip = 'View or set up detailed information about your bank account, such as which currency to use, the format of bank files that you import and export as electronic payments, and the numbering of checks.';
                }
                action("Cash Flow Manual Revenues")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Cash Flow Manual Revenues';
                    RunObject = Page "Cash Flow Manual Revenues";
                    ToolTip = 'Record manual revenues, such as rental income, interest from financial assets, or new private capital to be used in cash flow forecasting.';
                    Visible = False;
                }
                action("Cash Flow Manual Expenses")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Cash Flow Manual Expenses';
                    RunObject = Page "Cash Flow Manual Expenses";
                    ToolTip = 'Record manual expenses, such as salaries, interest on credit, or planned investments to be used in cash flow forecasting.';
                    Visible = False;
                }
                action(CashReceiptJournals)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Cash Receipt Journals';
                    Image = Journals;
                    RunObject = Page "General Journal Batches";
                    RunPageView = where("Template Type" = const("Cash Receipts"),
                                        Recurring = const(false));
                    ToolTip = 'Register received payments by manually applying them to the related customer, vendor, or bank ledger entries. Then, post the payments to G/L accounts and thereby close the related ledger entries.';
                }
                action(PaymentJournals)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Payment Journals';
                    Image = Journals;
                    RunObject = Page "General Journal Batches";
                    RunPageView = where("Template Type" = const(Payments),
                                        Recurring = const(false));
                    ToolTip = 'Register payments to vendors. A payment journal is a type of general journal that is used to post outgoing payment transactions to G/L, bank, customer, vendor, employee, and fixed assets accounts. The Suggest Vendor Payments functions automatically fills the journal with payments that are due. When payments are posted, you can export the payments to a bank file for upload to your bank if your system is set up for electronic banking. You can also issue computer checks from the payment journal.';
                }

                action("Bank Acc. Reconciliation")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Bank Acc. Reconciliation';
                    Image = BankAccount;
                    RunObject = Page "Bank Acc. Reconciliation List";
                }
                action("Bank Acc. Statements")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Bank Acc. Statements';
                    Image = BankAccountStatement;
                    RunObject = Page "Bank Account Statement List";
                    ToolTip = 'View statements for selected bank accounts. For each bank transaction, the report shows a description, an applied amount, a statement amount, and other information.';
                }
                action("Payment Recon. Journals")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Payment Recon. Journals';
                    Image = ApplyEntries;
                    RunObject = Page "Pmt. Reconciliation Journals";
                    ToolTip = 'Reconcile unpaid documents automatically with their related bank transactions by importing a bank statement feed or file. In the payment reconciliation journal, incoming or outgoing payments on your bank are automatically, or semi-automatically, applied to their related open customer or vendor ledger entries. Any open bank account ledger entries related to the applied customer or vendor ledger entries will be closed when you choose the Post Payments and Reconcile Bank Account action. This means that the bank account is automatically reconciled for payments that you post with the journal.';
                    Visible = False;
                }
                action("Direct Debit Collections")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Direct Debit Collections';
                    RunObject = Page "Direct Debit Collections";
                    ToolTip = 'Instruct your bank to withdraw payment amounts from your customer''s bank account and transfer them to your company''s account. A direct debit collection holds information about the customer''s bank account, the affected sales invoices, and the customer''s agreement, the so-called direct-debit mandate. From the resulting direct-debit collection entry, you can then export an XML file that you send or upload to your bank for processing.';
                    Visible = False;
                }
                action("Payment Terms")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Payment Terms';
                    Image = Payment;
                    RunObject = Page "Payment Terms";
                    ToolTip = 'Set up the payment terms that you select from on customer cards to define when the customer must pay, such as within 14 days.';
                    Visible = False;
                }
            }
            group("Grant Management")
            {

                Caption = 'Grant Management';
                ToolTip = 'Manage grants, donors, implementing partners, and the pre-award pipeline.';

                group("Funds Sourcing")
                {
                    Caption = 'Funds Sourcing';
                    Visible = false;
                    action("Concept Notes")
                    {
                        ApplicationArea = All;
                        Caption = 'Concept Notes';
                        RunObject = page "Concept Notes";
                    }
                    action("Proposals")
                    {
                        ApplicationArea = All;
                        Caption = 'Proposals';
                        RunObject = page "Proposals List";
                    }
                }
                group("Pre-Award Phase")
                {
                    Caption = 'Pre-Award Phase';
                    Visible = false;
                    action("Partners Pending Approval")
                    {
                        ApplicationArea = All;
                        Caption = 'Partners Pending Approval';
                        RunObject = page "Contact List";
                    }
                    action("Partners")
                    {
                        ApplicationArea = All;
                        Caption = 'Partners';
                        RunObject = page "Partners List";
                    }
                    action("Requests for Application")
                    {
                        ApplicationArea = All;
                        Caption = 'Requests for Application';
                        RunObject = page "Sub Award List";
                    }
                    action("Received Bids")
                    {
                        ApplicationArea = All;
                        Caption = 'Received Bids';
                        RunObject = page "RFA Partner List";
                    }
                    action("Evaluation of Applications")
                    {
                        ApplicationArea = All;
                        Caption = 'Evaluation of Applications';
                        RunObject = page "Evaluation";
                        RunPageView = where(Stage = filter(<> "Peer Review"));
                        // Matches the legacy system's own filter verbatim — its "Evaluation of Applications" and
                        // "Technical Review" actions below overlap on Stage = Technical Review in the
                        // source project too; not fixed here so the arrangement stays faithful to the original.
                    }
                    action("Peer Review")
                    {
                        ApplicationArea = All;
                        Caption = 'Peer Review';
                        RunObject = page "Evaluation";
                        RunPageView = where(Stage = filter("Peer Review"));
                    }
                    action("Technical Review")
                    {
                        ApplicationArea = All;
                        Caption = 'Technical Review';
                        RunObject = page "Evaluation";
                        RunPageView = where(Stage = filter("Technical Review"));
                    }
                }
                group("Sub-Award Implementation")
                {
                    Caption = 'Sub-Award Implementation';
                    Visible = false;
                    action("Advance Requests")
                    {
                        // TODO(grants-merge): this duplicates TI's existing imprest workflow — see
                        // Tab51081.GrantsRequestHeader.al header comment before activating for real use.
                        ApplicationArea = All;
                        Caption = 'Advance Requests';
                        RunObject = page "Grants Open Requests";
                    }
                    action("Released Advance Requests")
                    {
                        ApplicationArea = All;
                        Caption = 'Released Advance Requests';
                        RunObject = page "Grants Released Requests";
                    }
                }
                action("Donors")
                {
                    ApplicationArea = All;
                    Caption = 'Donors';
                    RunObject = page "Dimension Values";
                    RunPageView = where("Dimension Code" = filter('DONOR'));
                }
                action("Grants - Active")
                {
                    ApplicationArea = All;
                    Caption = 'Grants - Active';
                    RunObject = page "Grants - Active";
                }
                action("Grants - Blocked")
                {
                    ApplicationArea = All;
                    Caption = 'Grants - Blocked';
                    RunObject = page "Grants - Blocked";
                }
                action("SpeedKey Setup")
                {
                    ApplicationArea = All;
                    Caption = 'SpeedKey Setup';
                    RunObject = page "SpeedKey Setup";
                }
                group("Grant Reports")
                {
                    Caption = 'Reports';
                    action("Grant Details")
                    {
                        ApplicationArea = All;
                        Caption = 'Grant Details';
                        RunObject = report "Grant Details";
                    }
                    action("Grant ExpenditureII")
                    {
                        ApplicationArea = All;
                        Caption = 'Transaction Listing';
                        RunObject = report "Grant ExpenditureII";
                    }
                    action("Detailed Grant Expenditure")
                    {
                        ApplicationArea = All;
                        Caption = 'Detailed Transaction Listing';
                        RunObject = report "Detailed Grant Expenditure";
                    }
                    action("Grant Budget Report")
                    {
                        ApplicationArea = All;
                        Caption = 'Detailed Grant Budget Lines';
                        RunObject = report "Grant Budget Report";
                    }
                    action("Consol. Budg.-Exp. Per Grant")
                    {
                        ApplicationArea = All;
                        Caption = 'Consolidated Budget/Expenditure Per Grant';
                        RunObject = report "Consol. Budg.-Exp. Per Grant";
                    }
                    action("Consolidated Grants Report")
                    {
                        ApplicationArea = All;
                        Caption = 'Consolidated Budget/Expenditure';
                        RunObject = report "Consolidated Grants Report";
                    }
                    action("Grant Budget-Expenditure Rpt")
                    {
                        ApplicationArea = All;
                        Caption = 'Detailed Grant Budget-Expenditure';
                        RunObject = report "Grant Budget-Expenditure Rpt";
                    }
                    action("Grant Expenditures-Budget Rpt")
                    {
                        ApplicationArea = All;
                        Caption = 'Detailed Grant Expenditure-Budget';
                        RunObject = report "Grant Expenditures-Budget Rpt";
                    }
                }
            }
            group(Procurement)
            {

                Caption = 'Procurement';
                ToolTip = 'Procurement requests (tenders, RFQs, direct procurement, RFP) and vendor registration review.';

                group("Procurement Setup")
                {

                    Caption = 'Procurement Setup';
                    action("ProcurementSetupCard")
                    {

                        ApplicationArea = All;
                        Caption = 'Setup';
                        Image = Setup;
                        RunObject = page "Procurement Setup";
                    }
                    action("Procurement Years")
                    {
                        ApplicationArea = All;
                        Caption = 'Procurement Years';
                        Image = Calendar;
                        RunObject = page "Procurement Years";
                    }
                    action("Procurement Categories")
                    {
                        ApplicationArea = All;
                        Caption = 'Procurement Categories';
                        Image = Calendar;
                        RunObject = page "Procurement Categories";
                    }
                    action("Prequalified Suppliers")
                    {
                        ApplicationArea = All;
                        Caption = 'Prequalified Suppliers';
                        Image = Vendor;
                        RunObject = page "Prequalified Suppliers";
                    }
                    action("Supplier Categories")
                    {
                        ApplicationArea = All;
                        Caption = 'Supplier Categories';
                        RunObject = page "Supplier Category";
                    }
                }
                // group("Prospective Vendors")
                // {
                //     Caption = 'Prospective Vendors';
                action("Vendor Onboarding")
                {
                    ApplicationArea = All;
                    Caption = 'Vendor Onboarding';
                    ToolTip = 'Onboard a new vendor for e-Procurement portal access.';
                    RunObject = page "Vendor Onboarding List";
                    Image = NewCustomer;
                }
                // action("Vendor Registration - Pending Review")
                // {
                //     ApplicationArea = All;
                //     Caption = 'Vendor Registration - Pending Review';
                //     RunObject = page "Vendor Registration Review";
                //     RunPageView = where(Status = filter(New | "In Review"));
                // }
                // action("Vendor Registration - Approved")
                // {
                //     ApplicationArea = All;
                //     Caption = 'Vendor Registration - Approved';
                //     RunObject = page "Vendor Registration Review";
                //     RunPageView = where(Status = filter(Approved));
                // }
                // action("Vendor Registration - Rejected")
                // {
                //     ApplicationArea = All;
                //     Caption = 'Vendor Registration - Rejected';
                //     RunObject = page "Vendor Registration Review";
                //     RunPageView = where(Status = filter(Rejected));
                // }
                // action("Vendors")
                // {
                //     ApplicationArea = All;
                //     Caption = 'Vendors';
                //     RunObject = page "Vendor List";
                // }
                // }
                // group("Procurement Plan")
                // {
                //     Caption = 'Procurement Plan';
                //     action("Open Procurement List")
                //     {
                //         ApplicationArea = All;
                //         Caption = 'Open Procurement List';
                //         Image = List;
                //         RunObject = page "Open Procurement Plan List";
                //     }
                //     action("Pending Procurement List")
                //     {
                //         ApplicationArea = All;
                //         Caption = 'Pending Procurement List';
                //         Image = List;
                //         RunObject = page "Pending Procurement Plan List";
                //     }
                //     action("Approved Procurement List")
                //     {
                //         ApplicationArea = All;
                //         Caption = 'Approved Procurement List';
                //         Image = List;
                //         RunObject = page "Approved Procurement Plan List";
                //     }
                //     action("Procurement Plans")
                //     {
                //         ApplicationArea = All;
                //         Caption = 'Procurement Plans';
                //         Image = List;
                //         RunObject = page "Procurement Plan";
                //     }
                // }
                group("Purchase Requisitions")
                {

                    Caption = 'Purchase Requisitions';
                    Image = Purchasing;
                    ToolTip = 'Raise, track, and approve purchase requisitions ahead of procurement.';
                    // action(Requisitions)
                    // {
                    //     ApplicationArea = Basic, Suite;
                    //     Caption = 'New Purchase Requisition';
                    //     RunObject = Page "Task Order";
                    // }
                    action("Pending Purchase Requisition")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Pending Purchase Requisition';
                        RunObject = Page "Pending Purchase Requisition";
                    }
                    action("Approved Purchase Requisition")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Approved Purchase Requisition';
                        RunObject = Page "Posted Purchase Requisitions";
                    }
                    action("Completed Purchase Requisition")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Completed Purchase Requisition';
                        RunObject = Page "Completed  Purchase Req.";
                    }
                    action("Procurement Process Initiated")
                    {

                        ApplicationArea = Basic, Suite;
                        Caption = 'Procurement Process Initiated';
                        RunObject = Page "Proc.Process Request Initiated";
                    }
                    action("Rejected Purchase Requisition")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Rejected Purchase Requisition';
                        RunObject = Page "Rej. Purch. Requisition List";
                        Visible = false;
                    }
                    group("PurchReqReports")
                    {

                        Caption = 'Reports';
                        action("Purchase Requisition Report")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Purchase Requisition';
                            RunObject = report "Purchase Requisition";
                        }
                        action("Purchase Requisition Due")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Purchase Requisition Due';
                            RunObject = report "Purchase Requisition Due";
                        }
                        action("Item Purchasing Trends")
                        {
                            ApplicationArea = Basic, Suite;
                            Caption = 'Item Purchasing Trends';
                            RunObject = report "Item Purchasing Trends";
                        }
                    }
                }

                group(RFQ)
                {
                    Caption = 'RFQ';
                    action("RFQs")
                    {
                        ApplicationArea = All;
                        Caption = 'RFQs';
                        RunObject = page "Procurement Request List";
                        RunPageView = where("Procurement Method" = filter(RFQ));
                        Visible = false;
                    }
                    action("Quotation List")
                    {
                        ApplicationArea = All;
                        Caption = 'Quotation List';
                        Image = List;
                        RunObject = page "Quotation List";
                    }
                    action("Sent Quotation List")
                    {
                        ApplicationArea = All;
                        Caption = 'Advertised Quotation List';
                        Image = AlternativeAddress;
                        RunObject = page "Sent Quotation List";
                    }
                    action("Quotation Evaluation List")
                    {
                        ApplicationArea = All;
                        Caption = 'Quotation Evaluation List';
                        Image = BankAccountLedger;
                        RunObject = page "Quotation Evaluation List";
                    }
                    action("Quotations Awarded")
                    {
                        ApplicationArea = All;
                        Caption = 'Quotations Awarded';
                        Image = Certificate;
                        RunObject = page "Quotations Awarded";
                    }
                }
                group("Direct Procurement")
                {
                    Caption = 'Direct Procurement';
                    action("Direct Procurement List")
                    {
                        Caption = 'Direct Procurement List';
                        Image = DisableBreakpoint;
                        ApplicationArea = all;
                        RunObject = page "Direct Procurement List";
                    }
                    action("Awrded Direct Procurement List")
                    {
                        Caption = 'Awarded Direct Procurement List';
                        Image = Certificate;
                        ApplicationArea = all;
                        RunObject = page "Awrded Direct Procurement List";
                    }
                    action("Direct Procurement List-Orders")
                    {
                        Caption = 'Direct Procurement- Created Orders';
                        Image = BankAccountLedger;
                        ApplicationArea = all;
                        RunObject = page "Direct Procurement List-Orders";
                    }
                }
                group("TendersGrp")
                {

                    Caption = 'Tenders';
                    action("Tenders")
                    {
                        ApplicationArea = All;
                        Caption = 'Tenders';
                        RunObject = page "Procurement Request List";
                        RunPageView = where("Procurement Method" = filter(Tender));
                    }
                    action("Tender List")
                    {
                        ApplicationArea = All;
                        Caption = 'Tender List';
                        Image = DisableBreakpoint;
                        RunObject = page "Tender List";
                    }
                }
                action("Procurement Requests - All")
                {
                    ApplicationArea = All;
                    Caption = 'Procurement Requests - All';
                    RunObject = page "Procurement Request List";
                }
                action("Procurement Requests - Pending Approval")
                {
                    ApplicationArea = All;
                    Caption = 'Procurement Requests - Pending Approval';
                    RunObject = page "Procurement Request List";
                    RunPageView = where(Status = filter("Pending Approval"));
                }
                group(Misisons)
                {
                    action("ProcApproved Mission Proposals")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Approved Mission Proposals';
                        RunObject = Page "Approved Mission Proposals";
                    }
                    action("ProcCompleted Mission Proposals")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Completed Mission Proposals';
                        RunObject = Page "Completed Mission Proposals";
                    }
                }

                group(PurchaseOrders)
                {

                    Caption = 'Purchase Orders';
                    action(PurchOrder)
                    {
                        ApplicationArea = All;
                        Caption = 'Purchase Orders - Open';
                        RunObject = Page "Purchase Order List Open";
                    }
                    action(PurchOrderPendingApproval)
                    {
                        ApplicationArea = All;
                        Caption = 'Purchase Orders - Pending Approval';
                        RunObject = Page "Purchase Order Pending Approva";
                    }
                    action(PurchOrderApproved)
                    {
                        ApplicationArea = All;
                        Caption = 'Purchase Orders - Approved';
                        RunObject = Page "Purchase Order Approved";
                    }
                    action(PurchOrderAll)
                    {
                        ApplicationArea = All;
                        Caption = 'Purchase Orders - All';
                        RunObject = Page "Purchase Order List";
                    }
                }
            }


            group(Sales)
            {
                Caption = 'Sales';
                Image = Sales;
                ToolTip = 'Make quotes, orders, and credit memos to customers. Manage customers and view transaction history.';
                action(Sales_CustomerList)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Customers';
                    RunObject = Page "Customer List";
                    ToolTip = 'View or edit detailed information for the customers that you trade with. From each customer card, you can open related information, such as sales statistics and ongoing orders, and you can define special prices and line discounts that you grant if certain conditions are met.';
                }
                action(Action129)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Items';
                    RunObject = Page "Item List";
                    ToolTip = 'View or edit detailed information for the products that you trade in. The item card can be of type Inventory or Service to specify if the item is a physical unit or a labor time unit.';
                }
                action("Item Charges")
                {
                    ApplicationArea = Suite;
                    Caption = 'Item Charges';
                    RunObject = Page "Item Charges";
                    ToolTip = 'View or edit the codes for item charges that you can assign to purchase and sales transactions to include any added costs, such as freight, physical handling, and insurance that you incur when purchasing or selling items. This is important to ensure correct inventory valuation. For purchases, the landed cost of a purchased item consists of the vendor''s purchase price and all additional direct item charges that can be assigned to individual receipts or return shipments. For sales, knowing the cost of shipping sold items can be as vital to your company as knowing the landed cost of purchased items.';
                    Visible = False;
                }
                action("Sales Quotes")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Sales Quotes';
                    RunObject = Page "Sales Quotes";
                    ToolTip = 'Make offers to customers to sell certain products on certain delivery and payment terms. While you negotiate with a customer, you can change and resend the sales quote as much as needed. When the customer accepts the offer, you convert the sales quote to a sales invoice or a sales order in which you process the sale.';
                    Visible = False;
                }
                action("Sales Orders")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Sales Orders';
                    RunObject = Page "Sales Order List";
                    ToolTip = 'Record your agreements with customers to sell certain products on certain delivery and payment terms. Sales orders, unlike sales invoices, allow you to ship partially, deliver directly from your vendor to your customer, initiate warehouse handling, and print various customer-facing documents. Sales invoicing is integrated in the sales order process.';
                    Visible = False;
                }
                action("Blanket Sales Orders")
                {
                    ApplicationArea = Suite;
                    Caption = 'Blanket Sales Orders';
                    Image = Reminder;
                    RunObject = Page "Blanket Sales Orders";
                    ToolTip = 'Use blanket sales orders as a framework for a long-term agreement between you and your customers to sell large quantities that are to be delivered in several smaller shipments over a certain period of time. Blanket orders often cover only one item with predetermined delivery dates. The main reason for using a blanket order rather than a sales order is that quantities entered on a blanket order do not affect item availability and thus can be used as a worksheet for monitoring, forecasting, and planning purposes..';
                    Visible = False;
                }
                action("Sales Invoices")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Sales Invoices';
                    RunObject = Page "Sales Invoice List";
                    ToolTip = 'Register your sales to customers and invite them to pay according to the delivery and payment terms by sending them a sales invoice document. Posting a sales invoice registers shipment and records an open receivable entry on the customer''s account, which will be closed when payment is received. To manage the shipment process, use sales orders, in which sales invoicing is integrated.';
                }
                action("Sales Credit Memos")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Sales Credit Memos';
                    RunObject = Page "Sales Credit Memos";
                    ToolTip = 'Revert the financial transactions involved when your customers want to cancel a purchase or return incorrect or damaged items that you sent to them and received payment for. To include the correct information, you can create the sales credit memo from the related posted sales invoice or you can create a new sales credit memo with copied invoice information. If you need more control of the sales return process, such as warehouse documents for the physical handling, use sales return orders, in which sales credit memos are integrated. Note: If an erroneous sale has not been paid yet, you can simply cancel the posted sales invoice to automatically revert the financial transaction.';
                }
                action("Sales Return Orders")
                {
                    ApplicationArea = SalesReturnOrder;
                    Caption = 'Sales Return Orders';
                    RunObject = Page "Sales Return Order List";
                    ToolTip = 'Compensate your customers for incorrect or damaged items that you sent to them and received payment for. Sales return orders support warehouse documents for the item handling, the ability to return items from multiple sales documents with one return, and automatic creation of related sales credit memos or other return-related documents, such as a replacement sales order.';
                    Visible = False;
                }
                action(Reminders)
                {
                    ApplicationArea = Suite;
                    Caption = 'Reminders';
                    Image = Reminder;
                    RunObject = Page "Reminder List";
                    ToolTip = 'Remind customers about overdue amounts based on reminder terms and the related reminder levels. Each reminder level includes rules about when the reminder will be issued in relation to the invoice due date or the date of the previous reminder and whether interests are added. Reminders are integrated with finance charge memos, which are documents informing customers of interests or other money penalties for payment delays.';
                    Visible = False;
                }
                action("Finance Charge Memos")
                {
                    ApplicationArea = Suite;
                    Caption = 'Finance Charge Memos';
                    Image = FinChargeMemo;
                    RunObject = Page "Finance Charge Memo List";
                    ToolTip = 'Send finance charge memos to customers with delayed payments, typically following a reminder process. Finance charges are calculated automatically and added to the overdue amounts on the customer''s account according to the specified finance charge terms and penalty/interest amounts.';
                    Visible = False;
                }
                action("Posted Sales Invoices")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Posted Sales Invoices';
                    RunObject = Page "Posted Sales Invoices";
                    ToolTip = 'Open the list of posted sales invoices.';
                }
                action("Posted Sales Credit Memos")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Posted Sales Credit Memos';
                    RunObject = Page "Posted Sales Credit Memos";
                    ToolTip = 'Open the list of posted sales credit memos.';
                }
                action("Posted Sales Return Receipts")
                {
                    ApplicationArea = SalesReturnOrder;
                    Caption = 'Posted Sales Return Receipts';
                    RunObject = Page "Posted Return Receipts";
                    ToolTip = 'Open the list of posted sales return receipts.';
                    Visible = False;
                }
                action("Issued Reminders")
                {
                    ApplicationArea = Suite;
                    Caption = 'Issued Reminders';
                    Image = OrderReminder;
                    RunObject = Page "Issued Reminder List";
                    ToolTip = 'View the list of issued reminders.';
                    Visible = False;
                }
                action("Issued Finance Charge Memos")
                {
                    ApplicationArea = Suite;
                    Caption = 'Issued Finance Charge Memos';
                    Image = PostedMemo;
                    RunObject = Page "Issued Fin. Charge Memo List";
                    ToolTip = 'View the list of issued finance charge memos.';
                    Visible = False;
                }
            }
            group(Purchasing)
            {
                Caption = 'Purchasing';
                Image = AdministrationSalesPurchases;
                ToolTip = 'Manage purchase invoices and credit memos. Maintain vendors and their history.';
                action(Purchase_VendorList)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Vendors';
                    RunObject = Page "Vendor List";
                    ToolTip = 'View or edit detailed information for the vendors that you trade with. From each vendor card, you can open related information, such as purchase statistics and ongoing orders, and you can define special prices and line discounts that the vendor grants you if certain conditions are met.';
                }
                action("Incoming Documents")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Incoming Documents';
                    Gesture = None;
                    RunObject = Page "Incoming Documents";
                    ToolTip = 'Handle incoming documents, such as vendor invoices in PDF or as image files, that you can manually or automatically convert to document records, such as purchase invoices. The external files that represent incoming documents can be attached at any process stage, including to posted documents and to the resulting vendor, customer, and general ledger entries.';
                    Visible = False;
                }
                action(Action131)
                {
                    ApplicationArea = Suite;
                    Caption = 'Item Charges';
                    RunObject = Page "Item Charges";
                    ToolTip = 'View or edit the codes for item charges that you can assign to purchase and sales transactions to include any added costs, such as freight, physical handling, and insurance that you incur when purchasing or selling items. This is important to ensure correct inventory valuation. For purchases, the landed cost of a purchased item consists of the vendor''s purchase price and all additional direct item charges that can be assigned to individual receipts or return shipments. For sales, knowing the cost of shipping sold items can be as vital to your company as knowing the landed cost of purchased items.';
                    Visible = False;
                }
                action("Purchase Quotes")
                {
                    ApplicationArea = Suite;
                    Caption = 'Purchase Quotes';
                    RunObject = Page "Purchase Quotes";
                    ToolTip = 'Create purchase quotes to represent your request for quotes from vendors. Quotes can be converted to purchase orders.';
                }
                action("<Page Purchase Orders>")
                {
                    ApplicationArea = Suite;
                    Caption = 'Purchase Orders';
                    RunObject = Page "Purchase Order List";
                    ToolTip = 'Create purchase orders to mirror sales documents that vendors send to you. This enables you to record the cost of purchases and to track accounts payable. Posting purchase orders dynamically updates inventory levels so that you can minimize inventory costs and provide better customer service. Purchase orders allow partial receipts, unlike with purchase invoices, and enable drop shipment directly from your vendor to your customer. Purchase orders can be created automatically from PDF or image files from your vendors by using the Incoming Documents feature.';
                }
                action("Blanket Purchase Orders")
                {
                    ApplicationArea = Suite;
                    Caption = 'Blanket Purchase Orders';
                    RunObject = Page "Blanket Purchase Orders";
                    ToolTip = 'Use blanket purchase orders as a framework for a long-term agreement between you and your vendors to buy large quantities that are to be delivered in several smaller shipments over a certain period of time. Blanket orders often cover only one item with predetermined delivery dates. The main reason for using a blanket order rather than a purchase order is that quantities entered on a blanket order do not affect item availability and thus can be used as a worksheet for monitoring, forecasting, and planning purposes.';
                    Visible = False;
                }
                action("<Page Purchase Invoices>")
                {
                    ApplicationArea = Basic, Suite;
                    AccessByPermission = TableData "Purchase Header" = IMD;
                    Caption = 'Purchase Invoices';
                    RunObject = Page "Purchase Invoices";
                    ToolTip = 'Create purchase invoices to mirror sales documents that vendors send to you. This enables you to record the cost of purchases and to track accounts payable. Posting purchase invoices dynamically updates inventory levels so that you can minimize inventory costs and provide better customer service. Purchase invoices can be created automatically from PDF or image files from your vendors by using the Incoming Documents feature.';
                }
                action("<Page Purchase Credit Memos>")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Purchase Credit Memos';
                    RunObject = Page "Purchase Credit Memos";
                    ToolTip = 'Create purchase credit memos to mirror sales credit memos that vendors send to you for incorrect or damaged items that you have paid for and then returned to the vendor. If you need more control of the purchase return process, such as warehouse documents for the physical handling, use purchase return orders, in which purchase credit memos are integrated. Purchase credit memos can be created automatically from PDF or image files from your vendors by using the Incoming Documents feature. Note: If you have not yet paid for an erroneous purchase, you can simply cancel the posted purchase invoice to automatically revert the financial transaction.';
                }
                action("Purchase Return Orders")
                {
                    ApplicationArea = SalesReturnOrder;
                    Caption = 'Purchase Return Orders';
                    RunObject = Page "Purchase Return Order List";
                    ToolTip = 'Create purchase return orders to mirror sales return documents that vendors send to you for incorrect or damaged items that you have paid for and then returned to the vendor. Purchase return orders enable you to ship back items from multiple purchase documents with one purchase return and support warehouse documents for the item handling. Purchase return orders can be created automatically from PDF or image files from your vendors by using the Incoming Documents feature. Note: If you have not yet paid for an erroneous purchase, you can simply cancel the posted purchase invoice to automatically revert the financial transaction.';
                    Visible = False;
                }
                action("<Page Posted Purchase Invoices>")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Posted Purchase Invoices';
                    RunObject = Page "Posted Purchase Invoices";
                    ToolTip = 'Open the list of posted purchase invoices.';
                }
                action("<Page Posted Purchase Credit Memos>")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Posted Purchase Credit Memos';
                    RunObject = Page "Posted Purchase Credit Memos";
                    ToolTip = 'Open the list of posted purchase credit memos.';
                }
                action("<Page Posted Purchase Receipts>")
                {
                    ApplicationArea = Suite;
                    Caption = 'Posted Purchase Receipts';
                    RunObject = Page "Posted Purchase Receipts";
                    ToolTip = 'Open the list of posted purchase receipts.';
                }
                action("Posted Purchase Return Shipments")
                {
                    ApplicationArea = SalesReturnOrder;
                    Caption = 'Posted Purchase Return Shipments';
                    RunObject = Page "Posted Return Shipments";
                    ToolTip = 'Open the list of posted purchase return shipments.';
                    Visible = False;
                }
            }
            group("Mission ProposalsII")
            {
                Caption = 'Mission Proposals';
                Image = Sales;
                ToolTip = 'Make quotes, orders, and credit memos to customers. Manage customers and view transaction history.';
                action("Mission Proposals")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'New Mission Proposals';
                    RunObject = Page "Mission Proposals";
                }
                action("Pending Mission Proposals")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Pending Mission Proposals';
                    RunObject = Page "Pending Mission Proposals";
                }
                action("Approved Mission Proposals")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Approved Mission Proposals';
                    RunObject = Page "Approved Mission Proposals";
                }
                action("Completed Mission Proposals")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Completed Mission Proposals';
                    RunObject = Page "Completed Mission Proposals";
                }
            }
            group("Imprest Management")
            {
                Caption = 'Imprest Management';
                Image = CostAccounting;
                ToolTip = 'Make quotes, orders, and credit memos to customers. Manage customers and view transaction history.';
                action("Imprest Request")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Imprest Request';
                    RunObject = Page "Imprest Request";
                }
                action("Approved Imprest Request")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Approved Imprest Requests';
                    RunObject = Page ApprovedImprests;
                }
                action("Posted Imprests")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Posted Imprests';
                    RunObject = Page "Posted Imprests";
                }
                action("Imprest Surrender")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Imprest Surrender(Open&Pending Approval)';
                    RunObject = Page "Imprest Surrender";
                }

                action("Approved Imprest Surrender")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Approved Imprest Surrender';
                    RunObject = Page "Approved Imprest Surrender";
                }
                action("Posted Surrender")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Posted Surrender';
                    RunObject = Page "Posted Surrender";
                }
            }
            group("Payment MemosII")
            {
                Caption = 'Payment Memos';
                Image = Sales;
                ToolTip = 'Make quotes, orders, and credit memos to customers. Manage customers and view transaction history.';
                action("Payment Memos")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'New Payment Memos';
                    RunObject = Page "Payment Memos";
                }
                action("Pending Payment Memos")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Pending Payment Memos';
                    RunObject = Page "Pending Payment Memos";
                }
                action("Approved Payment Memos")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Approved Payment Memos';
                    RunObject = Page "Approved Payment Memo";
                }
                action("Completed Payment Memos")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Completed Payment Memos';
                    RunObject = Page "Completed Payment Memos";
                }
            }
            group(PaymentVouchersGroup)
            {
                Caption = 'Payments';
                Image = Journals;
                ToolTip = 'Create, approve and post payment vouchers.';
                action(PaymentVouchersNew)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Payment Vouchers';
                    RunObject = Page "Payment Vouchers";
                }
                action(PaymentVouchersPending)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Payment Vouchers Pending Approval';
                    RunObject = Page "Payment Voucher Pending App";
                }
                action(PaymentVouchersApproved)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Approved Payment Vouchers';
                    RunObject = Page "Approved Payment Voucher";
                }
                action(PaymentVouchersRejected)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Rejected Payment Vouchers';
                    RunObject = Page "Rejected Payment Voucher";
                }
                action(PaymentVouchersPosted)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Posted Payment Vouchers';
                    RunObject = Page "Posted Payment Voucher";
                }
            }
            group("Timesheets")
            {
                action("Time sheets")
                {
                    RunObject = page "Timesheet Entries";
                    RunPageView = where(Status = const(Open));
                    ApplicationArea = all;
                }
                action("Pending Time sheets")
                {
                    RunObject = page "Timesheet Entries";
                    RunPageView = where(Status = const("Pending Approval"));
                    ApplicationArea = all;
                }
                action("Approved Time sheets")
                {
                    RunObject = page "Timesheet Entries";
                    RunPageView = where(Status = const(Approved));
                    ApplicationArea = all;
                }
            }
            group("HR Management")
            {
                Caption = 'HR Management';
                action("HR Employees")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Active HR Employees';
                    RunObject = Page "HR Employee List";
                    RunPageView = where(Status = const(Active));

                }
                action("Inactive HR Employees")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Inactive HR Employees';
                    RunObject = Page "HR Employee List-Inactive";
                    RunPageView = where(Status = const(Inactive));
                }
                action("HR Jobs")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "HR Jobs List";
                }
                action("HR Leave Applications List")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "HR Leave Applications List";
                }
                action("Posted Leave Applications")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "Posted Leave Applications";
                }
                action("HR Leave Period")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "HR Leave Period";
                }
                action("HR Setups")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "HR Setups";
                }
                action("Base Calendar")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "Base Calendar Card";
                }
            }

            group(Payroll)
            {
                Caption = 'Payroll';
                Image = Calculator;
                ToolTip = 'Make quotes, orders, and credit memos to customers. Manage customers and view transaction history.';
                action("Payroll Employees")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Payroll Employees';
                    RunObject = Page "Payroll Employee List_AU";
                }
                action("Payroll Inactive Employees")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Payroll Employees(Inactive)';
                    RunObject = Page "Payroll employee Inactive";
                }
                action("Payroll Periods")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Payroll Periods';
                    RunObject = Page "Payroll Calender_AU";
                }
                action("Payroll Earnings Setup")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Payroll Earnings Setup';
                    RunObject = Page "Payroll Earnings List_AU";
                }
                action("Payroll Deductions Setup")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Payroll Deductions Setup';
                    RunObject = Page "Payroll Deductions List_AU";
                }
                action("PAYE Setup")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'PAYE Setup';
                    RunObject = Page "Payroll PAYE Setup_AU";
                }
                action("NSSF Setup")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'NSSF Setup';
                    RunObject = Page "Payroll NSSF Setup_AU";
                }
                action("NHIF Setup")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'NHIF Setup';
                    RunObject = Page "Payroll NHIF Setup_AU";
                }
                action("Payroll Posting Group")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Payroll Posting Group';
                    RunObject = Page "Payroll Posting Group_AU";
                }
            }
            // group(Timesheet)
            // {
            //     Caption = 'Timesheet';
            //     Image = Calculator;
            //     ToolTip = 'Make quotes, orders, and credit memos to customers. Manage customers and view transaction history.';
            //     action("Staff Project Allocation")
            //     {
            //         ApplicationArea = Basic, Suite;
            //         Caption = 'Staff Project Allocation';
            //         RunObject = Page "Staff Project Allocation";
            //     }
            // }
            group(Appraisals)
            {
                Caption = 'Appraisals';
                Image = Calculator;
                ToolTip = 'View and edit Employee Perfomance Appraisals.';
                action("New Appraisals")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "Appraisal List";
                    RunPageView = where(Status = const(Open));
                }
                action("Pending Approval Appraisals")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "Appraisal List";
                    RunPageView = where(Status = const("Pending Supervisor Approval"));
                }
                action("Approved Appraisals")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "Appraisal List";
                    RunPageView = where(Status = const(Approved));
                }
                action("Appraisal Questions")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "Appraisal Questions";
                }
            }
            group(Trainings)
            {
                Caption = 'Trainings';
                ToolTip = 'View and Edit Training Schedules';
                //    Image= 
                action("Trainings Schedules List")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "Training Schedule";
                }
                action("Training Requests List")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "Training Request List";
                    ;
                }
            }
            group("IT Management")
            {
                Caption = 'IT Management';
                ToolTip = 'Action on IT management issues';
                //    Image=
                action("Staff Support Tickets")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page Tickets;
                }
                action("Asset Assignment Tracking")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "Asset Tracker";
                }
                action("Subscriptions Management")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "Subscription List";
                }
                action("Laptop Replacement Requests")
                {
                    ApplicationArea = Basic, Suite;
                    RunObject = Page "Laptop Replacement Requests";
                }
            }
        }
    }
}
profile "Administrator Profile"
{
    Caption = 'Admin Role Center';
    RoleCenter = "Admin Role Center";
    ProfileDescription = 'Admin Role Center';
}