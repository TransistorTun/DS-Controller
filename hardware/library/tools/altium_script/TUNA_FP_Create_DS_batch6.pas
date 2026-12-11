{==============================================================================
  TUNA_FP_Create_DS.pas  -  sinh tu dong boi k2alt.py tu thu vien KiCad LabUAV_DS.pretty
  (ban goc = .kicad_mod; KHONG sua tay file nay, sua .kicad_mod roi sinh lai).
  Tao 2 footprint trong PcbLib DANG MO (focus). Footprint trung ten da co -> BO QUA.
  Cach dung: mo PcbLib (ban thu truoc), File > Run Script > TUNA_FP_Create_DS > Run.
  Sinh luc: 2026-12-11 09:55
==============================================================================}
Const
  AUTHOR  = 'TUNA';
  COMPANY = 'LAB UAV';
  DBGFILE = '';
Var
  Report : TStringList;
  DLog : TStringList;
  CurFp : IPCB_LibComponent;
  GLib : IPCB_Library;
  ModeB : Boolean;
  OX, OY : TCoord;
  nNew, nSkip, nBody, nMaskErr : Integer;

Procedure Dbg(S : String);
Begin
  If DBGFILE = '' Then Exit;
  DLog.Add(S);
  DLog.SaveToFile(DBGFILE);
End;

Function C(v : Double) : TCoord;
Begin
  Result := MMsToCoord(v);
End;

Procedure Reg(O : IPCB_Primitive);
Begin
  If ModeB Then
  Begin
    GLib.Board.AddPCBObject(O);
    PCBServer.SendMessageToRobots(GLib.Board.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, O.I_ObjectAddress);
  End
  Else
  Begin
    CurFp.AddPCBObject(O);
    PCBServer.SendMessageToRobots(CurFp.I_ObjectAddress, c_Broadcast, PCBM_BoardRegisteration, O.I_ObjectAddress);
  End;
End;

Procedure AddPad(Nm : String; X, Y, W, H, Msk, Pst : Double);
Var Pd : IPCB_Pad; Ch : TPadCache;
Begin
  Dbg('pad ' + Nm);
  Pd := PCBServer.PCBObjectFactory(ePadObject, eNoDimension, eCreate_Default);
  Dbg(' a');
  Pd.Mode := ePadMode_Simple;
  Pd.Layer := eTopLayer;
  Pd.HoleSize := 0;
  Pd.X := C(X) + OX; Pd.Y := C(Y) + OY;
  Pd.TopXSize := C(W); Pd.TopYSize := C(H);
  Pd.TopShape := eRectangular;
  Pd.Rotation := 0;
  Pd.Name := Nm;
  Reg(Pd);
  Dbg(' b');
  Try
    Ch := Pd.GetState_Cache;
    Ch.SolderMaskExpansion := C(Msk);
    Ch.SolderMaskExpansionValid := eCacheManual;
    Ch.PasteMaskExpansion := C(Pst);
    Ch.PasteMaskExpansionValid := eCacheManual;
    Pd.SetState_Cache := Ch;
  Except
    Inc(nMaskErr);
  End;
  Dbg(' c');
End;

Procedure AddPadR(Nm : String; X, Y, W, H, Msk, Pst : Double);
// pad SMD tron (W = H) hoac oval
Var Pd : IPCB_Pad; Ch : TPadCache;
Begin
  Pd := PCBServer.PCBObjectFactory(ePadObject, eNoDimension, eCreate_Default);
  Pd.Mode := ePadMode_Simple;
  Pd.Layer := eTopLayer;
  Pd.HoleSize := 0;
  Pd.X := C(X) + OX; Pd.Y := C(Y) + OY;
  Pd.TopXSize := C(W); Pd.TopYSize := C(H);
  Pd.TopShape := eRounded;
  Pd.Rotation := 0;
  Pd.Name := Nm;
  Reg(Pd);
  Try
    Ch := Pd.GetState_Cache;
    Ch.SolderMaskExpansion := C(Msk);
    Ch.SolderMaskExpansionValid := eCacheManual;
    Ch.PasteMaskExpansion := C(Pst);
    Ch.PasteMaskExpansionValid := eCacheManual;
    Pd.SetState_Cache := Ch;
  Except
    Inc(nMaskErr);
  End;
End;

Procedure AddPadTH(Nm : String; X, Y, W, H : Double; Shp : Integer; Hole, HoleLen : Double; Pl : Boolean; Msk : Double);
// chan xuyen lo: Shp 0 = vuong, 1 = tron/oval. HoleLen > Hole -> lo khe (slot) theo truc dai cua pad.
// Pl = False -> lo khong ma (NPTH)
Var Pd : IPCB_Pad; Ch : TPadCache; S : TShape;
Begin
  Pd := PCBServer.PCBObjectFactory(ePadObject, eNoDimension, eCreate_Default);
  Pd.Mode := ePadMode_Simple;
  Pd.Layer := eMultiLayer;
  Pd.X := C(X) + OX; Pd.Y := C(Y) + OY;
  If Shp = 0 Then S := eRectangular Else S := eRounded;
  Pd.TopShape := S; Pd.MidShape := S; Pd.BotShape := S;
  Pd.TopXSize := C(W); Pd.TopYSize := C(H);
  Pd.MidXSize := C(W); Pd.MidYSize := C(H);
  Pd.BotXSize := C(W); Pd.BotYSize := C(H);
  Pd.HoleSize := C(Hole);
  If HoleLen > Hole + 0.001 Then
  Begin
    Pd.HoleType := eSlotHole;
    Pd.HoleWidth := C(HoleLen);
    If H > W Then Pd.HoleRotation := 90 Else Pd.HoleRotation := 0;
  End;
  Pd.Plated := Pl;
  Pd.Rotation := 0;
  Pd.Name := Nm;
  Reg(Pd);
  Try
    Ch := Pd.GetState_Cache;
    Ch.SolderMaskExpansion := C(Msk);
    Ch.SolderMaskExpansionValid := eCacheManual;
    Pd.SetState_Cache := Ch;
  Except
    Inc(nMaskErr);
  End;
End;

Procedure AddTrk(X1, Y1, X2, Y2 : Double; Ly : TLayer; W : Double);
Var Tk : IPCB_Track;
Begin
  Tk := PCBServer.PCBObjectFactory(eTrackObject, eNoDimension, eCreate_Default);
  Tk.X1 := C(X1) + OX; Tk.Y1 := C(Y1) + OY; Tk.X2 := C(X2) + OX; Tk.Y2 := C(Y2) + OY;
  Tk.Layer := Ly; Tk.Width := C(W);
  Reg(Tk);
End;

Procedure AddBox(L, B, R, T : Double; Ly : TLayer; W : Double);
Begin
  AddTrk(L, B, R, B, Ly, W); AddTrk(R, B, R, T, Ly, W);
  AddTrk(R, T, L, T, Ly, W); AddTrk(L, T, L, B, Ly, W);
End;

Procedure AddFill(L, B, R, T : Double; Ly : TLayer);
Var Fl : IPCB_Fill;
Begin
  Dbg('fill');
  Fl := PCBServer.PCBObjectFactory(eFillObject, eNoDimension, eCreate_Default);
  Fl.X1Location := C(L) + OX; Fl.Y1Location := C(B) + OY; Fl.X2Location := C(R) + OX; Fl.Y2Location := C(T) + OY;
  Fl.Layer := Ly;
  Reg(Fl);
End;

Procedure AddArc(X, Y, R, W : Double; Ly : TLayer);
Var Ac : IPCB_Arc;
Begin
  Dbg('arc');
  Ac := PCBServer.PCBObjectFactory(eArcObject, eNoDimension, eCreate_Default);
  Ac.XCenter := C(X) + OX; Ac.YCenter := C(Y) + OY; Ac.Radius := C(R); Ac.LineWidth := C(W);
  Ac.StartAngle := 0; Ac.EndAngle := 360; Ac.Layer := Ly;
  Reg(Ac);
End;

Procedure AddRegion(Cn : IPCB_Contour; Ly : TLayer);
Var Rg : IPCB_Region;
Begin
  Dbg('region');
  Rg := PCBServer.PCBObjectFactory(eRegionObject, eNoDimension, eCreate_Default);
  Rg.SetOutlineContour(Cn);
  Rg.Layer := Ly;
  Reg(Rg);
End;

Procedure AddTxt(X, Y : Double; Ly : TLayer; S : String; H : Double);
Var Tx : IPCB_Text;
Begin
  Dbg('txt ' + S);
  Tx := PCBServer.PCBObjectFactory(eTextObject, eNoDimension, eCreate_Default);
  Tx.XLocation := C(X) + OX; Tx.YLocation := C(Y) + OY;
  Tx.Layer := Ly; Tx.UseTTFonts := False;
  Tx.Size := C(H); Tx.Width := MilsToCoord(2);
  Tx.Text := S;
  Reg(Tx);
End;

Procedure AddBody(L, B, R, T, H : Double);
Var Bd : IPCB_ComponentBody; Cb : IPCB_Contour; Md : IPCB_Model;
Begin
  Dbg('body');
  Try
    Cb := PCBServer.PCBContourFactory;
    Cb.AddPoint(C(L) + OX, C(B) + OY); Cb.AddPoint(C(R) + OX, C(B) + OY);
    Cb.AddPoint(C(R) + OX, C(T) + OY); Cb.AddPoint(C(L) + OX, C(T) + OY);
    Bd := PCBServer.PCBObjectFactory(eComponentBodyObject, eNoDimension, eCreate_Default);
    Bd.SetOutlineContour(Cb);
    Bd.Layer := eMechanical1;
    Bd.BodyProjection := eBoardSide_Top;
    Md := Bd.ModelFactory_CreateExtruded(0, C(H), $808080);
    Bd.SetModel(Md);
    Reg(Bd);
    Inc(nBody);
  Except
    Report.Add('  (khong tao duoc than 3D cho ' + CurFp.Name + ' - ve tay neu can)');
  End;
  Dbg('body ok');
End;

Procedure StartFp(Lib : IPCB_Library; Nm : String);
Var It : IPCB_LibraryIterator; F : IPCB_LibComponent; Found : Boolean;
Begin
  Dbg('start ' + Nm);
  CurFp := Nil; Found := False;
  It := Lib.LibraryIterator_Create;
  It.SetState_FilterAll;
  F := It.FirstPCBObject;
  While F <> Nil Do
  Begin
    If UpperCase(F.Name) = UpperCase(Nm) Then Found := True;
    F := It.NextPCBObject;
  End;
  Lib.LibraryIterator_Destroy(It);
  If Found Then
  Begin
    Inc(nSkip); Report.Add('BO QUA (da co ten nay): ' + Nm); Exit;
  End;
  CurFp := Lib.CreateNewComponent;
  CurFp.Name := Nm;
  Lib.RegisterComponent(CurFp);
  Lib.SetState_CurrentComponent(CurFp);
  OX := Lib.Board.XOrigin; OY := Lib.Board.YOrigin;
  PCBServer.PreProcess;
  Dbg('created ' + Nm + ' origin ' + IntToStr(OX) + ',' + IntToStr(OY));
End;

Procedure Done;
Begin
  PCBServer.PostProcess;
  GLib.Board.ViewManager_FullUpdate;
  Inc(nNew); Report.Add('TAO: ' + CurFp.Name);
  Dbg('done ' + CurFp.Name);
End;

Procedure DoAll;
Var
  Lib : IPCB_Library;
  Ct : IPCB_Contour;
  Path : String;
Begin
  Lib := PCBServer.GetCurrentPCBLibrary;
  If Lib = Nil Then Begin ShowMessage('Hay mo (focus) mot file .PcbLib truoc khi chay script.'); Exit; End;
  GLib := Lib;
  DLog := TStringList.Create;
  Report := TStringList.Create;
  nNew := 0; nSkip := 0; nBody := 0; nMaskErr := 0;
  Try
  // ===== PKG_CONN_JST_S3B-XH-SM4-TB
  StartFp(Lib, 'PKG_CONN_JST_S3B-XH-SM4-TB');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'S3B-XH-SM4-TB | JST XH 2.5mm 3P SMD cam ngang + 2 MP (pin 2S: BAT+/MID/BAT-) | Thu vien KiCad 10 chinh thuc JST_XH_S3B-XH-SM4-TB_1x03-1MP_P2.50mm_Horizontal (JST XH series connector, S3B-XH-SM4-TB (http://www.jst-mfg.com/product/pdf/eng/eXH.pdf)); goc doi ve tam than | DFA_DEV_CLASS=conn-sm';
    CurFp.Height := MMsToCoord(9.9);
    AddPad('1', -2.5, 5.05, 1.3, 4.5, 0.05, 0);
    AddPad('2', 0, 5.05, 1.3, 4.5, 0.05, 0);
    AddPad('3', 2.5, 5.05, 1.3, 4.5, 0.05, 0);
    AddPad('MP', -5.7, -1.75, 1.8, 3.9, 0.05, 0);
    AddPad('MP', 5.7, -1.75, 1.8, 3.9, 0.05, 0);
    AddTrk(-4.4, 3.5, -5.45, 2.45, eMechanical13, 0.1);
    AddTrk(-4.575, -3.675, 4.575, -3.675, eTopOverlay, 0.15);
    AddTrk(5.625, 0.425, 5.625, 3.675, eTopOverlay, 0.15);
    AddTrk(-5.625, 3.675, -3.375, 3.675, eTopOverlay, 0.15);
    AddTrk(-1.625, 3.675, -0.875, 3.675, eTopOverlay, 0.15);
    AddTrk(0.875, 3.675, 1.625, 3.675, eTopOverlay, 0.15);
    AddTrk(3.375, 3.675, 5.625, 3.675, eTopOverlay, 0.15);
    AddTrk(-5.625, 0.425, -5.625, 3.675, eTopOverlay, 0.15);
    AddBox(-5.45, -3.5, 5.45, 3.5, eMechanical13, 0.1);
    AddArc(-2.5, 7.7, 0.075, 0.15, eTopOverlay);
    AddBox(-6.6, -3.7, 6.6, 7.3, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-6.6, -3.7, 6.6, 7.3, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-6.981, -4.081, 6.981, 7.681, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-6.6, 7.981, eTopOverlay, '.Designator', 0.635);
    AddTxt(-6.6, -4.881, eMechanical3, COMPANY, 0.508);
    AddTxt(-6.6, -5.643, eMechanical4, 'SYMBOL: PKG_CONN_JST_S3B-XH-SM4-TB', 0.508);
    AddTxt(-6.6, -6.405, eMechanical4, 'COMP HEIGHT: 390 MIL', 0.508);
    AddTxt(-6.6, -7.167, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-6.6, -7.929, eMechanical5, 'MANUFACTURE: JST', 0.508);
    AddTxt(-6.6, -8.691, eMechanical5, 'P/N: S3B-XH-SM4-TB', 0.508);
    AddBody(-5.45, -3.5, 5.45, 3.5, 9.9);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_CONN_JST_S3B-XH-SM4-TB');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_SW_TACT_6X6_SMD
  StartFp(Lib, 'PKG_SW_TACT_6X6_SMD');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'KH-6X6X5H-STM | Nut nhan 6x6mm cao 5mm SMD 4 chan; A-B noi nhau = pin 1-2, C-D noi nhau = pin 3-4 | Kinghelm KH-6X6X5H-STM (RS6647WA-LF): Recommended P.C.B layout 10.0/8.0 x 5.5/3.5 -> pad 1.0x1.0 tai (+-4.5, +-2.25); than 6x6 | DFA_DEV_CLASS=conn-sm';
    CurFp.Height := MMsToCoord(5);
    AddPad('1', -4.5, 2.25, 1, 1, 0.05, 0);
    AddPad('2', 4.5, 2.25, 1, 1, 0.05, 0);
    AddPad('3', -4.5, -2.25, 1, 1, 0.05, 0);
    AddPad('4', 4.5, -2.25, 1, 1, 0.05, 0);
    AddTrk(-2.1, 3, -3, 2.1, eMechanical13, 0.1);
    AddTrk(-3.175, -3.175, 3.175, -3.175, eTopOverlay, 0.15);
    AddTrk(3.175, -3.175, 3.175, 3.175, eTopOverlay, 0.15);
    AddTrk(-3.175, 3.175, 3.175, 3.175, eTopOverlay, 0.15);
    AddTrk(-3.175, -3.175, -3.175, 3.175, eTopOverlay, 0.15);
    AddBox(-3, -3, 3, 3, eMechanical13, 0.1);
    AddArc(-5.4, 2.25, 0.075, 0.15, eTopOverlay);
    AddBox(-5, -3, 5, 3, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-5, -3, 5, 3, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-5.381, -3.381, 5.381, 3.381, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-5, 3.681, eTopOverlay, '.Designator', 0.635);
    AddTxt(-5, -4.181, eMechanical3, COMPANY, 0.508);
    AddTxt(-5, -4.943, eMechanical4, 'SYMBOL: PKG_SW_TACT_6X6_SMD', 0.508);
    AddTxt(-5, -5.705, eMechanical4, 'COMP HEIGHT: 197 MIL', 0.508);
    AddTxt(-5, -6.467, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-5, -7.229, eMechanical5, 'MANUFACTURE: Kinghelm', 0.508);
    AddTxt(-5, -7.991, eMechanical5, 'P/N: KH-6X6X5H-STM', 0.508);
    AddBody(-3, -3, 3, 3, 5);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_SW_TACT_6X6_SMD');
    PCBServer.PostProcess;
  End;
  Lib.Board.ViewManager_FullUpdate;
  Report.Insert(0, 'Tao moi: ' + IntToStr(nNew) + ' | bo qua: ' + IntToStr(nSkip) + ' | than 3D: ' + IntToStr(nBody) + ' | pad loi mask/paste: ' + IntToStr(nMaskErr));
  Path := 'C:\FP_Create_DS_report.txt';
  Try
    If Lib.Board.FileName <> '' Then Path := ExtractFilePath(Lib.Board.FileName) + 'FP_Create_DS_report.txt';
  Except
  End;
  Try
    Report.SaveToFile(Path);
  Except
    Path := 'khong ghi duoc file bao cao';
  End;
  DLog.Free;
  ShowMessage('Xong. ' + Report.Strings[0] + #13#10 + 'Bao cao: ' + Path + #13#10 + 'Kiem tra roi luu PcbLib (Ctrl+S).');
  Report.Free;
End;

Procedure Run;
Begin
  ModeB := True;     // gan vao Board cua footprint hien hanh (cach dung trong PcbLib)
  DoAll;
End;
