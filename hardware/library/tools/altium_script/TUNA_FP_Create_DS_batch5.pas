{==============================================================================
  TUNA_FP_Create_DS.pas  -  sinh tu dong boi k2alt.py tu thu vien KiCad LabUAV_DS.pretty
  (ban goc = .kicad_mod; KHONG sua tay file nay, sua .kicad_mod roi sinh lai).
  Tao 10 footprint trong PcbLib DANG MO (focus). Footprint trung ten da co -> BO QUA.
  Cach dung: mo PcbLib (ban thu truoc), File > Run Script > TUNA_FP_Create_DS > Run.
  Sinh luc: 2026-12-11 09:56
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
  // ===== IND_0805
  StartFp(Lib, 'IND_0805');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'MLZ2012M150W | Cuon cam 0805 (2012), land IPC-7351 nominal | Thu vien KiCad 10 chinh thuc L_0805_2012Metric (Inductor SMD 0805 (2012 Metric), square (rectangular) end terminal, IPC-7351 nominal, (Body size source: IPC-SM-782 page 80, https://www.pcb-3d.com/wordpress/wp-content/uploads/ipc-sm-782a_amendment_1_and_2.pdf)); goc doi ve tam than | DFA_DEV_CLASS=chip-0805';
    CurFp.Height := MMsToCoord(1.25);
    AddPad('1', -1.0625, 0, 0.875, 1.2, 0.05, 0);
    AddPad('2', 1.0625, 0, 0.875, 1.2, 0.05, 0);
    AddTrk(-0.865, -0.45, -1, -0.315, eMechanical13, 0.1);
    AddTrk(-0.4, -0.625, 0.4, -0.625, eTopOverlay, 0.15);
    AddTrk(-0.4, 0.625, 0.4, 0.625, eTopOverlay, 0.15);
    AddBox(-1, -0.45, 1, 0.45, eMechanical13, 0.1);
    AddArc(-1.9, 0, 0.075, 0.15, eTopOverlay);
    AddBox(-1.5, -0.6, 1.5, 0.6, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-1.5, -0.6, 1.5, 0.6, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-1.881, -0.981, 1.881, 0.981, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-1.5, 1.281, eTopOverlay, '.Designator', 0.635);
    AddTxt(-1.5, -1.781, eMechanical3, COMPANY, 0.508);
    AddTxt(-1.5, -2.543, eMechanical4, 'SYMBOL: IND_0805', 0.508);
    AddTxt(-1.5, -3.305, eMechanical4, 'COMP HEIGHT: 49 MIL', 0.508);
    AddTxt(-1.5, -4.067, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-1.5, -4.829, eMechanical5, 'MANUFACTURE: TDK', 0.508);
    AddTxt(-1.5, -5.591, eMechanical5, 'P/N: MLZ2012M150W', 0.508);
    AddBody(-1, -0.45, 1, 0.45, 1.25);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'IND_0805');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_BATT_KEYSTONE_3000
  StartFp(Lib, 'PKG_BATT_KEYSTONE_3000');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := '3000 | De pin cuc 12mm SMT: 2 tab (+) va pad tron (-) 10.2mm | Thu vien KiCad 10 chinh thuc BatteryHolder_Keystone_3000_1x12mm (http://www.keyelco.com/product-pdf.cfm?p=777); goc doi ve tam than | DFA_DEV_CLASS=sm-can';
    CurFp.Height := MMsToCoord(3.17);
    AddPad('1', -7.9, -1.3, 3.5, 3.3, 0.05, 0);
    AddPad('1', 7.9, -1.3, 3.5, 3.3, 0.05, 0);
    AddPadR('2', 0, -1.3, 10.2, 10.2, 0.05, 0);
    AddTrk(-4.98, -5.4, -6.6, -3.78, eMechanical13, 0.1);
    AddTrk(-6.775, -5.575, -5.325, -5.575, eTopOverlay, 0.15);
    AddTrk(5.325, -5.575, 6.775, -5.575, eTopOverlay, 0.15);
    AddTrk(6.775, -5.575, 6.775, -3.175, eTopOverlay, 0.15);
    AddTrk(6.775, 0.575, 6.775, 5.575, eTopOverlay, 0.15);
    AddTrk(-6.775, 5.575, 6.775, 5.575, eTopOverlay, 0.15);
    AddTrk(-6.775, -5.575, -6.775, -3.175, eTopOverlay, 0.15);
    AddTrk(-6.775, 0.575, -6.775, 5.575, eTopOverlay, 0.15);
    AddBox(-6.6, -5.4, 6.6, 5.4, eMechanical13, 0.1);
    AddArc(-10.05, -1.3, 0.075, 0.15, eTopOverlay);
    AddBox(-9.65, -6.4, 9.65, 5.4, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-9.65, -6.4, 9.65, 5.4, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-10.031, -6.781, 10.031, 5.781, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-9.65, 6.081, eTopOverlay, '.Designator', 0.635);
    AddTxt(-9.65, -7.581, eMechanical3, COMPANY, 0.508);
    AddTxt(-9.65, -8.343, eMechanical4, 'SYMBOL: PKG_BATT_KEYSTONE_3000', 0.508);
    AddTxt(-9.65, -9.105, eMechanical4, 'COMP HEIGHT: 125 MIL', 0.508);
    AddTxt(-9.65, -9.867, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-9.65, -10.629, eMechanical5, 'MANUFACTURE: Keystone', 0.508);
    AddTxt(-9.65, -11.391, eMechanical5, 'P/N: 3000', 0.508);
    AddBody(-6.6, -5.4, 6.6, 5.4, 3.17);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_BATT_KEYSTONE_3000');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_CONN_JST_S2B-XH-A
  StartFp(Lib, 'PKG_CONN_JST_S2B-XH-A');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'S2B-XH-A | JST XH 2.5mm 2P THT cam ngang (loa) | Thu vien KiCad 10 chinh thuc JST_XH_S2B-XH-A_1x02_P2.50mm_Horizontal (JST XH series connector, S2B-XH-A (http://www.jst-mfg.com/product/pdf/eng/eXH.pdf)); goc doi ve tam than | DFA_DEV_CLASS=conn-th';
    CurFp.Height := MMsToCoord(7);
    AddPadTH('1', -1.25, 3.45, 1.7, 2, 0, 1, 1, True, 0.05);
    AddPadTH('2', 1.25, 3.45, 1.7, 2, 1, 1, 1, True, 0.05);
    AddTrk(-2.59, 5.75, -3.7, 4.64, eMechanical13, 0.1);
    AddTrk(-3.875, -5.925, 3.875, -5.925, eTopOverlay, 0.15);
    AddTrk(3.875, -5.925, 3.875, 5.925, eTopOverlay, 0.15);
    AddTrk(-3.875, 5.925, 3.875, 5.925, eTopOverlay, 0.15);
    AddTrk(-3.875, -5.925, -3.875, 5.925, eTopOverlay, 0.15);
    AddBox(-3.7, -5.75, 3.7, 5.75, eMechanical13, 0.1);
    AddArc(-1.25, 4.85, 0.075, 0.15, eTopOverlay);
    AddBox(-3.7, -5.75, 3.7, 5.75, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-3.7, -5.75, 3.7, 5.75, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-4.081, -6.131, 4.081, 6.131, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-3.7, 6.431, eTopOverlay, '.Designator', 0.635);
    AddTxt(-3.7, -6.931, eMechanical3, COMPANY, 0.508);
    AddTxt(-3.7, -7.693, eMechanical4, 'SYMBOL: PKG_CONN_JST_S2B-XH-A', 0.508);
    AddTxt(-3.7, -8.455, eMechanical4, 'COMP HEIGHT: 276 MIL', 0.508);
    AddTxt(-3.7, -9.217, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-3.7, -9.979, eMechanical5, 'MANUFACTURE: JST', 0.508);
    AddTxt(-3.7, -10.741, eMechanical5, 'P/N: S2B-XH-A', 0.508);
    AddBody(-3.7, -5.75, 3.7, 5.75, 7);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_CONN_JST_S2B-XH-A');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_CONN_JST_SM03B-SRSS-TB
  StartFp(Lib, 'PKG_CONN_JST_SM03B-SRSS-TB');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'SM03B-SRSS-TB | JST SH 1.0mm 3P SMD cam ngang + 2 MP | Thu vien KiCad 10 chinh thuc JST_SH_SM03B-SRSS-TB_1x03-1MP_P1.00mm_Horizontal (JST SH series connector, SM03B-SRSS-TB (http://www.jst-mfg.com/product/pdf/eng/eSH.pdf)); goc doi ve tam than | DFA_DEV_CLASS=conn-sm';
    CurFp.Height := MMsToCoord(2.95);
    AddPad('1', -1, 2.45, 0.6, 1.55, 0.05, 0);
    AddPad('2', 0, 2.45, 0.6, 1.55, 0.05, 0);
    AddPad('3', 1, 2.45, 0.6, 1.55, 0.05, 0);
    AddPad('4', -2.3, -1.425, 1.2, 1.8, 0.05, 0);
    AddPad('5', 2.3, -1.425, 1.2, 1.8, 0.05, 0);
    AddTrk(-1.8625, 2.125, -2.5, 1.4875, eMechanical13, 0.1);
    AddTrk(-1.475, -2.3, 1.475, -2.3, eTopOverlay, 0.15);
    AddTrk(2.675, -0.3, 2.675, 2.3, eTopOverlay, 0.15);
    AddTrk(-2.675, 2.3, -1.525, 2.3, eTopOverlay, 0.15);
    AddTrk(1.525, 2.3, 2.675, 2.3, eTopOverlay, 0.15);
    AddTrk(-2.675, -0.3, -2.675, 2.3, eTopOverlay, 0.15);
    AddBox(-2.5, -2.125, 2.5, 2.125, eMechanical13, 0.1);
    AddArc(-1, 3.625, 0.075, 0.15, eTopOverlay);
    AddBox(-2.9, -2.325, 2.9, 3.225, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-2.9, -2.325, 2.9, 3.225, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-3.281, -2.706, 3.281, 3.606, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-2.9, 3.906, eTopOverlay, '.Designator', 0.635);
    AddTxt(-2.9, -3.506, eMechanical3, COMPANY, 0.508);
    AddTxt(-2.9, -4.268, eMechanical4, 'SYMBOL: PKG_CONN_JST_SM03B-SRSS-TB', 0.508);
    AddTxt(-2.9, -5.03, eMechanical4, 'COMP HEIGHT: 116 MIL', 0.508);
    AddTxt(-2.9, -5.792, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-2.9, -6.554, eMechanical5, 'MANUFACTURE: JST', 0.508);
    AddTxt(-2.9, -7.316, eMechanical5, 'P/N: SM03B-SRSS-TB', 0.508);
    AddBody(-2.5, -2.125, 2.5, 2.125, 2.95);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_CONN_JST_SM03B-SRSS-TB');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_CONN_JST_SM09B-GHS-TB
  StartFp(Lib, 'PKG_CONN_JST_SM09B-GHS-TB');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'SM09B-GHS-TB | JST GH 1.25mm 9P SMD cam ngang + 2 MP | Thu vien KiCad 10 chinh thuc JST_GH_SM09B-GHS-TB_1x09-1MP_P1.25mm_Horizontal (JST GH series connector, SM09B-GHS-TB (http://www.jst-mfg.com/product/pdf/eng/eGH.pdf)); goc doi ve tam than | DFA_DEV_CLASS=conn-sm';
    CurFp.Height := MMsToCoord(4.25);
    AddPad('1', -5, 2.275, 0.6, 1.7, 0.05, 0);
    AddPad('2', -3.75, 2.275, 0.6, 1.7, 0.05, 0);
    AddPad('3', -2.5, 2.275, 0.6, 1.7, 0.05, 0);
    AddPad('4', -1.25, 2.275, 0.6, 1.7, 0.05, 0);
    AddPad('5', 0, 2.275, 0.6, 1.7, 0.05, 0);
    AddPad('6', 1.25, 2.275, 0.6, 1.7, 0.05, 0);
    AddPad('7', 2.5, 2.275, 0.6, 1.7, 0.05, 0);
    AddPad('8', 3.75, 2.275, 0.6, 1.7, 0.05, 0);
    AddPad('9', 5, 2.275, 0.6, 1.7, 0.05, 0);
    AddPad('10', -6.85, -0.925, 1, 2.7, 0.05, 0);
    AddPad('11', 6.85, -0.925, 1, 2.7, 0.05, 0);
    AddTrk(-6.6425, 2.025, -7.25, 1.4175, eMechanical13, 0.1);
    AddTrk(-6.125, -2.2, 6.125, -2.2, eTopOverlay, 0.15);
    AddTrk(7.425, 0.65, 7.425, 2.2, eTopOverlay, 0.15);
    AddTrk(-7.425, 2.2, -5.525, 2.2, eTopOverlay, 0.15);
    AddTrk(-4.475, 2.2, -4.275, 2.2, eTopOverlay, 0.15);
    AddTrk(-3.225, 2.2, -3.025, 2.2, eTopOverlay, 0.15);
    AddTrk(3.025, 2.2, 3.225, 2.2, eTopOverlay, 0.15);
    AddTrk(4.275, 2.2, 4.475, 2.2, eTopOverlay, 0.15);
    AddTrk(5.525, 2.2, 7.425, 2.2, eTopOverlay, 0.15);
    AddTrk(-7.425, 0.65, -7.425, 2.2, eTopOverlay, 0.15);
    AddBox(-7.25, -2.025, 7.25, 2.025, eMechanical13, 0.1);
    AddArc(-5, 3.525, 0.075, 0.15, eTopOverlay);
    AddBox(-7.35, -2.275, 7.35, 3.125, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-7.35, -2.275, 7.35, 3.125, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-7.731, -2.656, 7.731, 3.506, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-7.35, 3.806, eTopOverlay, '.Designator', 0.635);
    AddTxt(-7.35, -3.456, eMechanical3, COMPANY, 0.508);
    AddTxt(-7.35, -4.218, eMechanical4, 'SYMBOL: PKG_CONN_JST_SM09B-GHS-TB', 0.508);
    AddTxt(-7.35, -4.98, eMechanical4, 'COMP HEIGHT: 167 MIL', 0.508);
    AddTxt(-7.35, -5.742, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-7.35, -6.504, eMechanical5, 'MANUFACTURE: JST', 0.508);
    AddTxt(-7.35, -7.266, eMechanical5, 'P/N: SM09B-GHS-TB', 0.508);
    AddBody(-7.25, -2.025, 7.25, 2.025, 4.25);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_CONN_JST_SM09B-GHS-TB');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_IND_MWSA0503S
  StartFp(Lib, 'PKG_IND_MWSA0503S');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'MWSA0503S-4R7MT | Cuon cam molded 5.4x5.2x2.8mm | Thu vien KiCad 10 chinh thuc L_Sunlord_MWSA0503S (Inductor, Sunlord, MWSA0503S, 5.4x5.2x2.8mm, (https://sunlordinc.com/Download.aspx?file=L1VwbG9hZEZpbGVzL1BERl9DYXQvMjAyMjExMTUxNDQ4MDU0NTQucGRm&lan=en)); goc doi ve tam than | DFA_DEV_CLASS=chip-ge-1210';
    CurFp.Height := MMsToCoord(2.8);
    AddPad('1', -2.05, 0, 1.9, 2.5, 0.05, 0);
    AddPad('2', 2.05, 0, 1.9, 2.5, 0.05, 0);
    AddTrk(-1.92, -2.6, -2.7, -1.82, eMechanical13, 0.1);
    AddTrk(-2.875, -2.775, 2.875, -2.775, eTopOverlay, 0.15);
    AddTrk(2.875, -2.775, 2.875, -1.475, eTopOverlay, 0.15);
    AddTrk(2.875, 1.475, 2.875, 2.775, eTopOverlay, 0.15);
    AddTrk(-2.875, 2.775, 2.875, 2.775, eTopOverlay, 0.15);
    AddTrk(-2.875, -2.775, -2.875, -1.475, eTopOverlay, 0.15);
    AddTrk(-2.875, 1.475, -2.875, 2.775, eTopOverlay, 0.15);
    AddBox(-2.7, -2.6, 2.7, 2.6, eMechanical13, 0.1);
    AddArc(-3.4, 0, 0.075, 0.15, eTopOverlay);
    AddBox(-3, -2.6, 3, 2.6, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-3, -2.6, 3, 2.6, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-3.381, -2.981, 3.381, 2.981, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-3, 3.281, eTopOverlay, '.Designator', 0.635);
    AddTxt(-3, -3.781, eMechanical3, COMPANY, 0.508);
    AddTxt(-3, -4.543, eMechanical4, 'SYMBOL: PKG_IND_MWSA0503S', 0.508);
    AddTxt(-3, -5.305, eMechanical4, 'COMP HEIGHT: 110 MIL', 0.508);
    AddTxt(-3, -6.067, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-3, -6.829, eMechanical5, 'MANUFACTURE: Sunlord', 0.508);
    AddTxt(-3, -7.591, eMechanical5, 'P/N: MWSA0503S-4R7MT', 0.508);
    AddBody(-2.7, -2.6, 2.7, 2.6, 2.8);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_IND_MWSA0503S');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_LED_WS2812B-2020
  StartFp(Lib, 'PKG_LED_WS2812B-2020');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'WS2812B-2020 | LED RGB dia chi 2.0x2.0mm, 4 pad | Thu vien KiCad 10 chinh thuc LED_WS2812B-2020_PLCC4_2.0x2.0mm (2.0mm x 2.0mm Addressable RGB LED NeoPixel Nano, 12 mA, https://cdn-shop.adafruit.com/product-files/4684/4684_WS2812B-2020_V1.3_EN.pdf); goc doi ve tam than | DFA_DEV_CLASS=chip-0805';
    CurFp.Height := MMsToCoord(0.84);
    AddPad('1', -0.915, 0.55, 0.7, 0.7, 0.05, 0);
    AddPad('2', -0.915, -0.55, 0.7, 0.7, 0.05, 0);
    AddPad('3', 0.915, -0.55, 0.7, 0.7, 0.05, 0);
    AddPad('4', 0.915, 0.55, 0.7, 0.7, 0.05, 0);
    AddTrk(-0.8, 1, -1.1, 0.7, eMechanical13, 0.1);
    AddTrk(-1.275, -1.175, 1.275, -1.175, eTopOverlay, 0.15);
    AddTrk(-1.275, 1.175, 1.275, 1.175, eTopOverlay, 0.15);
    AddBox(-1.1, -1, 1.1, 1, eMechanical13, 0.1);
    AddArc(-1.665, 0.55, 0.075, 0.15, eTopOverlay);
    AddBox(-1.265, -1, 1.265, 1, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-1.265, -1, 1.265, 1, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-1.646, -1.381, 1.646, 1.381, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-1.265, 1.681, eTopOverlay, '.Designator', 0.635);
    AddTxt(-1.265, -2.181, eMechanical3, COMPANY, 0.508);
    AddTxt(-1.265, -2.943, eMechanical4, 'SYMBOL: PKG_LED_WS2812B-2020', 0.508);
    AddTxt(-1.265, -3.705, eMechanical4, 'COMP HEIGHT: 33 MIL', 0.508);
    AddTxt(-1.265, -4.467, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-1.265, -5.229, eMechanical5, 'MANUFACTURE: Worldsemi', 0.508);
    AddTxt(-1.265, -5.991, eMechanical5, 'P/N: WS2812B-2020', 0.508);
    AddBody(-1.1, -1, 1.1, 1, 0.84);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_LED_WS2812B-2020');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_TC2030-IDC-NL
  StartFp(Lib, 'PKG_TC2030-IDC-NL');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'TC2030-IDC-NL | Pad cap Tag-Connect TC2030 No-Legs: 6 pad 0.787 + 3 lo NPTH 0.991 | Thu vien KiCad 10 chinh thuc Tag-Connect_TC2030-IDC-NL_2x03_P1.27mm_Vertical (Tag-Connect programming header; http://www.tag-connect.com/Materials/TC2030-IDC-NL.pdf); goc doi ve tam than | DFA_DEV_CLASS=tbd';
    CurFp.Height := MMsToCoord(0.035);
    AddPadR('1', -1.27, -0.635, 0.7874, 0.7874, 0.05, -0.3937);
    AddPadR('2', -1.27, 0.635, 0.7874, 0.7874, 0.05, -0.3937);
    AddPadR('3', 0, -0.635, 0.7874, 0.7874, 0.05, -0.3937);
    AddPadR('4', 0, 0.635, 0.7874, 0.7874, 0.05, -0.3937);
    AddPadR('5', 1.27, -0.635, 0.7874, 0.7874, 0.05, -0.3937);
    AddPadR('6', 1.27, 0.635, 0.7874, 0.7874, 0.05, -0.3937);
    AddTrk(-2.582, -1.5115, -3.0355, -1.0581, eMechanical13, 0.1);
    AddTrk(-3.2105, -1.6865, 1.8197, -1.6865, eTopOverlay, 0.15);
    AddTrk(3.2105, -0.2957, 3.2105, 0.2957, eTopOverlay, 0.15);
    AddTrk(-3.2105, 1.6865, 1.8197, 1.6865, eTopOverlay, 0.15);
    AddTrk(-3.2105, -1.6865, -3.2105, -0.7203, eTopOverlay, 0.15);
    AddTrk(-3.2105, 0.7203, -3.2105, 1.6865, eTopOverlay, 0.15);
    AddBox(-3.0355, -1.5115, 3.0355, 1.5115, eMechanical13, 0.1);
    AddArc(-1.27, -1.4287, 0.075, 0.15, eTopOverlay);
    AddBox(-3.0355, -1.5115, 3.0355, 1.5115, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-3.0355, -1.5115, 3.0355, 1.5115, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-3.4165, -1.8925, 3.4165, 1.8925, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-3.0355, 2.1925, eTopOverlay, '.Designator', 0.635);
    AddTxt(-3.0355, -2.6925, eMechanical3, COMPANY, 0.508);
    AddTxt(-3.0355, -3.4545, eMechanical4, 'SYMBOL: PKG_TC2030-IDC-NL', 0.508);
    AddTxt(-3.0355, -4.2165, eMechanical4, 'COMP HEIGHT: 1 MIL', 0.508);
    AddTxt(-3.0355, -4.9785, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-3.0355, -5.7405, eMechanical5, 'MANUFACTURE: Tag-Connect', 0.508);
    AddTxt(-3.0355, -6.5025, eMechanical5, 'P/N: TC2030-IDC-NL', 0.508);
    AddBody(-3.0355, -1.5115, 3.0355, 1.5115, 0.035);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_TC2030-IDC-NL');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_XTAL_5032-2
  StartFp(Lib, 'PKG_XTAL_5032-2');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'ECS-80-12-30Q-DS-TR | Thach anh 5.0x3.2mm 2 pad | Thu vien KiCad 10 chinh thuc Crystal_SMD_5032-2Pin_5.0x3.2mm (SMD2520/2, Crystal, 5.0x3.2mm package, SMD, http://www.icbase.com/File/PDF/HKC/HKC00061008.pdf); goc doi ve tam than | DFA_DEV_CLASS=sm-can';
    CurFp.Height := MMsToCoord(0.8);
    AddPad('1', -1.85, 0, 2, 2.4, 0.05, 0);
    AddPad('2', 1.85, 0, 2, 2.4, 0.05, 0);
    AddTrk(-2.02, -1.6, -2.5, -1.12, eMechanical13, 0.1);
    AddTrk(-2.675, -1.775, 2.675, -1.775, eTopOverlay, 0.15);
    AddTrk(2.675, -1.775, 2.675, -1.425, eTopOverlay, 0.15);
    AddTrk(2.675, 1.425, 2.675, 1.775, eTopOverlay, 0.15);
    AddTrk(-2.675, 1.775, 2.675, 1.775, eTopOverlay, 0.15);
    AddTrk(-2.675, -1.775, -2.675, -1.425, eTopOverlay, 0.15);
    AddTrk(-2.675, 1.425, -2.675, 1.775, eTopOverlay, 0.15);
    AddBox(-2.5, -1.6, 2.5, 1.6, eMechanical13, 0.1);
    AddArc(-3.25, 0, 0.075, 0.15, eTopOverlay);
    AddBox(-2.85, -1.6, 2.85, 1.6, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-2.85, -1.6, 2.85, 1.6, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-3.231, -1.981, 3.231, 1.981, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-2.85, 2.281, eTopOverlay, '.Designator', 0.635);
    AddTxt(-2.85, -2.781, eMechanical3, COMPANY, 0.508);
    AddTxt(-2.85, -3.543, eMechanical4, 'SYMBOL: PKG_XTAL_5032-2', 0.508);
    AddTxt(-2.85, -4.305, eMechanical4, 'COMP HEIGHT: 31 MIL', 0.508);
    AddTxt(-2.85, -5.067, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-2.85, -5.829, eMechanical5, 'MANUFACTURE: ECS', 0.508);
    AddTxt(-2.85, -6.591, eMechanical5, 'P/N: ECS-80-12-30Q-DS-TR', 0.508);
    AddBody(-2.5, -1.6, 2.5, 1.6, 0.8);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_XTAL_5032-2');
    PCBServer.PostProcess;
  End;
  Try
  // ===== SW_EC11E15244G1
  StartFp(Lib, 'SW_EC11E15244G1');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'EC11E15244G1 | Encoder EC11 co nut nhan, truc dung 20mm, THT | Thu vien KiCad 10 chinh thuc RotaryEncoder_Alps_EC11E-Switch_Vertical_H20mm (Alps rotary encoder, EC11E... with switch, vertical shaft, http://www.alps.com/prod/info/E/HTML/Encoder/Incremental/EC11/EC11E15204A3.html); goc doi ve tam than | DFA_DEV_CLASS=conn-th';
    CurFp.Height := MMsToCoord(20);
    AddPadTH('A', -7.5, 2.5, 2, 2, 0, 1, 1, True, 0.05);
    AddPadTH('B', -7.5, -2.5, 2, 2, 1, 1, 1, True, 0.05);
    AddPadTH('C', -7.5, 0, 2, 2, 1, 1, 1, True, 0.05);
    AddPadTH('MP', 0, 5.6, 3.2, 2, 0, 1.5, 2.8, True, 0.05);
    AddPadTH('MP', 0, -5.6, 3.2, 2, 0, 1.5, 2.8, True, 0.05);
    AddPadTH('S1', 7, -2.5, 2, 2, 1, 1, 1, True, 0.05);
    AddPadTH('S2', 7, 2.5, 2, 2, 1, 1, 1, True, 0.05);
    AddTrk(-4.26, 5.8, -6, 4.06, eMechanical13, 0.1);
    AddTrk(-6.175, -5.975, -1.825, -5.975, eTopOverlay, 0.15);
    AddTrk(1.825, -5.975, 6.175, -5.975, eTopOverlay, 0.15);
    AddTrk(6.175, -5.975, 6.175, -3.725, eTopOverlay, 0.15);
    AddTrk(6.175, -1.275, 6.175, 1.275, eTopOverlay, 0.15);
    AddTrk(6.175, 3.725, 6.175, 5.975, eTopOverlay, 0.15);
    AddTrk(-6.175, 5.975, -1.825, 5.975, eTopOverlay, 0.15);
    AddTrk(1.825, 5.975, 6.175, 5.975, eTopOverlay, 0.15);
    AddTrk(-6.175, -5.975, -6.175, 5.975, eTopOverlay, 0.15);
    AddBox(-6, -5.8, 6, 5.8, eMechanical13, 0.1);
    AddArc(-8.9, 2.5, 0.075, 0.15, eTopOverlay);
    AddBox(-8.5, -6.6, 8, 6.6, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-8.5, -6.6, 8, 6.6, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-8.881, -6.981, 8.381, 6.981, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-8.5, 7.281, eTopOverlay, '.Designator', 0.635);
    AddTxt(-8.5, -7.781, eMechanical3, COMPANY, 0.508);
    AddTxt(-8.5, -8.543, eMechanical4, 'SYMBOL: SW_EC11E15244G1', 0.508);
    AddTxt(-8.5, -9.305, eMechanical4, 'COMP HEIGHT: 787 MIL', 0.508);
    AddTxt(-8.5, -10.067, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-8.5, -10.829, eMechanical5, 'MANUFACTURE: Alps Alpine', 0.508);
    AddTxt(-8.5, -11.591, eMechanical5, 'P/N: EC11E15244G1', 0.508);
    AddBody(-6, -5.8, 6, 5.8, 20);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'SW_EC11E15244G1');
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
