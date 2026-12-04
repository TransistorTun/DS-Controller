{==============================================================================
  TUNA_FP_AddLayers.pas  (v0.3: gan doi tuong vao Board cua footprint hien hanh + PreProcess/PostProcess tung footprint; text dat theo goc footprint)  -  DelphiScript cho Altium Designer (PcbLib editor)
  Muc dich: them cac lop theo "NORMAL PCB FOOTPRINT CONVENTIONS" (Viettel) vao MOI
  footprint dang mo trong PcbLib, de khi chuyen sang Allegro du lop.
  KHONG dung toi pad/padstack. Chay nhieu lan khong tao trung (chi them lop con thieu).

  BANG GAN LOP (Allegro  ->  Altium)
    ASSEMBLY_TOP            -> Mechanical 13   (da co san)
    PLACE_BOUND_TOP         -> Mechanical 15   (da co san, nhieu FP chua co -> bo sung)
    DFA_BOUND_TOP           -> Mechanical 14   (moi)
    NO_PROBE_TOP            -> Mechanical 16   (moi)
    BODY_CENTER             -> Mechanical 2    (moi)
    PROP / COMP_DIM / REV   -> Mechanical 3 / 4 / 5   (moi, la text)
    SILKSCREEN_TOP          -> Top Overlay
    ROUTE KEEPOUT/TOP       -> Keep-Out Layer
    3D body                 -> Mechanical 1    (giu nguyen)
    (press-fit) DFA/PLACE_BOUND_BOTTOM -> Mech 11 / 12, NO_PROBE_BOTTOM -> Mech 9
      : chi dat ten lop, script CHUA ve (chi dung cho linh kien press-fit).

  CACH DUNG: (1) COPY file PcbLib ra ban thu, mo ban thu. (2) Mo TUNA_FP_AddLayers.PrjScr.
  (3) DXP > Run Script > chon "Run" (unit TUNA_FP_AddLayers). (4) Xem file bao cao
  FP_AddLayers_report.txt canh PcbLib. (5) Kiem tra vai footprint, OK moi chay tren ban that.
==============================================================================}
Const
  AUTHOR     = 'TUNA';           // viet tat ghi vao text REV  (SUA neu can)
  COMPANY    = 'LAB UAV';        // text PROP                  (SUA neu can)
  NP_EXPAND  = 15;               // mil, NO_PROBE mo rong tu DFA_BOUND
  LINE_W     = 4;                // mil, net assembly / bound
  SILK_W     = 6;                // mil
  SILK_GAP   = 10;               // mil, silk cach mep pad (chip 2 chan)
  ADD_SILK_PASSIVE = True;       // ve silk cho chip 2 pad neu chua co
  TXT_H      = 20;               // mil, chieu cao text mech

Var
  Report : TStringList;
  GLib : IPCB_Library;
  OX, OY : TCoord;
  nFP, nAsm, nPlace, nDfa, nNp, nCenter, nTxt, nKeep, nSilk, nRD, nHeight, nDesc, nSkip, nErr : Integer;

Function MkS(Mil : Integer) : TCoord;
Begin
  Result := MilsToCoord(Mil);
End;

Procedure AddTrack(Fp : IPCB_LibComponent; X1, Y1, X2, Y2 : TCoord; Ly : TLayer; WMil : Integer);
Var T : IPCB_Track;
Begin
  T := PCBServer.PCBObjectFactory(eTrackObject, eNoDimension, eCreate_Default);
  T.X1 := X1; T.Y1 := Y1; T.X2 := X2; T.Y2 := Y2;
  T.Layer := Ly; T.Width := MkS(WMil);
  GLib.Board.AddPCBObject(T);
  PCBServer.SendMessageToRobots(GLib.Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, T.I_ObjectAddress);
End;

Procedure AddRect(Fp : IPCB_LibComponent; L, B, R, T : TCoord; Ly : TLayer; WMil : Integer);
Begin
  AddTrack(Fp, L, B, R, B, Ly, WMil);
  AddTrack(Fp, R, B, R, T, Ly, WMil);
  AddTrack(Fp, R, T, L, T, Ly, WMil);
  AddTrack(Fp, L, T, L, B, Ly, WMil);
End;

Procedure AddText(Fp : IPCB_LibComponent; X, Y : TCoord; Ly : TLayer; S : String; HMil : Integer);
Var Tx : IPCB_Text;
Begin
  Tx := PCBServer.PCBObjectFactory(eTextObject, eNoDimension, eCreate_Default);
  Tx.XLocation := X; Tx.YLocation := Y;
  Tx.Layer := Ly; Tx.UseTTFonts := False;
  Tx.Size := MkS(HMil); Tx.Width := MkS(2);
  Tx.Text := S;
  GLib.Board.AddPCBObject(Tx);
  PCBServer.SendMessageToRobots(GLib.Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, Tx.I_ObjectAddress);
End;

Procedure AddFill(Fp : IPCB_LibComponent; L, B, R, T : TCoord; Ly : TLayer);
Var F : IPCB_Fill;
Begin
  F := PCBServer.PCBObjectFactory(eFillObject, eNoDimension, eCreate_Default);
  F.X1Location := L; F.Y1Location := B; F.X2Location := R; F.Y2Location := T;
  F.Layer := Ly;
  GLib.Board.AddPCBObject(F);
  PCBServer.SendMessageToRobots(GLib.Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, F.I_ObjectAddress);
End;

Procedure Grow(Var Has : Boolean; Var L, B, R, T : TCoord; rl, rb, rr, rt : TCoord);
Begin
  If Not Has Then
  Begin
    L := rl; B := rb; R := rr; T := rt; Has := True;
  End
  Else
  Begin
    If rl < L Then L := rl;
    If rb < B Then B := rb;
    If rr > R Then R := rr;
    If rt > T Then T := rt;
  End;
End;

Function SizeCode(N : String) : String;   // lay 0201/0402/... trong ten
Var i : Integer; S : String;
Begin
  Result := '';
  For i := 1 To Length(N) - 3 Do
  Begin
    S := Copy(N, i, 4);
    If (S = '0201') Or (S = '0402') Or (S = '0603') Or (S = '0805') Or (S = '1206') Or (S = '1210') Or (S = '1812') Or (S = '2010') Or (S = '2512') Then
    Begin Result := S; Exit; End;
  End;
End;

Function DfaClass(N : String; HasHole : Boolean) : String;
Var U, Sz : String;
Begin
  U := UpperCase(N); Sz := SizeCode(U);
  Result := 'TBD';
  If (Copy(U,1,4)='RES_') Or (Copy(U,1,4)='CAP_') Or (Copy(U,1,4)='IND_') Or (Copy(U,1,3)='FB_') Or (Copy(U,1,5)='FUSE_') Or (Copy(U,1,3)='DO_') Or (Copy(U,1,4)='LED_') Then
  Begin
    If Sz = '' Then Result := 'chip-ge-1210'
    Else If (Sz='1210') Or (Sz='1812') Or (Sz='2010') Or (Sz='2512') Then Result := 'chip-ge-1210'
    Else Result := 'chip-' + Sz;
  End
  Else If (Pos('QFN',U)>0) Or (Pos('DFN',U)>0) Or (Pos('VSON',U)>0) Or (Pos('SON',U)>0) Then Result := 'mlf'
  Else If (Pos('QFP',U)>0) Then Result := 'qfp'
  Else If (Pos('QSOP',U)>0) Then Result := 'qsop'
  Else If (Pos('SSOP',U)>0) Or (Pos('SOP',U)>0) Or (Pos('MSOP',U)>0) Then Result := 'sop'
  Else If (Pos('SOIC',U)>0) Or (Pos('SO-',U)>0) Then Result := 'soic'
  Else If (Pos('SOT',U)>0) Or (Pos('SC70',U)>0) Or (Pos('SC-70',U)>0) Then Result := 'sot'
  Else If (Pos('SOD',U)>0) Or (Pos('DO-214',U)>0) Then Result := 'sod'
  Else If (Pos('BGA',U)>0) Then Result := 'bga'
  Else If (Pos('XTAL',U)>0) Or (Pos('OSC',U)>0) Then Result := 'sm-can'
  Else If (Copy(U,1,5)='CONN_') Then
  Begin
    If HasHole Then Result := 'conn-th' Else Result := 'conn-sm';
  End;
End;

Function IsPassive2Pad(N : String) : Boolean;
Var U : String;
Begin
  U := UpperCase(N);
  Result := ((Copy(U,1,4)='RES_') Or (Copy(U,1,4)='CAP_') Or (Copy(U,1,4)='IND_') Or (Copy(U,1,3)='FB_') Or (Copy(U,1,5)='FUSE_')) And (SizeCode(U) <> '');
End;

Function IsSmallChip(N : String) : Boolean;     // <= 0805 -> can ROUTE KEEPOUT/TOP
Var S : String;
Begin
  S := SizeCode(UpperCase(N));
  Result := (S='0201') Or (S='0402') Or (S='0603') Or (S='0805');
End;

Procedure ProcessFootprint(Fp : IPCB_LibComponent);
Var
  It : IPCB_GroupIterator;
  Pr : IPCB_Primitive;
  Rc : TCoordRect;
  Ly : TLayer;
  hPad, hAsm, hM15, hBody : Boolean;
  qL, qB, qR, qT, aL, aB, aR, aT, cL, cB, cR, cT, bL, bB, bR, bT : TCoord;
  bdL, bdB, bdR, bdT : TCoord;
  hasAsmObj, hasSilk, hasM14, hasM16, hasM2, hasM3, hasM4, hasM5, hasRDAsm, hasRDSilk, hasKeep, hasHole, hasBody : Boolean;
  nPad : Integer;
  P1L, P1B, P1R, P1T, P2L, P2B, P2R, P2T : TCoord;
  bodyH, hgt : TCoord;
  has : Boolean;
  txtS, cls, desc : String;
  x1, x2, y1, y2 : TCoord;
  tx, ty : TCoord;
  dtxt : String;
Begin
  hPad := False; hAsm := False; hM15 := False; hBody := False;
  hasAsmObj := False; hasSilk := False; hasM14 := False; hasM16 := False; hasM2 := False;
  hasM3 := False; hasM4 := False; hasM5 := False; hasRDAsm := False; hasRDSilk := False; hasKeep := False;
  hasHole := False; hasBody := False; nPad := 0; bodyH := 0;
  qL:=0;qB:=0;qR:=0;qT:=0;aL:=0;aB:=0;aR:=0;aT:=0;cL:=0;cB:=0;cR:=0;cT:=0;bdL:=0;bdB:=0;bdR:=0;bdT:=0;
  P1L:=0;P1B:=0;P1R:=0;P1T:=0;P2L:=0;P2B:=0;P2R:=0;P2T:=0;

  It := Fp.GroupIterator_Create;
  Pr := It.FirstPCBObject;
  While Pr <> Nil Do
  Begin
    Rc := Pr.BoundingRectangle;
    If Pr.ObjectId = ePadObject Then
    Begin
      Grow(hPad, qL, qB, qR, qT, Rc.Left, Rc.Bottom, Rc.Right, Rc.Top);
      Inc(nPad);
      If nPad = 1 Then Begin P1L:=Rc.Left; P1B:=Rc.Bottom; P1R:=Rc.Right; P1T:=Rc.Top; End;
      If nPad = 2 Then Begin P2L:=Rc.Left; P2B:=Rc.Bottom; P2R:=Rc.Right; P2T:=Rc.Top; End;
      If Pr.HoleSize > 0 Then hasHole := True;
    End
    Else If Pr.ObjectId = eComponentBodyObject Then
    Begin
      hasBody := True;
      Grow(hBody, bdL, bdB, bdR, bdT, Rc.Left, Rc.Bottom, Rc.Right, Rc.Top);
      If Pr.OverallHeight > bodyH Then bodyH := Pr.OverallHeight;
    End
    Else
    Begin
      Ly := Pr.Layer;
      If Pr.ObjectId = eTextObject Then
      Begin
        txtS := Pr.Text;
        If Ly = eMechanical13 Then Begin If txtS = '.Designator' Then hasRDAsm := True; End;
        If Ly = eTopOverlay Then Begin If txtS = '.Designator' Then hasRDSilk := True; End;
        If Ly = eMechanical2 Then hasM2 := True;
        If Ly = eMechanical3 Then hasM3 := True;
        If Ly = eMechanical4 Then hasM4 := True;
        If Ly = eMechanical5 Then hasM5 := True;
      End
      Else
      Begin
        If Ly = eMechanical13 Then Begin hasAsmObj := True; Grow(hAsm, aL, aB, aR, aT, Rc.Left, Rc.Bottom, Rc.Right, Rc.Top); End;
        If Ly = eTopOverlay Then hasSilk := True;
        If Ly = eMechanical15 Then Begin Grow(hM15, cL, cB, cR, cT, Rc.Left, Rc.Bottom, Rc.Right, Rc.Top); End;
        If Ly = eMechanical14 Then hasM14 := True;
        If Ly = eMechanical16 Then hasM16 := True;
        If Ly = eKeepOutLayer Then hasKeep := True;
      End;
    End;
    Pr := It.NextPCBObject;
  End;
  Fp.GroupIterator_Destroy(It);

  If (Not hPad) And (Not hAsm) And (Not hBody) Then
  Begin
    Inc(nSkip); Report.Add('SKIP (khong co hinh hoc): ' + Fp.Name); Exit;
  End;

  // ---- khung co so B: courtyard cu neu co, neu khong thi pad U asm U body
  has := False;
  If hM15 Then Grow(has, bL, bB, bR, bT, cL, cB, cR, cT)
  Else
  Begin
    If hPad Then Grow(has, bL, bB, bR, bT, qL, qB, qR, qT);
    If hAsm Then Grow(has, bL, bB, bR, bT, aL, aB, aR, aT);
    If (Not hAsm) And hBody Then Grow(has, bL, bB, bR, bT, bdL, bdB, bdR, bdT);
  End;

  // ---- PLACE_BOUND_TOP (Mech15): chi them neu chua co
  If (Not hM15) And has Then
  Begin AddRect(Fp, bL, bB, bR, bT, eMechanical15, LINE_W); Inc(nPlace); End;
  // ---- DFA_BOUND_TOP (Mech14)
  If (Not hasM14) And has Then
  Begin AddRect(Fp, bL, bB, bR, bT, eMechanical14, LINE_W); Inc(nDfa); End;
  // ---- NO_PROBE_TOP (Mech16) = DFA + 15 mil
  If (Not hasM16) And has Then
  Begin AddRect(Fp, bL - MkS(NP_EXPAND), bB - MkS(NP_EXPAND), bR + MkS(NP_EXPAND), bT + MkS(NP_EXPAND), eMechanical16, LINE_W); Inc(nNp); End;
  // ---- BODY_CENTER (Mech2) tai goc (0,0)
  If Not hasM2 Then Begin AddText(Fp, OX, OY, eMechanical2, 'center', TXT_H); Inc(nCenter); End;
  // ---- Ref des RD*: assembly + silkscreen
  If Not hasRDAsm Then Begin AddText(Fp, OX, OY, eMechanical13, '.Designator', 25); Inc(nRD); End;
  If Not hasRDSilk Then Begin AddText(Fp, OX, OY + MkS(40), eTopOverlay, '.Designator', 25); Inc(nRD); End;

  // ---- Chieu cao + DFA_DEV_CLASS
  hgt := Fp.Height;
  If (hgt = 0) And (bodyH > 0) Then Begin Fp.Height := bodyH; hgt := bodyH; Inc(nHeight); End;
  cls := DfaClass(Fp.Name, hasHole);
  desc := Fp.Description;
  If Pos('DFA_DEV_CLASS', desc) = 0 Then
  Begin
    If desc <> '' Then desc := desc + ' | ';
    Fp.Description := desc + 'DFA_DEV_CLASS=' + cls;
    Inc(nDesc);
    If cls = 'TBD' Then Report.Add('DFA class TBD: ' + Fp.Name);
  End;

  // ---- text PROP / COMP_DIM / REV (xep phia duoi khung NO_PROBE)
  If has Then
  Begin
    tx := bL; ty := bB - MkS(NP_EXPAND) - MkS(30);
    If Not hasM3 Then Begin AddText(Fp, tx, ty, eMechanical3, COMPANY, TXT_H); Inc(nTxt); End;
    If Not hasM4 Then
    Begin
      AddText(Fp, tx, ty - MkS(30), eMechanical4, 'SYMBOL: ' + Fp.Name, TXT_H);
      If hgt > 0 Then dtxt := 'COMP HEIGHT: ' + IntToStr(Round(CoordToMils(hgt))) + ' MIL' Else dtxt := 'COMP HEIGHT: N/A';
      AddText(Fp, tx, ty - MkS(60), eMechanical4, dtxt, TXT_H);
      Inc(nTxt);
    End;
    If Not hasM5 Then
    Begin
      AddText(Fp, tx, ty - MkS(90), eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), TXT_H);
      AddText(Fp, tx, ty - MkS(120), eMechanical5, 'MANUFACTURE:', TXT_H);
      AddText(Fp, tx, ty - MkS(150), eMechanical5, 'P/N:', TXT_H);
      Inc(nTxt);
    End;
  End;

  // ---- ROUTE KEEPOUT/TOP cho chip <= 0805: dat tren phan than (asm) neu co
  If (Not hasKeep) And IsSmallChip(Fp.Name) And (hAsm Or hBody) Then
  Begin
    If hAsm Then AddFill(Fp, aL, aB, aR, aT, eKeepOutLayer)
    Else AddFill(Fp, bdL, bdB, bdR, bdT, eKeepOutLayer);
    Inc(nKeep);
  End;

  // ---- Silkscreen cho chip 2 chan chua co: 2 duong song song than, cach mep pad >= SILK_GAP
  If ADD_SILK_PASSIVE And (Not hasSilk) And IsPassive2Pad(Fp.Name) And (nPad = 2) And hAsm Then
  Begin
    If Abs((P1L + P1R) - (P2L + P2R)) >= Abs((P1B + P1T) - (P2B + P2T)) Then
    Begin   // hai pad nam ngang
      If (P1L + P1R) < (P2L + P2R) Then Begin x1 := P1R + MkS(SILK_GAP); x2 := P2L - MkS(SILK_GAP); End
      Else Begin x1 := P2R + MkS(SILK_GAP); x2 := P1L - MkS(SILK_GAP); End;
      If x1 < aL Then x1 := aL;
      If x2 > aR Then x2 := aR;
      If x2 - x1 >= MkS(10) Then
      Begin
        AddTrack(Fp, x1, aT, x2, aT, eTopOverlay, SILK_W);
        AddTrack(Fp, x1, aB, x2, aB, eTopOverlay, SILK_W);
        Inc(nSilk);
      End;
    End
    Else
    Begin   // hai pad nam doc
      If (P1B + P1T) < (P2B + P2T) Then Begin y1 := P1T + MkS(SILK_GAP); y2 := P2B - MkS(SILK_GAP); End
      Else Begin y1 := P2T + MkS(SILK_GAP); y2 := P1B - MkS(SILK_GAP); End;
      If y1 < aB Then y1 := aB;
      If y2 > aT Then y2 := aT;
      If y2 - y1 >= MkS(10) Then
      Begin
        AddTrack(Fp, aL, y1, aL, y2, eTopOverlay, SILK_W);
        AddTrack(Fp, aR, y1, aR, y2, eTopOverlay, SILK_W);
        Inc(nSilk);
      End;
    End;
  End;
  Inc(nFP);
  If Not hasAsmObj Then Report.Add('Chua co duong bao ASSEMBLY (Mech13), can ve tay: ' + Fp.Name);
  If (Not hasSilk) And (Not (ADD_SILK_PASSIVE And IsPassive2Pad(Fp.Name))) Then Report.Add('Chua co SILKSCREEN, can xem: ' + Fp.Name);
End;

Procedure SetLay(Stk : IPCB_LayerStack_V7; Ly : TLayer; Nm : String);
Var LO : IPCB_LayerObject_V7;
Begin
  LO := Stk.LayerObject_V7[Ly];
  If LO <> Nil Then
  Begin
    LO.MechanicalLayerEnabled := True;
    LO.Name := Nm;
  End;
End;

Procedure SetupLayerNames(Lib : IPCB_Library);
Var Stk : IPCB_LayerStack_V7;
Begin
  Try
    Stk := Lib.Board.LayerStack_V7;
    SetLay(Stk, eMechanical1,  'BODY_3D');
    SetLay(Stk, eMechanical2,  'BODY_CENTER');
    SetLay(Stk, eMechanical3,  'PROP');
    SetLay(Stk, eMechanical4,  'COMP_DIM');
    SetLay(Stk, eMechanical5,  'REV');
    SetLay(Stk, eMechanical9,  'NO_PROBE_BOTTOM');
    SetLay(Stk, eMechanical11, 'DFA_BOUND_BOTTOM');
    SetLay(Stk, eMechanical12, 'PLACE_BOUND_BOTTOM');
    SetLay(Stk, eMechanical13, 'ASSEMBLY_TOP');
    SetLay(Stk, eMechanical14, 'DFA_BOUND_TOP');
    SetLay(Stk, eMechanical15, 'PLACE_BOUND_TOP');
    SetLay(Stk, eMechanical16, 'NO_PROBE_TOP');
  Except
    Report.Add('CANH BAO: khong dat duoc ten lop tu dong. Tu dat trong Layers & Colors: M1 BODY_3D, M2 BODY_CENTER, M3 PROP, M4 COMP_DIM, M5 REV, M9 NO_PROBE_BOTTOM, M11 DFA_BOUND_BOTTOM, M12 PLACE_BOUND_BOTTOM, M13 ASSEMBLY_TOP, M14 DFA_BOUND_TOP, M15 PLACE_BOUND_TOP, M16 NO_PROBE_TOP');
  End;
End;

Procedure Run;
Var
  Lib : IPCB_Library;
  Li : IPCB_LibraryIterator;
  Fp : IPCB_LibComponent;
  Path : String;
  Lst : TInterfaceList;
  k : Integer;
Begin
  Lib := PCBServer.GetCurrentPCBLibrary;
  If Lib = Nil Then Begin ShowMessage('Hay mo mot file .PcbLib truoc khi chay script.'); Exit; End;
  Report := TStringList.Create;
  nFP:=0;nAsm:=0;nPlace:=0;nDfa:=0;nNp:=0;nCenter:=0;nTxt:=0;nKeep:=0;nSilk:=0;nRD:=0;nHeight:=0;nDesc:=0;nSkip:=0;nErr:=0;

  SetupLayerNames(Lib);

  GLib := Lib;
  Lst := TInterfaceList.Create;
  Li := Lib.LibraryIterator_Create;
  Li.SetState_FilterAll;
  Fp := Li.FirstPCBObject;
  While Fp <> Nil Do
  Begin
    Lst.Add(Fp);
    Fp := Li.NextPCBObject;
  End;
  Lib.LibraryIterator_Destroy(Li);
  For k := 0 To Lst.Count - 1 Do
  Begin
    Fp := Lst.Items[k];
    Try
      Lib.SetState_CurrentComponent(Fp);
      OX := Lib.Board.XOrigin; OY := Lib.Board.YOrigin;
      PCBServer.PreProcess;
      ProcessFootprint(Fp);
      PCBServer.PostProcess;
    Except
      Inc(nErr);
      Report.Add('LOI khi xu ly: ' + Fp.Name);
      PCBServer.PostProcess;
    End;
  End;
  Lib.Board.ViewManager_FullUpdate;

  Report.Insert(0, 'Footprint da xu ly: ' + IntToStr(nFP) + ' | bo qua: ' + IntToStr(nSkip) + ' | loi: ' + IntToStr(nErr));
  Report.Insert(1, 'Them PLACE_BOUND: ' + IntToStr(nPlace) + ' | DFA_BOUND: ' + IntToStr(nDfa) + ' | NO_PROBE: ' + IntToStr(nNp) + ' | BODY_CENTER: ' + IntToStr(nCenter));
  Report.Insert(2, 'Them RefDes: ' + IntToStr(nRD) + ' | text PROP/DIM/REV: ' + IntToStr(nTxt) + ' | Keepout: ' + IntToStr(nKeep) + ' | Silk chip: ' + IntToStr(nSilk) + ' | Height: ' + IntToStr(nHeight) + ' | DFA class: ' + IntToStr(nDesc));
  Path := 'C:\FP_AddLayers_report.txt';
  Try
    If Lib.Board.FileName <> '' Then Path := ExtractFilePath(Lib.Board.FileName) + 'FP_AddLayers_report.txt';
  Except
  End;
  Try
    Report.SaveToFile(Path);
  Except
    Path := 'khong ghi duoc file bao cao';
  End;
  ShowMessage('Xong. Bao cao: ' + Path + #13#10 + Report.Strings[0] + #13#10 + Report.Strings[1] + #13#10 + Report.Strings[2] + #13#10 + 'Hay luu PcbLib (Ctrl+S) neu OK.');
  Report.Free;
End;
