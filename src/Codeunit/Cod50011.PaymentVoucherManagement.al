codeunit 50011 "Payment Voucher Management"
{
    var
        BatchHasOtherLinesErr: Label 'Journal batch %1 / %2 already contains lines for other documents. Post or clear them, or set up a dedicated batch for payment vouchers in User Setup.', Comment = '%1 = template, %2 = batch';
        OverdrawalErr: Label 'The system can not allow overdrawing of cash book %1 by %2.', Comment = '%1 = bank name, %2 = shortfall';
        NoLinesErr: Label 'Payment voucher %1 has no lines to post.', Comment = '%1 = voucher no.';
        CreditAccountMissingErr: Label 'Set up the Payables Credit Account in VAT Posting Setup %1 / %2 before posting payment voucher %3.', Comment = '%1 = VAT Bus. group, %2 = VAT Prod. group, %3 = voucher no.';
        MemoAlreadyRaisedErr: Label 'Payment memo %1 has already been raised to payment voucher %2.', Comment = '%1 = memo no., %2 = voucher no.';
        MemoNotApprovedErr: Label 'Payment memo %1 must be approved (Released) before a payment voucher can be raised.', Comment = '%1 = memo no.';
        ImprestAlreadyRaisedErr: Label 'Imprest %1 has already been raised to payment voucher %2.', Comment = '%1 = imprest no., %2 = voucher no.';
        ImprestNotApprovedErr: Label 'Imprest %1 must be approved (Released) before a payment voucher can be raised.', Comment = '%1 = imprest no.';
        ImprestAlreadyPostedErr: Label 'Imprest %1 has already been posted.', Comment = '%1 = imprest no.';
        ImprestNoAmountErr: Label 'Imprest %1 has no lines with an amount.', Comment = '%1 = imprest no.';

    procedure CreatePVFromPaymentMemo(PaymentMemo: Record "Purchase Header"): Code[30]
    var
        PaymentVoucher: Record "Payment Voucher";
        ExistingPV: Record "Payment Voucher";
        Employee: Record Employee;
        PortalDocumentMgt: Codeunit "Portal Document Mgt.";
        DimCode: Code[50];
    begin
        PaymentMemo.TestField(PM, true);
        if PaymentMemo.Status <> PaymentMemo.Status::Released then
            Error(MemoNotApprovedErr, PaymentMemo."No.");

        ExistingPV.SetRange("Payment Memo No.", PaymentMemo."No.");
        ExistingPV.SetFilter(Status, '<>%1', ExistingPV.Status::Rejected);
        if ExistingPV.FindFirst() then
            Error(MemoAlreadyRaisedErr, PaymentMemo."No.", ExistingPV."No.");

        PaymentVoucher.Init();
        PaymentVoucher."Payment Type" := PaymentVoucher."Payment Type"::"Payment Voucher";
        PaymentVoucher.Validate("Payment Type");
        PaymentVoucher.Insert(true);

        PaymentVoucher."Payment Memo No." := PaymentMemo."No.";
        PaymentVoucher."External Document No." := PaymentMemo."No.";
        PaymentVoucher.Payee := PaymentMemo."Employee Name";
        if PaymentMemo.Background <> '' then
            PaymentVoucher."Payment For" := CopyStr(PaymentMemo.Background, 1, MaxStrLen(PaymentVoucher."Payment For"))
        else
            PaymentVoucher."Payment For" := CopyStr(PaymentMemo."Your Reference", 1, MaxStrLen(PaymentVoucher."Payment For"));
        if PaymentMemo."Employee No" <> '' then
            if Employee.Get(PaymentMemo."Employee No") then
                if Employee.Status = Employee.Status::Active then
                    PaymentVoucher.Validate("Employee No.", PaymentMemo."Employee No");
        if PaymentMemo."Currency Code" <> '' then
            PaymentVoucher.Validate("Currency Code", PaymentMemo."Currency Code");

        if PaymentMemo."Shortcut Dimension 1 Code" <> '' then
            PaymentVoucher.Validate("Global Dimension 1 Code", PaymentMemo."Shortcut Dimension 1 Code");
        if PaymentMemo."Shortcut Dimension 2 Code" <> '' then
            PaymentVoucher.Validate("Global Dimension 2 Code", PaymentMemo."Shortcut Dimension 2 Code");
        if PaymentMemo."Shortcut Dimension 3 Code" <> '' then begin
            DimCode := PaymentMemo."Shortcut Dimension 3 Code";
            PaymentVoucher.ValidateShortcutDimCode(3, DimCode);
        end;
        if PaymentMemo."Shortcut Dimension 4 Code" <> '' then begin
            DimCode := PaymentMemo."Shortcut Dimension 4 Code";
            PaymentVoucher.ValidateShortcutDimCode(4, DimCode);
        end;
        if PaymentMemo."Shortcut Dimension 5 Code" <> '' then
            PaymentVoucher.Validate("Shortcut Dimension 5 Code", PaymentMemo."Shortcut Dimension 5 Code");
        PaymentVoucher.Modify(true);

        PortalDocumentMgt.CopyDocuments(PaymentMemo."No.", PaymentVoucher."No.");
        MarkPaymentMemoAsPosted(PaymentMemo);

        exit(PaymentVoucher."No.");
    end;

    // Completed moves the memo from the Approved to the Completed Payment Memos list
    local procedure MarkPaymentMemoAsPosted(PaymentMemo: Record "Purchase Header")
    begin
        PaymentMemo.Get(PaymentMemo."Document Type", PaymentMemo."No.");
        PaymentMemo.Posted := true;
        PaymentMemo."Posted By" := CopyStr(UserId(), 1, MaxStrLen(PaymentMemo."Posted By"));
        PaymentMemo."Posted On" := Today;
        PaymentMemo."Time Posted" := Time;
        PaymentMemo.Completed := true;
        PaymentMemo.Modify();
    end;

    /// <summary>
    /// Creates a payment voucher from an approved imprest request. Each imprest line becomes a
    /// voucher line on the staff member's imprest (customer) account, and the attachments are copied.
    /// </summary>
    procedure CreatePVFromImprest(Imprest: Record "Purchase Header"): Code[30]
    var
        PaymentVoucher: Record "Payment Voucher";
        ExistingPV: Record "Payment Voucher";
        Customer: Record Customer;
        Employee: Record Employee;
        PortalDocumentMgt: Codeunit "Portal Document Mgt.";
        CurrencyCode: Code[10];
        DimCode: Code[50];
    begin
        Imprest.TestField(IM, true);
        if Imprest.Status <> Imprest.Status::Released then
            Error(ImprestNotApprovedErr, Imprest."No.");

        ExistingPV.SetRange("Imprest No.", Imprest."No.");
        ExistingPV.SetFilter(Status, '<>%1', ExistingPV.Status::Rejected);
        if ExistingPV.FindFirst() then
            Error(ImprestAlreadyRaisedErr, Imprest."No.", ExistingPV."No.");

        // Raising a voucher posts the imprest, so a posted imprest can only be raised again
        // when its earlier voucher was rejected
        ExistingPV.SetRange(Status, ExistingPV.Status::Rejected);
        if Imprest.Completed and ExistingPV.IsEmpty() then
            Error(ImprestAlreadyPostedErr, Imprest."No.");

        Imprest.TestField("Account No");
        Customer.Get(Imprest."Account No");

        PaymentVoucher.Init();
        PaymentVoucher."Payment Type" := PaymentVoucher."Payment Type"::"Payment Voucher";
        PaymentVoucher.Validate("Payment Type");
        PaymentVoucher.Insert(true);

        PaymentVoucher."Imprest No." := Imprest."No.";
        PaymentVoucher."External Document No." := Imprest."No.";
        PaymentVoucher.Payee := Imprest."Employee Name";
        if PaymentVoucher.Payee = '' then
            PaymentVoucher.Payee := Customer.Name;
        PaymentVoucher."Payment For" := GetImprestNarration(Imprest);
        if Imprest."Employee No" <> '' then
            if Employee.Get(Imprest."Employee No") then
                if Employee.Status = Employee.Status::Active then
                    PaymentVoucher.Validate("Employee No.", Imprest."Employee No");

        CurrencyCode := GetImprestCurrencyCode(Imprest);
        SetImprestPayingBank(PaymentVoucher, Imprest."Paying Account No", CurrencyCode);
        // The portal always saves a factor of 1, so only use a factor that is a real exchange rate
        if (CurrencyCode <> '') and not (Imprest."Currency Factor" in [0, 1]) then
            PaymentVoucher.Validate("Exchange Rate Factor", Imprest."Currency Factor");

        if Imprest."Shortcut Dimension 1 Code" <> '' then
            PaymentVoucher.Validate("Global Dimension 1 Code", Imprest."Shortcut Dimension 1 Code");
        if Imprest."Shortcut Dimension 2 Code" <> '' then
            PaymentVoucher.Validate("Global Dimension 2 Code", Imprest."Shortcut Dimension 2 Code");
        if Imprest."Shortcut Dimension 3 Code" <> '' then begin
            DimCode := Imprest."Shortcut Dimension 3 Code";
            PaymentVoucher.ValidateShortcutDimCode(3, DimCode);
        end;
        if Imprest."Shortcut Dimension 4 Code" <> '' then begin
            DimCode := Imprest."Shortcut Dimension 4 Code";
            PaymentVoucher.ValidateShortcutDimCode(4, DimCode);
        end;
        if Imprest."Shortcut Dimension 5 Code" <> '' then
            PaymentVoucher.Validate("Shortcut Dimension 5 Code", Imprest."Shortcut Dimension 5 Code");
        PaymentVoucher.Modify(true);

        CreatePVLinesFromImprest(PaymentVoucher, Imprest, Customer."No.");

        PortalDocumentMgt.CopyDocuments(Imprest."No.", PaymentVoucher."No.");
        CopyImprestAttachments(Imprest, PaymentVoucher."No.");
        MarkImprestAsPosted(Imprest);

        exit(PaymentVoucher."No.");
    end;

    // Completed moves the imprest from the Approved to the Posted Imprests list
    local procedure MarkImprestAsPosted(Imprest: Record "Purchase Header")
    begin
        Imprest.Get(Imprest."Document Type", Imprest."No.");
        Imprest.Posted := true;
        Imprest."Posted By" := CopyStr(UserId(), 1, MaxStrLen(Imprest."Posted By"));
        Imprest."Posted On" := Today;
        Imprest."Time Posted" := Time;
        Imprest.Completed := true;
        Imprest.Modify();
    end;

    local procedure CreatePVLinesFromImprest(PaymentVoucher: Record "Payment Voucher"; Imprest: Record "Purchase Header"; CustomerNo: Code[20])
    var
        ImprestLine: Record "Purchase Line";
        PaymentVoucherLines: Record "Payment Voucher Lines";
        LineNo: Integer;
    begin
        ImprestLine.SetRange("Document Type", Imprest."Document Type");
        ImprestLine.SetRange("Document No.", Imprest."No.");
        ImprestLine.SetFilter("Line Amount", '<>%1', 0);
        if not ImprestLine.FindSet() then
            Error(ImprestNoAmountErr, Imprest."No.");

        repeat
            LineNo += 10000;
            PaymentVoucherLines.Init();
            PaymentVoucherLines."Voucher No." := PaymentVoucher."No.";
            PaymentVoucherLines."Line No." := LineNo;
            PaymentVoucherLines.Validate("Account Type", PaymentVoucherLines."Account Type"::Customer);
            PaymentVoucherLines.Validate("Account No", CustomerNo);
            PaymentVoucherLines.Description := GetImprestLineDescription(ImprestLine, PaymentVoucher."Payment For");

            // The voucher lines filter dimensions 4 and 5 on grant and activity, imprests on budget line,
            // so the codes are assigned directly and only checked against the dimension values.
            PaymentVoucherLines."Global Dimension 1 Code" := Imprest."Shortcut Dimension 1 Code";
            PaymentVoucherLines."Global Dimension 2 Code" := Imprest."Shortcut Dimension 2 Code";
            PaymentVoucherLines."Shortcut Dimension 3 Code" := Imprest."Shortcut Dimension 3 Code";
            PaymentVoucherLines."Shortcut Dimension 4 Code" := Imprest."Shortcut Dimension 4 Code";
            PaymentVoucherLines."ShortcutDimCode[5]" := Imprest."Shortcut Dimension 5 Code";
            PaymentVoucherLines."Dimension Set ID" := PaymentVoucher."Dimension Set ID";

            PaymentVoucherLines.Validate(Amount, ImprestLine."Line Amount");
            PaymentVoucherLines.Insert(true);
        until ImprestLine.Next() = 0;
    end;

    local procedure GetImprestNarration(Imprest: Record "Purchase Header"): Text[250]
    begin
        if Imprest.Narration <> '' then
            exit(CopyStr(Imprest.Narration, 1, 250));
        if Imprest.Description <> '' then
            exit(CopyStr(Imprest.Description, 1, 250));
        if Imprest.Purpose <> '' then
            exit(Imprest.Purpose);
        exit(Imprest."Posting Description");
    end;

    local procedure GetImprestLineDescription(ImprestLine: Record "Purchase Line"; DefaultDescription: Text): Text[500]
    begin
        if (ImprestLine.Description <> '') and (ImprestLine."Description 2" <> '') then
            exit(ImprestLine.Description + ' - ' + ImprestLine."Description 2");
        if ImprestLine.Description <> '' then
            exit(ImprestLine.Description);
        if ImprestLine."Description 2" <> '' then
            exit(ImprestLine."Description 2");
        exit(CopyStr(DefaultDescription, 1, 500));
    end;

    local procedure GetImprestCurrencyCode(Imprest: Record "Purchase Header"): Code[10]
    var
        GeneralLedgerSetup: Record "General Ledger Setup";
    begin
        // Portal imprests carry the local currency code (KES); vouchers use blank for local currency
        GeneralLedgerSetup.Get();
        if Imprest."Currency Code" = GeneralLedgerSetup."LCY Code" then
            exit('');
        exit(Imprest."Currency Code");
    end;

    local procedure SetImprestPayingBank(var PaymentVoucher: Record "Payment Voucher"; BankNo: Code[20]; CurrencyCode: Code[10])
    var
        BankAccount: Record "Bank Account";
    begin
        // Selecting a bank changes the voucher to the bank's currency, so only prefill a bank in the
        // imprest currency. Otherwise the bank is left blank for the user to choose.
        if BankNo <> '' then
            if BankAccount.Get(BankNo) then
                if BankAccount."Currency Code" = CurrencyCode then begin
                    PaymentVoucher.Validate("Paying Bank", BankNo);
                    exit;
                end;
        PaymentVoucher.Validate("Currency Code", CurrencyCode);
    end;

    local procedure CopyImprestAttachments(Imprest: Record "Purchase Header"; VoucherNo: Code[30])
    var
        FromAttachment: Record "Document Attachment";
        ToAttachment: Record "Document Attachment";
    begin
        // Files attached with the standard Business Central attachments, if any
        FromAttachment.SetRange("Table ID", Database::"Purchase Header");
        FromAttachment.SetRange("Document Type", FromAttachment."Document Type"::Quote);
        FromAttachment.SetRange("No.", Imprest."No.");
        if FromAttachment.FindSet() then
            repeat
                ToAttachment := FromAttachment;
                ToAttachment.ID := 0;
                ToAttachment."Table ID" := Database::"Payment Voucher";
                ToAttachment."No." := CopyStr(VoucherNo, 1, MaxStrLen(ToAttachment."No."));
                ToAttachment.Insert(true);
            until FromAttachment.Next() = 0;
    end;

    /// <summary>
    /// Completes the mission proposal behind a posted voucher's imprest. The imprest itself is posted
    /// when the voucher is raised; it is only marked here for vouchers raised before that was the case.
    /// </summary>
    procedure CompleteImprest(PaymentVoucher: Record "Payment Voucher")
    var
        Imprest: Record "Purchase Header";
        MissionProposal: Record "Purchase Header";
    begin
        if PaymentVoucher."Imprest No." = '' then
            exit;
        if not Imprest.Get(Imprest."Document Type"::Quote, PaymentVoucher."Imprest No.") then
            exit;

        if not Imprest.Completed then
            MarkImprestAsPosted(Imprest);

        if Imprest."Mission Proposal No" = '' then
            exit;
        MissionProposal.SetRange("No.", Imprest."Mission Proposal No");
        if MissionProposal.FindFirst() then begin
            MissionProposal.Completed := true;
            MissionProposal."Imprest No" := CopyStr(Imprest."No.", 1, MaxStrLen(MissionProposal."Imprest No"));
            MissionProposal.Modify();
        end;
    end;

    procedure PostPaymentVoucher(var PaymentVoucher: Record "Payment Voucher")
    var
        PaymentVoucherLines: Record "Payment Voucher Lines";
        JTemplate: Code[10];
        JBatch: Code[10];
        LineNo: Integer;
        AppliesToDocType: Enum "Gen. Journal Document Type";
        LineAccountType: Enum "Gen. Journal Account Type";
        BankAccountType: Enum "Gen. Journal Account Type";
    begin
        OnBeforePostPaymentVoucher(PaymentVoucher);

        PaymentVoucher.CalcFields("Net Amount");
        CheckOverdrawal(PaymentVoucher."Paying Bank", PaymentVoucher."Net Amount");

        PaymentVoucherLines.SetRange("Voucher No.", PaymentVoucher."No.");
        if PaymentVoucherLines.IsEmpty() then
            Error(NoLinesErr, PaymentVoucher."No.");

        GetUserJournalBatch(JTemplate, JBatch);
        PrepareJournalBatch(JTemplate, JBatch, PaymentVoucher."No.");

        BankAccountType := Enum::"Gen. Journal Account Type".FromInteger(PaymentVoucher."Account Type");
        LineNo := 10000;
        CreateJournalLine(JTemplate, JBatch, PaymentVoucher, LineNo, BankAccountType, PaymentVoucher."Paying Bank",
            -PaymentVoucher."Net Amount", PaymentVoucher."Payment For", AppliesToDocType::" ", '',
            PaymentVoucher."Global Dimension 1 Code", PaymentVoucher."Global Dimension 2 Code", '', '', PaymentVoucher."Shortcut Dimension 5 Code", '',
            PaymentVoucher."Dimension Set ID");

        if PaymentVoucherLines.FindSet() then
            repeat
                LineAccountType := Enum::"Gen. Journal Account Type".FromInteger(PaymentVoucherLines."Account Type");
                if PaymentVoucherLines."Applies to Doc. No" <> '' then
                    AppliesToDocType := AppliesToDocType::Invoice
                else
                    AppliesToDocType := AppliesToDocType::" ";

                LineNo += 10000;
                CreateJournalLineFromPVLine(JTemplate, JBatch, PaymentVoucher, PaymentVoucherLines, LineNo, LineAccountType,
                    PaymentVoucherLines."Account No", PaymentVoucherLines.Amount, AppliesToDocType, PaymentVoucherLines."Applies to Doc. No");

                if PaymentVoucherLines."Retention Amount" <> 0 then begin
                    LineNo += 10000;
                    CreateJournalLineFromPVLine(JTemplate, JBatch, PaymentVoucher, PaymentVoucherLines, LineNo, LineAccountType::"G/L Account",
                        GetDeductionAccount(PaymentVoucher, PaymentVoucherLines, PaymentVoucherLines."Retention Code"),
                        -PaymentVoucherLines."Retention Amount", AppliesToDocType::" ", '');
                end;

                if PaymentVoucherLines."W/VAT Amount" <> 0 then begin
                    LineNo += 10000;
                    CreateJournalLineFromPVLine(JTemplate, JBatch, PaymentVoucher, PaymentVoucherLines, LineNo, LineAccountType::"G/L Account",
                        GetDeductionAccount(PaymentVoucher, PaymentVoucherLines, PaymentVoucherLines."W/VAT Code"),
                        -PaymentVoucherLines."W/VAT Amount", AppliesToDocType::" ", '');
                end;

                if PaymentVoucherLines."W/Tax Amount" <> 0 then begin
                    LineNo += 10000;
                    CreateJournalLineFromPVLine(JTemplate, JBatch, PaymentVoucher, PaymentVoucherLines, LineNo, LineAccountType::"G/L Account",
                        GetDeductionAccount(PaymentVoucher, PaymentVoucherLines, PaymentVoucherLines."W/Tax Code"),
                        -PaymentVoucherLines."W/Tax Amount", AppliesToDocType::" ", '');
                end;
            until PaymentVoucherLines.Next() = 0;

        if PaymentVoucher."Currency Code" <> '' then
            AdjustJournalRounding(JTemplate, JBatch, PaymentVoucher."No.");
        PostJournal(JTemplate, JBatch, PaymentVoucher."No.");

        PaymentVoucher.Get(PaymentVoucher."No.");
        PaymentVoucher.Posted := true;
        PaymentVoucher."Posted By" := CopyStr(UserId(), 1, MaxStrLen(PaymentVoucher."Posted By"));
        PaymentVoucher."Posted On" := Today;
        PaymentVoucher."Time Posted" := Time;
        PaymentVoucher.Modify();
        CompleteImprest(PaymentVoucher);

        OnAfterPostPaymentVoucher(PaymentVoucher);
    end;

    procedure CheckOverdrawal(BankNo: Code[50]; AmountToPay: Decimal)
    var
        BankAccount: Record "Bank Account";
    begin
        if not BankAccount.Get(BankNo) then
            exit;
        BankAccount.CalcFields(Balance);
        if BankAccount.Balance < AmountToPay then
            Error(OverdrawalErr, BankAccount.Name, AmountToPay - BankAccount.Balance);
    end;

    local procedure GetUserJournalBatch(var JTemplate: Code[10]; var JBatch: Code[10])
    var
        UserSetup: Record "User Setup";
    begin
        UserSetup.Get(UserId());
        UserSetup.TestField("Journal Template Name");
        UserSetup.TestField("Journal Batch Name");
        JTemplate := UserSetup."Journal Template Name";
        JBatch := UserSetup."Journal Batch Name";
    end;

    local procedure PrepareJournalBatch(JTemplate: Code[10]; JBatch: Code[10]; DocumentNo: Code[30])
    var
        GenJournalBatch: Record "Gen. Journal Batch";
        GenJournalLine: Record "Gen. Journal Line";
    begin
        if not GenJournalBatch.Get(JTemplate, JBatch) then begin
            GenJournalBatch.Init();
            GenJournalBatch."Journal Template Name" := JTemplate;
            GenJournalBatch.Name := JBatch;
            GenJournalBatch.Description := CopyStr('Batch For ' + JBatch, 1, MaxStrLen(GenJournalBatch.Description));
            GenJournalBatch.Insert(true);
        end;

        GenJournalLine.SetRange("Journal Template Name", JTemplate);
        GenJournalLine.SetRange("Journal Batch Name", JBatch);
        GenJournalLine.SetRange("Document No.", DocumentNo);
        if not GenJournalLine.IsEmpty() then
            GenJournalLine.DeleteAll(true);

        GenJournalLine.SetRange("Document No.");
        if not GenJournalLine.IsEmpty() then
            Error(BatchHasOtherLinesErr, JTemplate, JBatch);
    end;

    local procedure CreateJournalLineFromPVLine(JTemplate: Code[10]; JBatch: Code[10]; PaymentVoucher: Record "Payment Voucher"; PaymentVoucherLines: Record "Payment Voucher Lines"; LineNo: Integer; AccountType: Enum "Gen. Journal Account Type"; AccountNo: Code[50]; LineAmount: Decimal; AppliesToDocType: Enum "Gen. Journal Document Type"; AppliesToDocNo: Code[50])
    var
        Dim1: Code[20];
        Dim2: Code[20];
        Dim5: Code[20];
        DimSetID: Integer;
    begin
        Dim5 := PaymentVoucherLines."ShortcutDimCode[5]";
        if Dim5 = '' then
            Dim5 := PaymentVoucher."Shortcut Dimension 5 Code";

        if (PaymentVoucherLines."Global Dimension 1 Code" = '') and (PaymentVoucherLines."Global Dimension 2 Code" = '') then begin
            Dim1 := CopyStr(PaymentVoucher."Global Dimension 1 Code", 1, MaxStrLen(Dim1));
            Dim2 := CopyStr(PaymentVoucher."Global Dimension 2 Code", 1, MaxStrLen(Dim2));
            DimSetID := PaymentVoucher."Dimension Set ID";
        end else begin
            Dim1 := PaymentVoucherLines."Global Dimension 1 Code";
            Dim2 := PaymentVoucherLines."Global Dimension 2 Code";
            DimSetID := PaymentVoucherLines."Dimension Set ID";
        end;

        CreateJournalLine(JTemplate, JBatch, PaymentVoucher, LineNo, AccountType, AccountNo, LineAmount,
            PaymentVoucherLines.Description, AppliesToDocType, AppliesToDocNo,
            Dim1, Dim2, PaymentVoucherLines."Shortcut Dimension 3 Code", PaymentVoucherLines."Shortcut Dimension 4 Code",
            Dim5, PaymentVoucherLines."ShortcutDimCode[6]", DimSetID);
    end;

    local procedure CreateJournalLine(JTemplate: Code[10]; JBatch: Code[10]; PaymentVoucher: Record "Payment Voucher"; LineNo: Integer; AccountType: Enum "Gen. Journal Account Type"; AccountNo: Code[50]; LineAmount: Decimal; LineDescription: Text; AppliesToDocType: Enum "Gen. Journal Document Type"; AppliesToDocNo: Code[50]; Dim1: Code[50]; Dim2: Code[50]; Dim3: Code[20]; Dim4: Code[20]; Dim5: Code[20]; Dim6: Code[20]; DimSetID: Integer)
    var
        GenJournalLine: Record "Gen. Journal Line";
    begin
        if LineAmount = 0 then
            exit;

        GenJournalLine.Init();
        GenJournalLine."Journal Template Name" := JTemplate;
        GenJournalLine."Journal Batch Name" := JBatch;
        GenJournalLine."Line No." := LineNo;
        GenJournalLine."Document Type" := GetJournalDocumentType(PaymentVoucher."No.");
        GenJournalLine."Document No." := PaymentVoucher."No.";
        GenJournalLine."Posting Date" := PaymentVoucher."Posting Date";
        GenJournalLine."Document Date" := PaymentVoucher."Voucher Date";
        GenJournalLine."Account Type" := AccountType;
        GenJournalLine.Validate("Account No.", AccountNo);
        GenJournalLine.Description := CopyStr(LineDescription, 1, MaxStrLen(GenJournalLine.Description));
        GenJournalLine.Validate("Currency Code", PaymentVoucher."Currency Code");
        if (PaymentVoucher."Currency Code" <> '') and (PaymentVoucher."Exchange Rate Factor" <> 0) then
            GenJournalLine.Validate("Currency Factor", PaymentVoucher."Exchange Rate Factor");
        GenJournalLine.Validate(Amount, LineAmount);
        GenJournalLine."External Document No." := CopyStr(PaymentVoucher."External Document No.", 1, MaxStrLen(GenJournalLine."External Document No."));
        if PaymentVoucher."Cheque No." <> '' then
            GenJournalLine."External Document No." := PaymentVoucher."Cheque No.";
        GenJournalLine."Payment Method Code" := CopyStr(PaymentVoucher."Payment Method", 1, MaxStrLen(GenJournalLine."Payment Method Code"));
        GenJournalLine."Applies-to Doc. Type" := AppliesToDocType;
        GenJournalLine."Applies-to Doc. No." := CopyStr(AppliesToDocNo, 1, MaxStrLen(GenJournalLine."Applies-to Doc. No."));

        if DimSetID <> 0 then
            GenJournalLine.Validate("Dimension Set ID", DimSetID);
        GenJournalLine.Validate("Shortcut Dimension 1 Code", CopyStr(Dim1, 1, 20));
        GenJournalLine.Validate("Shortcut Dimension 2 Code", CopyStr(Dim2, 1, 20));
        if Dim3 <> '' then
            GenJournalLine.ValidateShortcutDimCode(3, Dim3);
        if Dim4 <> '' then
            GenJournalLine.ValidateShortcutDimCode(4, Dim4);
        if Dim5 <> '' then
            GenJournalLine.ValidateShortcutDimCode(5, Dim5);
        if Dim6 <> '' then
            GenJournalLine.ValidateShortcutDimCode(6, Dim6);

        OnBeforeInsertPVJournalLine(GenJournalLine, PaymentVoucher);
        GenJournalLine.Insert(true);
    end;

    local procedure GetJournalDocumentType(VoucherNo: Code[30]): Enum "Gen. Journal Document Type"
    var
        PaymentVoucherLines: Record "Payment Voucher Lines";
    begin
        // Business Central rejects a Payment that debits a customer, e.g. an imprest paid to staff.
        // All lines of a voucher must share one type to balance, so such vouchers post without a type.
        PaymentVoucherLines.SetRange("Voucher No.", VoucherNo);
        PaymentVoucherLines.SetRange("Account Type", PaymentVoucherLines."Account Type"::Customer);
        if PaymentVoucherLines.IsEmpty() then
            exit(Enum::"Gen. Journal Document Type"::Payment);
        exit(Enum::"Gen. Journal Document Type"::" ");
    end;

    local procedure GetDeductionAccount(PaymentVoucher: Record "Payment Voucher"; PaymentVoucherLines: Record "Payment Voucher Lines"; VATProdPostingGroup: Code[20]): Code[20]
    var
        Vendor: Record Vendor;
        PurchSetup: Record "Purchases & Payables Setup";
        VATSetup: Record "VAT Posting Setup";
        VATBusPostingGroup: Code[20];
    begin
        if (PaymentVoucherLines."Account Type" = PaymentVoucherLines."Account Type"::Vendor) and Vendor.Get(PaymentVoucherLines."Account No") then
            VATBusPostingGroup := Vendor."VAT Bus. Posting Group"
        else begin
            PurchSetup.Get();
            VATBusPostingGroup := PurchSetup."Expense VAT Bus. Posting Group";
        end;

        if not VATSetup.Get(VATBusPostingGroup, VATProdPostingGroup) then
            Error(CreditAccountMissingErr, VATBusPostingGroup, VATProdPostingGroup, PaymentVoucher."No.");
        if VATSetup."Payables Credit Account" = '' then
            Error(CreditAccountMissingErr, VATBusPostingGroup, VATProdPostingGroup, PaymentVoucher."No.");
        exit(VATSetup."Payables Credit Account");
    end;

    local procedure AdjustJournalRounding(JTemplate: Code[10]; JBatch: Code[10]; DocumentNo: Code[30])
    var
        GenJournalLine: Record "Gen. Journal Line";
    begin
        GenJournalLine.SetRange("Journal Template Name", JTemplate);
        GenJournalLine.SetRange("Journal Batch Name", JBatch);
        GenJournalLine.SetRange("Document No.", DocumentNo);
        if GenJournalLine.FindFirst() then
            Codeunit.Run(Codeunit::"Adjust Gen. Journal Balance", GenJournalLine);
    end;

    local procedure PostJournal(JTemplate: Code[10]; JBatch: Code[10]; DocumentNo: Code[30])
    var
        GenJournalLine: Record "Gen. Journal Line";
    begin
        GenJournalLine.SetRange("Journal Template Name", JTemplate);
        GenJournalLine.SetRange("Journal Batch Name", JBatch);
        GenJournalLine.SetRange("Document No.", DocumentNo);
        if GenJournalLine.FindFirst() then
            Codeunit.Run(Codeunit::"Gen. Jnl.-Post Batch", GenJournalLine);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Document Attachment Mgmt", 'OnAfterTableHasNumberFieldPrimaryKey', '', false, false)]
    local procedure OnAfterTableHasNumberFieldPrimaryKey(TableNo: Integer; var Result: Boolean; var FieldNo: Integer)
    var
        PaymentVoucher: Record "Payment Voucher";
    begin
        if TableNo <> Database::"Payment Voucher" then
            exit;
        Result := true;
        FieldNo := PaymentVoucher.FieldNo("No.");
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforePostPaymentVoucher(var PaymentVoucher: Record "Payment Voucher")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterPostPaymentVoucher(var PaymentVoucher: Record "Payment Voucher")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeInsertPVJournalLine(var GenJournalLine: Record "Gen. Journal Line"; PaymentVoucher: Record "Payment Voucher")
    begin
    end;

    /// <summary>
    /// Returns the name of dimension 1-8 as set up in General Ledger Setup, e.g. Fund, Program or Department.
    /// </summary>
    procedure GetDimensionName(DimNo: Integer): Text
    var
        GeneralLedgerSetup: Record "General Ledger Setup";
        Dimension: Record Dimension;
        DimensionCode: Code[20];
    begin
        GeneralLedgerSetup.Get();
        case DimNo of
            1:
                DimensionCode := GeneralLedgerSetup."Global Dimension 1 Code";
            2:
                DimensionCode := GeneralLedgerSetup."Global Dimension 2 Code";
            3:
                DimensionCode := GeneralLedgerSetup."Shortcut Dimension 3 Code";
            4:
                DimensionCode := GeneralLedgerSetup."Shortcut Dimension 4 Code";
            5:
                DimensionCode := GeneralLedgerSetup."Shortcut Dimension 5 Code";
            6:
                DimensionCode := GeneralLedgerSetup."Shortcut Dimension 6 Code";
            7:
                DimensionCode := GeneralLedgerSetup."Shortcut Dimension 7 Code";
            8:
                DimensionCode := GeneralLedgerSetup."Shortcut Dimension 8 Code";
        end;
        if not Dimension.Get(DimensionCode) then
            exit(DimensionCode);
        if Dimension.Name = '' then
            exit(Dimension.Code);
        exit(Dimension.Name);
    end;

    /// <summary>
    /// Returns the name of a dimension value, e.g. Finance for department FI.
    /// </summary>
    procedure GetDimensionValueName(DimNo: Integer; DimValueCode: Code[50]): Text
    var
        DimensionValue: Record "Dimension Value";
    begin
        if DimValueCode = '' then
            exit('');
        DimensionValue.SetRange("Global Dimension No.", DimNo);
        DimensionValue.SetRange(Code, CopyStr(DimValueCode, 1, MaxStrLen(DimensionValue.Code)));
        if DimensionValue.FindFirst() then
            exit(DimensionValue.Name);
        exit('');
    end;
}
