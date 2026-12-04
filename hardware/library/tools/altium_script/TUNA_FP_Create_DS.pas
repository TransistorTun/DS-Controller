{==============================================================================
  TUNA_FP_Create_DS.pas  -  sinh tu dong boi k2alt.py tu thu vien KiCad LabUAV_DS.pretty
  (ban goc = .kicad_mod; KHONG sua tay file nay, sua .kicad_mod roi sinh lai).
  Tao 14 footprint trong PcbLib DANG MO (focus). Footprint trung ten da co -> BO QUA.
  Cach dung: mo PcbLib (ban thu truoc), File > Run Script > TUNA_FP_Create_DS > Run.
  Sinh luc: 2026-12-01 22:22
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
  // ===== PKG_ESP32-WROOM-32E
  StartFp(Lib, 'PKG_ESP32-WROOM-32E');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'ESP32-WROOM-32E-N4 | Module ESP32-WROOM-32E 18.0x25.5mm, 38 pad + GND 39 (9 pad 0.9mm) | ESP32-WROOM-32E datasheet v2.1: Fig.10 dimensions (p40), Fig.13 recommended PCB land pattern (p43) | DFA_DEV_CLASS=conn-sm';
    CurFp.Height := MMsToCoord(3.25);
    AddPad('1', -8.75, 5.26, 1.5, 0.9, 0.05, 0);
    AddPad('2', -8.75, 3.99, 1.5, 0.9, 0.05, 0);
    AddPad('3', -8.75, 2.72, 1.5, 0.9, 0.05, 0);
    AddPad('4', -8.75, 1.45, 1.5, 0.9, 0.05, 0);
    AddPad('5', -8.75, 0.18, 1.5, 0.9, 0.05, 0);
    AddPad('6', -8.75, -1.09, 1.5, 0.9, 0.05, 0);
    AddPad('7', -8.75, -2.36, 1.5, 0.9, 0.05, 0);
    AddPad('8', -8.75, -3.63, 1.5, 0.9, 0.05, 0);
    AddPad('9', -8.75, -4.9, 1.5, 0.9, 0.05, 0);
    AddPad('10', -8.75, -6.17, 1.5, 0.9, 0.05, 0);
    AddPad('11', -8.75, -7.44, 1.5, 0.9, 0.05, 0);
    AddPad('12', -8.75, -8.71, 1.5, 0.9, 0.05, 0);
    AddPad('13', -8.75, -9.98, 1.5, 0.9, 0.05, 0);
    AddPad('14', -8.75, -11.25, 1.5, 0.9, 0.05, 0);
    AddPad('15', -5.715, -12.5, 0.9, 1.5, 0.05, 0);
    AddPad('16', -4.445, -12.5, 0.9, 1.5, 0.05, 0);
    AddPad('17', -3.175, -12.5, 0.9, 1.5, 0.05, 0);
    AddPad('18', -1.905, -12.5, 0.9, 1.5, 0.05, 0);
    AddPad('19', -0.635, -12.5, 0.9, 1.5, 0.05, 0);
    AddPad('20', 0.635, -12.5, 0.9, 1.5, 0.05, 0);
    AddPad('21', 1.905, -12.5, 0.9, 1.5, 0.05, 0);
    AddPad('22', 3.175, -12.5, 0.9, 1.5, 0.05, 0);
    AddPad('23', 4.445, -12.5, 0.9, 1.5, 0.05, 0);
    AddPad('24', 5.715, -12.5, 0.9, 1.5, 0.05, 0);
    AddPad('25', 8.75, -11.25, 1.5, 0.9, 0.05, 0);
    AddPad('26', 8.75, -9.98, 1.5, 0.9, 0.05, 0);
    AddPad('27', 8.75, -8.71, 1.5, 0.9, 0.05, 0);
    AddPad('28', 8.75, -7.44, 1.5, 0.9, 0.05, 0);
    AddPad('29', 8.75, -6.17, 1.5, 0.9, 0.05, 0);
    AddPad('30', 8.75, -4.9, 1.5, 0.9, 0.05, 0);
    AddPad('31', 8.75, -3.63, 1.5, 0.9, 0.05, 0);
    AddPad('32', 8.75, -2.36, 1.5, 0.9, 0.05, 0);
    AddPad('33', 8.75, -1.09, 1.5, 0.9, 0.05, 0);
    AddPad('34', 8.75, 0.18, 1.5, 0.9, 0.05, 0);
    AddPad('35', 8.75, 1.45, 1.5, 0.9, 0.05, 0);
    AddPad('36', 8.75, 2.72, 1.5, 0.9, 0.05, 0);
    AddPad('37', 8.75, 3.99, 1.5, 0.9, 0.05, 0);
    AddPad('38', 8.75, 5.26, 1.5, 0.9, 0.05, 0);
    AddPad('39', -2.9, -3.86, 0.9, 0.9, 0.05, 0);
    AddPad('39', -2.9, -2.46, 0.9, 0.9, 0.05, 0);
    AddPad('39', -2.9, -1.06, 0.9, 0.9, 0.05, 0);
    AddPad('39', -1.5, -3.86, 0.9, 0.9, 0.05, 0);
    AddPad('39', -1.5, -2.46, 0.9, 0.9, 0.05, 0);
    AddPad('39', -1.5, -1.06, 0.9, 0.9, 0.05, 0);
    AddPad('39', -0.1, -3.86, 0.9, 0.9, 0.05, 0);
    AddPad('39', -0.1, -2.46, 0.9, 0.9, 0.05, 0);
    AddPad('39', -0.1, -1.06, 0.9, 0.9, 0.05, 0);
    AddTrk(-6.3, 12.75, -9, 10.05, eMechanical13, 0.1);
    AddTrk(-9.175, -12.925, -6.39, -12.925, eTopOverlay, 0.15);
    AddTrk(6.39, -12.925, 9.175, -12.925, eTopOverlay, 0.15);
    AddTrk(9.175, -12.925, 9.175, -11.925, eTopOverlay, 0.15);
    AddTrk(9.175, 5.935, 9.175, 12.925, eTopOverlay, 0.15);
    AddTrk(-9.175, 12.925, 9.175, 12.925, eTopOverlay, 0.15);
    AddTrk(-9.175, -12.925, -9.175, -11.925, eTopOverlay, 0.15);
    AddTrk(-9.175, 5.935, -9.175, 12.925, eTopOverlay, 0.15);
    AddBox(-9, -12.75, 9, 12.75, eMechanical13, 0.1);
    AddArc(-9.9, 5.26, 0.075, 0.15, eTopOverlay);
    Ct := PCBServer.PCBContourFactory;
    Ct.AddPoint(MMsToCoord(-9) + OX, MMsToCoord(6.56) + OY);
    Ct.AddPoint(MMsToCoord(9) + OX, MMsToCoord(6.56) + OY);
    Ct.AddPoint(MMsToCoord(9) + OX, MMsToCoord(12.75) + OY);
    Ct.AddPoint(MMsToCoord(-9) + OX, MMsToCoord(12.75) + OY);
    AddRegion(Ct, eKeepOutLayer);
    AddBox(-9.5, -13.25, 9.5, 12.75, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-9.5, -13.25, 9.5, 12.75, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-9.881, -13.631, 9.881, 13.131, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-9.5, 13.431, eTopOverlay, '.Designator', 0.635);
    AddTxt(-9.5, -14.431, eMechanical3, COMPANY, 0.508);
    AddTxt(-9.5, -15.193, eMechanical4, 'SYMBOL: PKG_ESP32-WROOM-32E', 0.508);
    AddTxt(-9.5, -15.955, eMechanical4, 'COMP HEIGHT: 128 MIL', 0.508);
    AddTxt(-9.5, -16.717, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-9.5, -17.479, eMechanical5, 'MANUFACTURE: Espressif Systems', 0.508);
    AddTxt(-9.5, -18.241, eMechanical5, 'P/N: ESP32-WROOM-32E-N4', 0.508);
    AddBody(-9, -12.75, 9, 12.75, 3.25);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_ESP32-WROOM-32E');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_LQFP-100
  StartFp(Lib, 'PKG_LQFP-100');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'STM32F407VGT6 | LQFP-100 14x14mm, pitch 0.5mm | DS8626 Rev12: Table 93 (p173), Figure 78 recommended footprint (p174) | DFA_DEV_CLASS=qfp';
    CurFp.Height := MMsToCoord(1.6);
    AddPad('1', -7.75, 6, 1.2, 0.3, 0.05, 0);
    AddPad('2', -7.75, 5.5, 1.2, 0.3, 0.05, 0);
    AddPad('3', -7.75, 5, 1.2, 0.3, 0.05, 0);
    AddPad('4', -7.75, 4.5, 1.2, 0.3, 0.05, 0);
    AddPad('5', -7.75, 4, 1.2, 0.3, 0.05, 0);
    AddPad('6', -7.75, 3.5, 1.2, 0.3, 0.05, 0);
    AddPad('7', -7.75, 3, 1.2, 0.3, 0.05, 0);
    AddPad('8', -7.75, 2.5, 1.2, 0.3, 0.05, 0);
    AddPad('9', -7.75, 2, 1.2, 0.3, 0.05, 0);
    AddPad('10', -7.75, 1.5, 1.2, 0.3, 0.05, 0);
    AddPad('11', -7.75, 1, 1.2, 0.3, 0.05, 0);
    AddPad('12', -7.75, 0.5, 1.2, 0.3, 0.05, 0);
    AddPad('13', -7.75, 0, 1.2, 0.3, 0.05, 0);
    AddPad('14', -7.75, -0.5, 1.2, 0.3, 0.05, 0);
    AddPad('15', -7.75, -1, 1.2, 0.3, 0.05, 0);
    AddPad('16', -7.75, -1.5, 1.2, 0.3, 0.05, 0);
    AddPad('17', -7.75, -2, 1.2, 0.3, 0.05, 0);
    AddPad('18', -7.75, -2.5, 1.2, 0.3, 0.05, 0);
    AddPad('19', -7.75, -3, 1.2, 0.3, 0.05, 0);
    AddPad('20', -7.75, -3.5, 1.2, 0.3, 0.05, 0);
    AddPad('21', -7.75, -4, 1.2, 0.3, 0.05, 0);
    AddPad('22', -7.75, -4.5, 1.2, 0.3, 0.05, 0);
    AddPad('23', -7.75, -5, 1.2, 0.3, 0.05, 0);
    AddPad('24', -7.75, -5.5, 1.2, 0.3, 0.05, 0);
    AddPad('25', -7.75, -6, 1.2, 0.3, 0.05, 0);
    AddPad('26', -6, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('27', -5.5, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('28', -5, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('29', -4.5, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('30', -4, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('31', -3.5, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('32', -3, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('33', -2.5, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('34', -2, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('35', -1.5, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('36', -1, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('37', -0.5, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('38', 0, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('39', 0.5, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('40', 1, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('41', 1.5, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('42', 2, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('43', 2.5, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('44', 3, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('45', 3.5, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('46', 4, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('47', 4.5, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('48', 5, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('49', 5.5, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('50', 6, -7.75, 0.3, 1.2, 0.05, 0);
    AddPad('51', 7.75, -6, 1.2, 0.3, 0.05, 0);
    AddPad('52', 7.75, -5.5, 1.2, 0.3, 0.05, 0);
    AddPad('53', 7.75, -5, 1.2, 0.3, 0.05, 0);
    AddPad('54', 7.75, -4.5, 1.2, 0.3, 0.05, 0);
    AddPad('55', 7.75, -4, 1.2, 0.3, 0.05, 0);
    AddPad('56', 7.75, -3.5, 1.2, 0.3, 0.05, 0);
    AddPad('57', 7.75, -3, 1.2, 0.3, 0.05, 0);
    AddPad('58', 7.75, -2.5, 1.2, 0.3, 0.05, 0);
    AddPad('59', 7.75, -2, 1.2, 0.3, 0.05, 0);
    AddPad('60', 7.75, -1.5, 1.2, 0.3, 0.05, 0);
    AddPad('61', 7.75, -1, 1.2, 0.3, 0.05, 0);
    AddPad('62', 7.75, -0.5, 1.2, 0.3, 0.05, 0);
    AddPad('63', 7.75, 0, 1.2, 0.3, 0.05, 0);
    AddPad('64', 7.75, 0.5, 1.2, 0.3, 0.05, 0);
    AddPad('65', 7.75, 1, 1.2, 0.3, 0.05, 0);
    AddPad('66', 7.75, 1.5, 1.2, 0.3, 0.05, 0);
    AddPad('67', 7.75, 2, 1.2, 0.3, 0.05, 0);
    AddPad('68', 7.75, 2.5, 1.2, 0.3, 0.05, 0);
    AddPad('69', 7.75, 3, 1.2, 0.3, 0.05, 0);
    AddPad('70', 7.75, 3.5, 1.2, 0.3, 0.05, 0);
    AddPad('71', 7.75, 4, 1.2, 0.3, 0.05, 0);
    AddPad('72', 7.75, 4.5, 1.2, 0.3, 0.05, 0);
    AddPad('73', 7.75, 5, 1.2, 0.3, 0.05, 0);
    AddPad('74', 7.75, 5.5, 1.2, 0.3, 0.05, 0);
    AddPad('75', 7.75, 6, 1.2, 0.3, 0.05, 0);
    AddPad('76', 6, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('77', 5.5, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('78', 5, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('79', 4.5, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('80', 4, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('81', 3.5, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('82', 3, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('83', 2.5, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('84', 2, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('85', 1.5, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('86', 1, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('87', 0.5, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('88', 0, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('89', -0.5, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('90', -1, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('91', -1.5, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('92', -2, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('93', -2.5, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('94', -3, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('95', -3.5, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('96', -4, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('97', -4.5, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('98', -5, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('99', -5.5, 7.75, 0.3, 1.2, 0.05, 0);
    AddPad('100', -6, 7.75, 0.3, 1.2, 0.05, 0);
    AddTrk(-4.9, 7, -7, 4.9, eMechanical13, 0.1);
    AddTrk(-7.175, -7.175, -6.375, -7.175, eTopOverlay, 0.15);
    AddTrk(6.375, -7.175, 7.175, -7.175, eTopOverlay, 0.15);
    AddTrk(7.175, -7.175, 7.175, -6.375, eTopOverlay, 0.15);
    AddTrk(7.175, 6.375, 7.175, 7.175, eTopOverlay, 0.15);
    AddTrk(-7.175, 7.175, -6.375, 7.175, eTopOverlay, 0.15);
    AddTrk(6.375, 7.175, 7.175, 7.175, eTopOverlay, 0.15);
    AddTrk(-7.175, -7.175, -7.175, -6.375, eTopOverlay, 0.15);
    AddTrk(-7.175, 6.375, -7.175, 7.175, eTopOverlay, 0.15);
    AddBox(-7, -7, 7, 7, eMechanical13, 0.1);
    AddArc(-8.75, 6, 0.075, 0.15, eTopOverlay);
    AddBox(-8.35, -8.35, 8.35, 8.35, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-8.35, -8.35, 8.35, 8.35, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-8.731, -8.731, 8.731, 8.731, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-8.35, 9.031, eTopOverlay, '.Designator', 0.635);
    AddTxt(-8.35, -9.531, eMechanical3, COMPANY, 0.508);
    AddTxt(-8.35, -10.293, eMechanical4, 'SYMBOL: PKG_LQFP-100', 0.508);
    AddTxt(-8.35, -11.055, eMechanical4, 'COMP HEIGHT: 63 MIL', 0.508);
    AddTxt(-8.35, -11.817, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-8.35, -12.579, eMechanical5, 'MANUFACTURE: STMicroelectronics', 0.508);
    AddTxt(-8.35, -13.341, eMechanical5, 'P/N: STM32F407VGT6', 0.508);
    AddBody(-7, -7, 7, 7, 1.6);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_LQFP-100');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_QFN-24-3X4
  StartFp(Lib, 'PKG_QFN-24-3X4');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'SE2431L-R | QFN-24 3x4mm, pitch 0.4mm, vung dong GND lien pin 9-12,14,18,EP(25) | SE2431L datasheet 202410L: Fig.6 Board Metal (p11), Fig.8 package 3.00x4.00x0.85 (p12) | DFA_DEV_CLASS=mlf';
    CurFp.Height := MMsToCoord(0.9);
    AddPad('1', -1.2, -1.4, 0.2, 0.6, 0.05, 0);
    AddPad('2', -0.8, -1.4, 0.2, 0.6, 0.05, 0);
    AddPad('3', -0.4, -1.4, 0.2, 0.6, 0.05, 0);
    AddPad('4', 0, -1.4, 0.2, 0.6, 0.05, 0);
    AddPad('5', 0.4, -1.4, 0.2, 0.6, 0.05, 0);
    AddPad('6', 0.8, -1.4, 0.2, 0.6, 0.05, 0);
    AddPad('7', 1.2, -1.4, 0.2, 0.6, 0.05, 0);
    AddPad('8', 1.9, -0.8, 0.6, 0.2, 0.05, 0);
    AddPad('9', 1.9, -0.4, 0.6, 0.2, 0.05, 0);
    AddPad('10', 1.9, 0, 0.6, 0.2, 0.05, 0);
    AddPad('11', 1.9, 0.4, 0.6, 0.2, 0.05, 0);
    AddPad('12', 1.9, 0.8, 0.6, 0.2, 0.05, 0);
    AddPad('13', 1.2, 1.4, 0.2, 0.6, 0.05, 0);
    AddPad('14', 0.8, 1.4, 0.2, 0.6, 0.05, 0);
    AddPad('15', 0.4, 1.4, 0.2, 0.6, 0.05, 0);
    AddPad('16', 0, 1.4, 0.2, 0.6, 0.05, 0);
    AddPad('17', -0.4, 1.4, 0.2, 0.6, 0.05, 0);
    AddPad('18', -0.8, 1.4, 0.2, 0.6, 0.05, 0);
    AddPad('19', -1.2, 1.4, 0.2, 0.6, 0.05, 0);
    AddPad('20', -1.9, 0.8, 0.6, 0.2, 0.05, 0);
    AddPad('21', -1.9, 0.4, 0.6, 0.2, 0.05, 0);
    AddPad('22', -1.9, 0, 0.6, 0.2, 0.05, 0);
    AddPad('23', -1.9, -0.4, 0.6, 0.2, 0.05, 0);
    AddPad('24', -1.9, -0.8, 0.6, 0.2, 0.05, 0);
    AddPad('25', 0, 0, 2.7, 1.7, -0.85, -0.85);
    Ct := PCBServer.PCBContourFactory;
    Ct.AddPoint(MMsToCoord(-1.35) + OX, MMsToCoord(-0.85) + OY);
    Ct.AddPoint(MMsToCoord(1.35) + OX, MMsToCoord(-0.85) + OY);
    Ct.AddPoint(MMsToCoord(1.35) + OX, MMsToCoord(-0.5) + OY);
    Ct.AddPoint(MMsToCoord(2.2) + OX, MMsToCoord(-0.5) + OY);
    Ct.AddPoint(MMsToCoord(2.2) + OX, MMsToCoord(0.9) + OY);
    Ct.AddPoint(MMsToCoord(1.526) + OX, MMsToCoord(0.9) + OY);
    Ct.AddPoint(MMsToCoord(1.484) + OX, MMsToCoord(0.85) + OY);
    Ct.AddPoint(MMsToCoord(0.9) + OX, MMsToCoord(0.85) + OY);
    Ct.AddPoint(MMsToCoord(0.9) + OX, MMsToCoord(1.7) + OY);
    Ct.AddPoint(MMsToCoord(0.7) + OX, MMsToCoord(1.7) + OY);
    Ct.AddPoint(MMsToCoord(0.7) + OX, MMsToCoord(0.85) + OY);
    Ct.AddPoint(MMsToCoord(-0.7) + OX, MMsToCoord(0.85) + OY);
    Ct.AddPoint(MMsToCoord(-0.7) + OX, MMsToCoord(1.7) + OY);
    Ct.AddPoint(MMsToCoord(-0.9) + OX, MMsToCoord(1.7) + OY);
    Ct.AddPoint(MMsToCoord(-0.9) + OX, MMsToCoord(0.85) + OY);
    Ct.AddPoint(MMsToCoord(-1.35) + OX, MMsToCoord(0.85) + OY);
    AddRegion(Ct, eTopLayer);
    AddFill(-1.25, -0.75, 1.25, 0.75, eTopSolder);
    AddFill(-1.13, -0.63, -0.1, -0.1, eTopPaste);
    AddFill(-1.13, 0.1, -0.1, 0.63, eTopPaste);
    AddFill(0.1, -0.63, 1.13, -0.1, eTopPaste);
    AddFill(0.1, 0.1, 1.13, 0.63, eTopPaste);
    AddTrk(-1.55, -1.5, -2, -1.05, eMechanical13, 0.1);
    AddTrk(-2.175, -1.675, -1.525, -1.675, eTopOverlay, 0.15);
    AddTrk(1.525, -1.675, 2.175, -1.675, eTopOverlay, 0.15);
    AddTrk(2.175, -1.675, 2.175, -1.15, eTopOverlay, 0.15);
    AddTrk(-2.175, 1.675, -1.65, 1.675, eTopOverlay, 0.15);
    AddTrk(-2.175, -1.675, -2.175, -1.125, eTopOverlay, 0.15);
    AddTrk(-2.175, 1.125, -2.175, 1.675, eTopOverlay, 0.15);
    AddBox(-2, -1.5, 2, 1.5, eMechanical13, 0.1);
    AddArc(-1.2, -2.1, 0.075, 0.15, eTopOverlay);
    AddBox(-2.2, -1.7, 2.2, 1.7, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-2.2, -1.7, 2.2, 1.7, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-2.581, -2.081, 2.581, 2.081, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-2.2, 2.381, eTopOverlay, '.Designator', 0.635);
    AddTxt(-2.2, -2.881, eMechanical3, COMPANY, 0.508);
    AddTxt(-2.2, -3.643, eMechanical4, 'SYMBOL: PKG_QFN-24-3X4', 0.508);
    AddTxt(-2.2, -4.405, eMechanical4, 'COMP HEIGHT: 35 MIL', 0.508);
    AddTxt(-2.2, -5.167, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-2.2, -5.929, eMechanical5, 'MANUFACTURE: Skyworks', 0.508);
    AddTxt(-2.2, -6.691, eMechanical5, 'P/N: SE2431L-R', 0.508);
    AddBody(-2, -1.5, 2, 1.5, 0.9);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_QFN-24-3X4');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_QFN-24-4X4_STUSB4500
  StartFp(Lib, 'PKG_QFN-24-4X4_STUSB4500');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'STUSB4500QTR | QFN-24 4x4mm EP 2.7mm, pitch 0.5mm | DS12499 Rev8: Table 23 + Figure 12 recommended footprint (p32) | DFA_DEV_CLASS=mlf';
    CurFp.Height := MMsToCoord(1);
    AddPad('1', -1.9, 1.25, 0.6, 0.25, 0.05, 0);
    AddPad('2', -1.9, 0.75, 0.6, 0.25, 0.05, 0);
    AddPad('3', -1.9, 0.25, 0.6, 0.25, 0.05, 0);
    AddPad('4', -1.9, -0.25, 0.6, 0.25, 0.05, 0);
    AddPad('5', -1.9, -0.75, 0.6, 0.25, 0.05, 0);
    AddPad('6', -1.9, -1.25, 0.6, 0.25, 0.05, 0);
    AddPad('7', -1.25, -1.9, 0.25, 0.6, 0.05, 0);
    AddPad('8', -0.75, -1.9, 0.25, 0.6, 0.05, 0);
    AddPad('9', -0.25, -1.9, 0.25, 0.6, 0.05, 0);
    AddPad('10', 0.25, -1.9, 0.25, 0.6, 0.05, 0);
    AddPad('11', 0.75, -1.9, 0.25, 0.6, 0.05, 0);
    AddPad('12', 1.25, -1.9, 0.25, 0.6, 0.05, 0);
    AddPad('13', 1.9, -1.25, 0.6, 0.25, 0.05, 0);
    AddPad('14', 1.9, -0.75, 0.6, 0.25, 0.05, 0);
    AddPad('15', 1.9, -0.25, 0.6, 0.25, 0.05, 0);
    AddPad('16', 1.9, 0.25, 0.6, 0.25, 0.05, 0);
    AddPad('17', 1.9, 0.75, 0.6, 0.25, 0.05, 0);
    AddPad('18', 1.9, 1.25, 0.6, 0.25, 0.05, 0);
    AddPad('19', 1.25, 1.9, 0.25, 0.6, 0.05, 0);
    AddPad('20', 0.75, 1.9, 0.25, 0.6, 0.05, 0);
    AddPad('21', 0.25, 1.9, 0.25, 0.6, 0.05, 0);
    AddPad('22', -0.25, 1.9, 0.25, 0.6, 0.05, 0);
    AddPad('23', -0.75, 1.9, 0.25, 0.6, 0.05, 0);
    AddPad('24', -1.25, 1.9, 0.25, 0.6, 0.05, 0);
    AddPad('25', 0, 0, 2.7, 2.7, 0.05, -1.35);
    AddFill(-1.35, -1.35, -0.15, -0.15, eTopPaste);
    AddFill(-1.35, 0.15, -0.15, 1.35, eTopPaste);
    AddFill(0.15, -1.35, 1.35, -0.15, eTopPaste);
    AddFill(0.15, 0.15, 1.35, 1.35, eTopPaste);
    AddTrk(-1.4, 2, -2, 1.4, eMechanical13, 0.1);
    AddTrk(-2.175, -2.175, -1.6, -2.175, eTopOverlay, 0.15);
    AddTrk(1.6, -2.175, 2.175, -2.175, eTopOverlay, 0.15);
    AddTrk(2.175, -2.175, 2.175, -1.6, eTopOverlay, 0.15);
    AddTrk(2.175, 1.6, 2.175, 2.175, eTopOverlay, 0.15);
    AddTrk(-2.175, 2.175, -1.6, 2.175, eTopOverlay, 0.15);
    AddTrk(1.6, 2.175, 2.175, 2.175, eTopOverlay, 0.15);
    AddTrk(-2.175, -2.175, -2.175, -1.6, eTopOverlay, 0.15);
    AddTrk(-2.175, 1.6, -2.175, 2.175, eTopOverlay, 0.15);
    AddBox(-2, -2, 2, 2, eMechanical13, 0.1);
    AddArc(-2.6, 1.25, 0.075, 0.15, eTopOverlay);
    AddBox(-2.2, -2.2, 2.2, 2.2, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-2.2, -2.2, 2.2, 2.2, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-2.581, -2.581, 2.581, 2.581, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-2.2, 2.881, eTopOverlay, '.Designator', 0.635);
    AddTxt(-2.2, -3.381, eMechanical3, COMPANY, 0.508);
    AddTxt(-2.2, -4.143, eMechanical4, 'SYMBOL: PKG_QFN-24-4X4_STUSB4500', 0.508);
    AddTxt(-2.2, -4.905, eMechanical4, 'COMP HEIGHT: 39 MIL', 0.508);
    AddTxt(-2.2, -5.667, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-2.2, -6.429, eMechanical5, 'MANUFACTURE: STMicroelectronics', 0.508);
    AddTxt(-2.2, -7.191, eMechanical5, 'P/N: STUSB4500QTR', 0.508);
    AddBody(-2, -2, 2, 2, 1);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_QFN-24-4X4_STUSB4500');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_QFN-24-4X4_SX1281
  StartFp(Lib, 'PKG_QFN-24-4X4_SX1281');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'SX1281IMLTRT | QFN-24 4x4mm EP 2.7mm, pitch 0.5mm (EP = pin 0 datasheet -> 25) | SX1280/81 DS Rev3.2: Fig.17-2 package (p152), Fig.17-3 land pattern C4.00 G3.20 X0.30 Y0.80 Z4.80 H=K2.70 (p153) | DFA_DEV_CLASS=mlf';
    CurFp.Height := MMsToCoord(1);
    AddPad('1', -2, 1.25, 0.8, 0.3, 0.05, 0);
    AddPad('2', -2, 0.75, 0.8, 0.3, 0.05, 0);
    AddPad('3', -2, 0.25, 0.8, 0.3, 0.05, 0);
    AddPad('4', -2, -0.25, 0.8, 0.3, 0.05, 0);
    AddPad('5', -2, -0.75, 0.8, 0.3, 0.05, 0);
    AddPad('6', -2, -1.25, 0.8, 0.3, 0.05, 0);
    AddPad('7', -1.25, -2, 0.3, 0.8, 0.05, 0);
    AddPad('8', -0.75, -2, 0.3, 0.8, 0.05, 0);
    AddPad('9', -0.25, -2, 0.3, 0.8, 0.05, 0);
    AddPad('10', 0.25, -2, 0.3, 0.8, 0.05, 0);
    AddPad('11', 0.75, -2, 0.3, 0.8, 0.05, 0);
    AddPad('12', 1.25, -2, 0.3, 0.8, 0.05, 0);
    AddPad('13', 2, -1.25, 0.8, 0.3, 0.05, 0);
    AddPad('14', 2, -0.75, 0.8, 0.3, 0.05, 0);
    AddPad('15', 2, -0.25, 0.8, 0.3, 0.05, 0);
    AddPad('16', 2, 0.25, 0.8, 0.3, 0.05, 0);
    AddPad('17', 2, 0.75, 0.8, 0.3, 0.05, 0);
    AddPad('18', 2, 1.25, 0.8, 0.3, 0.05, 0);
    AddPad('19', 1.25, 2, 0.3, 0.8, 0.05, 0);
    AddPad('20', 0.75, 2, 0.3, 0.8, 0.05, 0);
    AddPad('21', 0.25, 2, 0.3, 0.8, 0.05, 0);
    AddPad('22', -0.25, 2, 0.3, 0.8, 0.05, 0);
    AddPad('23', -0.75, 2, 0.3, 0.8, 0.05, 0);
    AddPad('24', -1.25, 2, 0.3, 0.8, 0.05, 0);
    AddPad('25', 0, 0, 2.7, 2.7, 0.05, -1.35);
    AddFill(-1.35, -1.35, -0.15, -0.15, eTopPaste);
    AddFill(-1.35, 0.15, -0.15, 1.35, eTopPaste);
    AddFill(0.15, -1.35, 1.35, -0.15, eTopPaste);
    AddFill(0.15, 0.15, 1.35, 1.35, eTopPaste);
    AddTrk(-1.4, 2, -2, 1.4, eMechanical13, 0.1);
    AddTrk(-2.175, -2.175, -1.625, -2.175, eTopOverlay, 0.15);
    AddTrk(1.625, -2.175, 2.175, -2.175, eTopOverlay, 0.15);
    AddTrk(2.175, -2.175, 2.175, -1.625, eTopOverlay, 0.15);
    AddTrk(2.175, 1.625, 2.175, 2.175, eTopOverlay, 0.15);
    AddTrk(-2.175, 2.175, -1.625, 2.175, eTopOverlay, 0.15);
    AddTrk(1.625, 2.175, 2.175, 2.175, eTopOverlay, 0.15);
    AddTrk(-2.175, -2.175, -2.175, -1.625, eTopOverlay, 0.15);
    AddTrk(-2.175, 1.625, -2.175, 2.175, eTopOverlay, 0.15);
    AddBox(-2, -2, 2, 2, eMechanical13, 0.1);
    AddArc(-2.8, 1.25, 0.075, 0.15, eTopOverlay);
    AddBox(-2.4, -2.4, 2.4, 2.4, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-2.4, -2.4, 2.4, 2.4, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-2.781, -2.781, 2.781, 2.781, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-2.4, 3.081, eTopOverlay, '.Designator', 0.635);
    AddTxt(-2.4, -3.581, eMechanical3, COMPANY, 0.508);
    AddTxt(-2.4, -4.343, eMechanical4, 'SYMBOL: PKG_QFN-24-4X4_SX1281', 0.508);
    AddTxt(-2.4, -5.105, eMechanical4, 'COMP HEIGHT: 39 MIL', 0.508);
    AddTxt(-2.4, -5.867, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-2.4, -6.629, eMechanical5, 'MANUFACTURE: Semtech', 0.508);
    AddTxt(-2.4, -7.391, eMechanical5, 'P/N: SX1281IMLTRT', 0.508);
    AddBody(-2, -2, 2, 2, 1);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_QFN-24-4X4_SX1281');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_QFN-32-5X5_ESP8285
  StartFp(Lib, 'PKG_QFN-32-5X5_ESP8285');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'ESP8285H16 | QFN-32 5x5mm EP 3.7mm, pitch 0.5mm | ESP8285 datasheet 2025.11 Fig.6-1 (p21): D=E 5.00, D2=E2 3.70, b 0.25, L 0.40, e 0.50 | DFA_DEV_CLASS=mlf';
    CurFp.Height := MMsToCoord(0.9);
    AddPad('1', -2.5, 1.75, 0.9, 0.25, 0.05, 0);
    AddPad('2', -2.5, 1.25, 0.9, 0.25, 0.05, 0);
    AddPad('3', -2.5, 0.75, 0.9, 0.25, 0.05, 0);
    AddPad('4', -2.5, 0.25, 0.9, 0.25, 0.05, 0);
    AddPad('5', -2.5, -0.25, 0.9, 0.25, 0.05, 0);
    AddPad('6', -2.5, -0.75, 0.9, 0.25, 0.05, 0);
    AddPad('7', -2.5, -1.25, 0.9, 0.25, 0.05, 0);
    AddPad('8', -2.5, -1.75, 0.9, 0.25, 0.05, 0);
    AddPad('9', -1.75, -2.5, 0.25, 0.9, 0.05, 0);
    AddPad('10', -1.25, -2.5, 0.25, 0.9, 0.05, 0);
    AddPad('11', -0.75, -2.5, 0.25, 0.9, 0.05, 0);
    AddPad('12', -0.25, -2.5, 0.25, 0.9, 0.05, 0);
    AddPad('13', 0.25, -2.5, 0.25, 0.9, 0.05, 0);
    AddPad('14', 0.75, -2.5, 0.25, 0.9, 0.05, 0);
    AddPad('15', 1.25, -2.5, 0.25, 0.9, 0.05, 0);
    AddPad('16', 1.75, -2.5, 0.25, 0.9, 0.05, 0);
    AddPad('17', 2.5, -1.75, 0.9, 0.25, 0.05, 0);
    AddPad('18', 2.5, -1.25, 0.9, 0.25, 0.05, 0);
    AddPad('19', 2.5, -0.75, 0.9, 0.25, 0.05, 0);
    AddPad('20', 2.5, -0.25, 0.9, 0.25, 0.05, 0);
    AddPad('21', 2.5, 0.25, 0.9, 0.25, 0.05, 0);
    AddPad('22', 2.5, 0.75, 0.9, 0.25, 0.05, 0);
    AddPad('23', 2.5, 1.25, 0.9, 0.25, 0.05, 0);
    AddPad('24', 2.5, 1.75, 0.9, 0.25, 0.05, 0);
    AddPad('25', 1.75, 2.5, 0.25, 0.9, 0.05, 0);
    AddPad('26', 1.25, 2.5, 0.25, 0.9, 0.05, 0);
    AddPad('27', 0.75, 2.5, 0.25, 0.9, 0.05, 0);
    AddPad('28', 0.25, 2.5, 0.25, 0.9, 0.05, 0);
    AddPad('29', -0.25, 2.5, 0.25, 0.9, 0.05, 0);
    AddPad('30', -0.75, 2.5, 0.25, 0.9, 0.05, 0);
    AddPad('31', -1.25, 2.5, 0.25, 0.9, 0.05, 0);
    AddPad('32', -1.75, 2.5, 0.25, 0.9, 0.05, 0);
    AddPad('33', 0, 0, 3.7, 3.7, 0.05, -1.85);
    AddFill(-1.85, -1.85, -0.15, -0.15, eTopPaste);
    AddFill(-1.85, 0.15, -0.15, 1.85, eTopPaste);
    AddFill(0.15, -1.85, 1.85, -0.15, eTopPaste);
    AddFill(0.15, 0.15, 1.85, 1.85, eTopPaste);
    AddTrk(-1.75, 2.5, -2.5, 1.75, eMechanical13, 0.1);
    AddTrk(-2.675, -2.675, -2.1, -2.675, eTopOverlay, 0.15);
    AddTrk(2.1, -2.675, 2.675, -2.675, eTopOverlay, 0.15);
    AddTrk(2.675, -2.675, 2.675, -2.1, eTopOverlay, 0.15);
    AddTrk(2.675, 2.1, 2.675, 2.675, eTopOverlay, 0.15);
    AddTrk(-2.675, 2.675, -2.1, 2.675, eTopOverlay, 0.15);
    AddTrk(2.1, 2.675, 2.675, 2.675, eTopOverlay, 0.15);
    AddTrk(-2.675, -2.675, -2.675, -2.1, eTopOverlay, 0.15);
    AddTrk(-2.675, 2.1, -2.675, 2.675, eTopOverlay, 0.15);
    AddBox(-2.5, -2.5, 2.5, 2.5, eMechanical13, 0.1);
    AddArc(-3.35, 1.75, 0.075, 0.15, eTopOverlay);
    AddBox(-2.95, -2.95, 2.95, 2.95, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-2.95, -2.95, 2.95, 2.95, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-3.331, -3.331, 3.331, 3.331, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-2.95, 3.631, eTopOverlay, '.Designator', 0.635);
    AddTxt(-2.95, -4.131, eMechanical3, COMPANY, 0.508);
    AddTxt(-2.95, -4.893, eMechanical4, 'SYMBOL: PKG_QFN-32-5X5_ESP8285', 0.508);
    AddTxt(-2.95, -5.655, eMechanical4, 'COMP HEIGHT: 35 MIL', 0.508);
    AddTxt(-2.95, -6.417, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-2.95, -7.179, eMechanical5, 'MANUFACTURE: Espressif Systems', 0.508);
    AddTxt(-2.95, -7.941, eMechanical5, 'P/N: ESP8285H16', 0.508);
    AddBody(-2.5, -2.5, 2.5, 2.5, 0.9);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_QFN-32-5X5_ESP8285');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_SOT-23-6_FM7021DB
  StartFp(Lib, 'PKG_SOT-23-6_FM7021DB');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'FM7021DB | SOT-23-6, pitch 0.95mm | FM7021DB v1.2 p5 (kich thuoc goi); land pattern: TI DBV0006A example board layout (cung goi JEDEC MO-178) | DFA_DEV_CLASS=sot';
    CurFp.Height := MMsToCoord(1.24);
    AddPad('1', -1.3, 0.95, 1.1, 0.6, 0.05, 0);
    AddPad('2', -1.3, 0, 1.1, 0.6, 0.05, 0);
    AddPad('3', -1.3, -0.95, 1.1, 0.6, 0.05, 0);
    AddPad('4', 1.3, -0.95, 1.1, 0.6, 0.05, 0);
    AddPad('5', 1.3, 0, 1.1, 0.6, 0.05, 0);
    AddPad('6', 1.3, 0.95, 1.1, 0.6, 0.05, 0);
    AddTrk(-0.56, 1.45, -0.8, 1.21, eMechanical13, 0.1);
    AddTrk(-0.975, -1.625, 0.975, -1.625, eTopOverlay, 0.15);
    AddTrk(-0.975, 1.625, 0.975, 1.625, eTopOverlay, 0.15);
    AddBox(-0.8, -1.45, 0.8, 1.45, eMechanical13, 0.1);
    AddArc(-2.25, 0.95, 0.075, 0.15, eTopOverlay);
    AddBox(-1.85, -1.45, 1.85, 1.45, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-1.85, -1.45, 1.85, 1.45, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-2.231, -1.831, 2.231, 1.831, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-1.85, 2.131, eTopOverlay, '.Designator', 0.635);
    AddTxt(-1.85, -2.631, eMechanical3, COMPANY, 0.508);
    AddTxt(-1.85, -3.393, eMechanical4, 'SYMBOL: PKG_SOT-23-6_FM7021DB', 0.508);
    AddTxt(-1.85, -4.155, eMechanical4, 'COMP HEIGHT: 49 MIL', 0.508);
    AddTxt(-1.85, -4.917, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-1.85, -5.679, eMechanical5, 'MANUFACTURE: Fuman', 0.508);
    AddTxt(-1.85, -6.441, eMechanical5, 'P/N: FM7021DB', 0.508);
    AddBody(-0.8, -1.45, 0.8, 1.45, 1.24);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_SOT-23-6_FM7021DB');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_SOT-583
  StartFp(Lib, 'PKG_SOT-583');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'TPS62933DRLR | SOT-583 (DRL0008A) 8 chan, pitch 0.5mm | TPS62933 datasheet: DRL0008A package outline + example board layout (p48-49) | DFA_DEV_CLASS=sot';
    CurFp.Height := MMsToCoord(0.6);
    AddPad('1', -0.74, 0.75, 0.67, 0.3, 0.05, 0);
    AddPad('2', -0.74, 0.25, 0.67, 0.3, 0.05, 0);
    AddPad('3', -0.74, -0.25, 0.67, 0.3, 0.05, 0);
    AddPad('4', -0.74, -0.75, 0.67, 0.3, 0.05, 0);
    AddPad('5', 0.74, -0.75, 0.67, 0.3, 0.05, 0);
    AddPad('6', 0.74, -0.25, 0.67, 0.3, 0.05, 0);
    AddPad('7', 0.74, 0.25, 0.67, 0.3, 0.05, 0);
    AddPad('8', 0.74, 0.75, 0.67, 0.3, 0.05, 0);
    AddTrk(-0.42, 1.05, -0.6, 0.87, eMechanical13, 0.1);
    AddTrk(-0.775, -1.225, 0.775, -1.225, eTopOverlay, 0.15);
    AddTrk(-0.775, 1.225, 0.775, 1.225, eTopOverlay, 0.15);
    AddBox(-0.6, -1.05, 0.6, 1.05, eMechanical13, 0.1);
    AddArc(-1.475, 0.75, 0.075, 0.15, eTopOverlay);
    AddBox(-1.075, -1.05, 1.075, 1.05, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-1.075, -1.05, 1.075, 1.05, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-1.456, -1.431, 1.456, 1.431, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-1.075, 1.731, eTopOverlay, '.Designator', 0.635);
    AddTxt(-1.075, -2.231, eMechanical3, COMPANY, 0.508);
    AddTxt(-1.075, -2.993, eMechanical4, 'SYMBOL: PKG_SOT-583', 0.508);
    AddTxt(-1.075, -3.755, eMechanical4, 'COMP HEIGHT: 24 MIL', 0.508);
    AddTxt(-1.075, -4.517, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-1.075, -5.279, eMechanical5, 'MANUFACTURE: Texas Instruments', 0.508);
    AddTxt(-1.075, -6.041, eMechanical5, 'P/N: TPS62933DRLR', 0.508);
    AddBody(-0.6, -1.05, 0.6, 1.05, 0.6);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_SOT-583');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_TSSOP-8_8205A
  StartFp(Lib, 'PKG_TSSOP-8_8205A');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := '8205A | TSSOP-8 4.4x3.0mm, pitch 0.65mm | 8205A Techpublic p6 (kich thuoc goi); land pattern: TI PW0008A example board layout | DFA_DEV_CLASS=sop';
    CurFp.Height := MMsToCoord(1.1);
    AddPad('1', -2.9, 0.975, 1.5, 0.45, 0.05, 0);
    AddPad('2', -2.9, 0.325, 1.5, 0.45, 0.05, 0);
    AddPad('3', -2.9, -0.325, 1.5, 0.45, 0.05, 0);
    AddPad('4', -2.9, -0.975, 1.5, 0.45, 0.05, 0);
    AddPad('5', 2.9, -0.975, 1.5, 0.45, 0.05, 0);
    AddPad('6', 2.9, -0.325, 1.5, 0.45, 0.05, 0);
    AddPad('7', 2.9, 0.325, 1.5, 0.45, 0.05, 0);
    AddPad('8', 2.9, 0.975, 1.5, 0.45, 0.05, 0);
    AddTrk(-1.75, 1.5, -2.2, 1.05, eMechanical13, 0.1);
    AddTrk(-2.375, -1.675, 2.375, -1.675, eTopOverlay, 0.15);
    AddTrk(2.375, -1.675, 2.375, -1.425, eTopOverlay, 0.15);
    AddTrk(2.375, 1.425, 2.375, 1.675, eTopOverlay, 0.15);
    AddTrk(-2.375, 1.675, 2.375, 1.675, eTopOverlay, 0.15);
    AddTrk(-2.375, -1.675, -2.375, -1.425, eTopOverlay, 0.15);
    AddTrk(-2.375, 1.425, -2.375, 1.675, eTopOverlay, 0.15);
    AddBox(-2.2, -1.5, 2.2, 1.5, eMechanical13, 0.1);
    AddArc(-4.05, 0.975, 0.075, 0.15, eTopOverlay);
    AddBox(-3.65, -1.5, 3.65, 1.5, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-3.65, -1.5, 3.65, 1.5, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-4.031, -1.881, 4.031, 1.881, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-3.65, 2.181, eTopOverlay, '.Designator', 0.635);
    AddTxt(-3.65, -2.681, eMechanical3, COMPANY, 0.508);
    AddTxt(-3.65, -3.443, eMechanical4, 'SYMBOL: PKG_TSSOP-8_8205A', 0.508);
    AddTxt(-3.65, -4.205, eMechanical4, 'COMP HEIGHT: 43 MIL', 0.508);
    AddTxt(-3.65, -4.967, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-3.65, -5.729, eMechanical5, 'MANUFACTURE: TECH PUBLIC', 0.508);
    AddTxt(-3.65, -6.491, eMechanical5, 'P/N: 8205A', 0.508);
    AddBody(-2.2, -1.5, 2.2, 1.5, 1.1);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_TSSOP-8_8205A');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_VQFN-10-2X2_TPS25947
  StartFp(Lib, 'PKG_VQFN-10-2X2_TPS25947');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'TPS259470ARPWR | VQFN-HR-10 (RPW0010A) 2x2mm, IN/OUT pad dài, 4 pad góc chữ L | TPS25947 SLVSFC9C: RPW0010A outline (p72), example board layout (p73), stencil (p74) | DFA_DEV_CLASS=mlf';
    CurFp.Height := MMsToCoord(1);
    AddPad('1', -0.9, 0.7, 0.6, 0.3, 0.05, -0.15);
    Ct := PCBServer.PCBContourFactory;
    Ct.AddPoint(MMsToCoord(-0.85) + OX, MMsToCoord(0.85) + OY);
    Ct.AddPoint(MMsToCoord(-0.6) + OX, MMsToCoord(0.85) + OY);
    Ct.AddPoint(MMsToCoord(-0.6) + OX, MMsToCoord(1.2) + OY);
    Ct.AddPoint(MMsToCoord(-0.85) + OX, MMsToCoord(1.2) + OY);
    AddRegion(Ct, eTopLayer);
    AddFill(-0.9, 0.8, -0.55, 1.25, eTopSolder);
    AddPad('2', -0.9, 0.225, 0.6, 0.25, 0.05, 0);
    AddPad('3', -0.9, -0.225, 0.6, 0.25, 0.05, 0);
    AddPad('4', -0.9, -0.7, 0.6, 0.3, 0.05, -0.15);
    Ct := PCBServer.PCBContourFactory;
    Ct.AddPoint(MMsToCoord(-0.85) + OX, MMsToCoord(-1.2) + OY);
    Ct.AddPoint(MMsToCoord(-0.6) + OX, MMsToCoord(-1.2) + OY);
    Ct.AddPoint(MMsToCoord(-0.6) + OX, MMsToCoord(-0.85) + OY);
    Ct.AddPoint(MMsToCoord(-0.85) + OX, MMsToCoord(-0.85) + OY);
    AddRegion(Ct, eTopLayer);
    AddFill(-0.9, -1.25, -0.55, -0.8, eTopSolder);
    AddPad('5', -0.25, 0, 0.3, 2.4, 0.05, -0.15);
    AddPad('6', 0.25, 0, 0.3, 2.4, 0.05, -0.15);
    AddPad('7', 0.9, -0.7, 0.6, 0.3, 0.05, -0.15);
    Ct := PCBServer.PCBContourFactory;
    Ct.AddPoint(MMsToCoord(0.6) + OX, MMsToCoord(-1.2) + OY);
    Ct.AddPoint(MMsToCoord(0.85) + OX, MMsToCoord(-1.2) + OY);
    Ct.AddPoint(MMsToCoord(0.85) + OX, MMsToCoord(-0.85) + OY);
    Ct.AddPoint(MMsToCoord(0.6) + OX, MMsToCoord(-0.85) + OY);
    AddRegion(Ct, eTopLayer);
    AddFill(0.55, -1.25, 0.9, -0.8, eTopSolder);
    AddPad('8', 0.9, -0.225, 0.6, 0.25, 0.05, 0);
    AddPad('9', 0.9, 0.225, 0.6, 0.25, 0.05, 0);
    AddPad('10', 0.9, 0.7, 0.6, 0.3, 0.05, -0.15);
    Ct := PCBServer.PCBContourFactory;
    Ct.AddPoint(MMsToCoord(0.6) + OX, MMsToCoord(0.85) + OY);
    Ct.AddPoint(MMsToCoord(0.85) + OX, MMsToCoord(0.85) + OY);
    Ct.AddPoint(MMsToCoord(0.85) + OX, MMsToCoord(1.2) + OY);
    Ct.AddPoint(MMsToCoord(0.6) + OX, MMsToCoord(1.2) + OY);
    AddRegion(Ct, eTopLayer);
    AddFill(0.55, 0.8, 0.9, 1.25, eTopSolder);
    AddFill(-1.2, -0.825, -0.6, -0.55, eTopPaste);
    AddFill(-0.825, -1.16, -0.6, -0.825, eTopPaste);
    AddFill(-0.39, -1.16, -0.11, -0.1, eTopPaste);
    AddFill(-1.2, 0.55, -0.6, 0.825, eTopPaste);
    AddFill(-0.825, 0.825, -0.6, 1.16, eTopPaste);
    AddFill(-0.39, 0.1, -0.11, 1.16, eTopPaste);
    AddFill(0.6, -0.825, 1.2, -0.55, eTopPaste);
    AddFill(0.6, -1.16, 0.825, -0.825, eTopPaste);
    AddFill(0.11, -1.16, 0.39, -0.1, eTopPaste);
    AddFill(0.6, 0.55, 1.2, 0.825, eTopPaste);
    AddFill(0.6, 0.825, 0.825, 1.16, eTopPaste);
    AddFill(0.11, 0.1, 0.39, 1.16, eTopPaste);
    AddTrk(-0.7, 1, -1, 0.7, eMechanical13, 0.1);
    AddBox(-1, -1, 1, 1, eMechanical13, 0.1);
    AddArc(-1.6, 0.7, 0.075, 0.15, eTopOverlay);
    AddBox(-1.2, -1.2, 1.2, 1.2, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-1.2, -1.2, 1.2, 1.2, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-1.581, -1.581, 1.581, 1.581, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-1.2, 1.881, eTopOverlay, '.Designator', 0.635);
    AddTxt(-1.2, -2.381, eMechanical3, COMPANY, 0.508);
    AddTxt(-1.2, -3.143, eMechanical4, 'SYMBOL: PKG_VQFN-10-2X2_TPS25947', 0.508);
    AddTxt(-1.2, -3.905, eMechanical4, 'COMP HEIGHT: 39 MIL', 0.508);
    AddTxt(-1.2, -4.667, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-1.2, -5.429, eMechanical5, 'MANUFACTURE: Texas Instruments', 0.508);
    AddTxt(-1.2, -6.191, eMechanical5, 'P/N: TPS259470ARPWR', 0.508);
    AddBody(-1, -1, 1, 1, 1);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_VQFN-10-2X2_TPS25947');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_VQFN-29-4X4
  StartFp(Lib, 'PKG_VQFN-29-4X4');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'BQ25792RQMR | VQFN-HR-29 (RQM0029A) 4x4mm, pitch 0.4mm, 4 pad góc chữ L | BQ25792 ZHCSMD3C (Rev C): RQM0029A package outline (p142), example board layout (p143), stencil 1:1 (p144) | DFA_DEV_CLASS=mlf';
    CurFp.Height := MMsToCoord(1);
    AddPad('1', -1.725, 1.6, 0.95, 0.2, 0.05, 0);
    Ct := PCBServer.PCBContourFactory;
    Ct.AddPoint(MMsToCoord(-1.45) + OX, MMsToCoord(1.5) + OY);
    Ct.AddPoint(MMsToCoord(-1.25) + OX, MMsToCoord(1.5) + OY);
    Ct.AddPoint(MMsToCoord(-1.25) + OX, MMsToCoord(2.2) + OY);
    Ct.AddPoint(MMsToCoord(-1.45) + OX, MMsToCoord(2.2) + OY);
    AddRegion(Ct, eTopLayer);
    AddFill(-1.5, 1.45, -1.2, 2.25, eTopSolder);
    AddFill(-1.45, 1.5, -1.25, 2.2, eTopPaste);
    AddPad('2', -1.9, 1.2, 0.6, 0.2, 0.05, 0);
    AddPad('3', -1.9, 0.8, 0.6, 0.2, 0.05, 0);
    AddPad('4', -1.9, 0.4, 0.6, 0.2, 0.05, 0);
    AddPad('5', -1.9, 0, 0.6, 0.2, 0.05, 0);
    AddPad('6', -1.9, -0.4, 0.6, 0.2, 0.05, 0);
    AddPad('7', -1.9, -0.8, 0.6, 0.2, 0.05, 0);
    AddPad('8', -1.9, -1.2, 0.6, 0.2, 0.05, 0);
    AddPad('9', -1.75, -1.6, 0.9, 0.2, 0.05, 0);
    Ct := PCBServer.PCBContourFactory;
    Ct.AddPoint(MMsToCoord(-1.5) + OX, MMsToCoord(-2.2) + OY);
    Ct.AddPoint(MMsToCoord(-1.3) + OX, MMsToCoord(-2.2) + OY);
    Ct.AddPoint(MMsToCoord(-1.3) + OX, MMsToCoord(-1.5) + OY);
    Ct.AddPoint(MMsToCoord(-1.5) + OX, MMsToCoord(-1.5) + OY);
    AddRegion(Ct, eTopLayer);
    AddFill(-1.55, -2.25, -1.25, -1.45, eTopSolder);
    AddFill(-1.5, -2.2, -1.3, -1.5, eTopPaste);
    AddPad('10', -1, -1.9, 0.2, 0.6, 0.05, 0);
    AddPad('11', -0.6, -1.9, 0.2, 0.6, 0.05, 0);
    AddPad('12', -0.2, -1.9, 0.2, 0.6, 0.05, 0);
    AddPad('13', 0.2, -1.9, 0.2, 0.6, 0.05, 0);
    AddPad('14', 0.6, -1.9, 0.2, 0.6, 0.05, 0);
    AddPad('15', 1, -1.9, 0.2, 0.6, 0.05, 0);
    AddPad('16', 1.75, -1.6, 0.9, 0.2, 0.05, 0);
    Ct := PCBServer.PCBContourFactory;
    Ct.AddPoint(MMsToCoord(1.3) + OX, MMsToCoord(-2.2) + OY);
    Ct.AddPoint(MMsToCoord(1.5) + OX, MMsToCoord(-2.2) + OY);
    Ct.AddPoint(MMsToCoord(1.5) + OX, MMsToCoord(-1.5) + OY);
    Ct.AddPoint(MMsToCoord(1.3) + OX, MMsToCoord(-1.5) + OY);
    AddRegion(Ct, eTopLayer);
    AddFill(1.25, -2.25, 1.55, -1.45, eTopSolder);
    AddFill(1.3, -2.2, 1.5, -1.5, eTopPaste);
    AddPad('17', 1.85, -1.2, 0.7, 0.2, 0.05, 0);
    AddPad('18', 1.875, -0.8, 0.65, 0.2, 0.05, 0);
    AddPad('19', 1.8625, -0.4, 0.675, 0.2, 0.05, 0);
    AddPad('20', 1.9, 0, 0.6, 0.2, 0.05, 0);
    AddPad('21', 1.9, 0.4, 0.6, 0.2, 0.05, 0);
    AddPad('22', 1.9, 0.8, 0.6, 0.2, 0.05, 0);
    AddPad('23', 1.9, 1.2, 0.6, 0.2, 0.05, 0);
    AddPad('24', 1.725, 1.6, 0.95, 0.2, 0.05, 0);
    Ct := PCBServer.PCBContourFactory;
    Ct.AddPoint(MMsToCoord(1.25) + OX, MMsToCoord(1.5) + OY);
    Ct.AddPoint(MMsToCoord(1.45) + OX, MMsToCoord(1.5) + OY);
    Ct.AddPoint(MMsToCoord(1.45) + OX, MMsToCoord(2.2) + OY);
    Ct.AddPoint(MMsToCoord(1.25) + OX, MMsToCoord(2.2) + OY);
    AddRegion(Ct, eTopLayer);
    AddFill(1.2, 1.45, 1.5, 2.25, eTopSolder);
    AddFill(1.25, 1.5, 1.45, 2.2, eTopPaste);
    AddPad('25', 0.9, 1.7, 0.2, 1, 0.05, 0);
    AddPad('26', 0.45, 1.7, 0.2, 1, 0.05, 0);
    AddPad('27', 0, 1.7, 0.2, 1, 0.05, 0);
    AddPad('28', -0.45, 1.7, 0.2, 1, 0.05, 0);
    AddPad('29', -0.9, 1.725, 0.2, 0.95, 0.05, 0);
    AddTrk(-1.4, 2, -2, 1.4, eMechanical13, 0.1);
    AddTrk(-2.175, -2.175, -1.725, -2.175, eTopOverlay, 0.15);
    AddTrk(1.725, -2.175, 2.175, -2.175, eTopOverlay, 0.15);
    AddTrk(2.175, -2.175, 2.175, -1.925, eTopOverlay, 0.15);
    AddTrk(2.175, 1.925, 2.175, 2.175, eTopOverlay, 0.15);
    AddTrk(-2.175, 2.175, -1.675, 2.175, eTopOverlay, 0.15);
    AddTrk(1.675, 2.175, 2.175, 2.175, eTopOverlay, 0.15);
    AddTrk(-2.175, -2.175, -2.175, -1.925, eTopOverlay, 0.15);
    AddTrk(-2.175, 1.925, -2.175, 2.175, eTopOverlay, 0.15);
    AddBox(-2, -2, 2, 2, eMechanical13, 0.1);
    AddArc(-2.6, 1.6, 0.075, 0.15, eTopOverlay);
    AddBox(-2.2, -2.2, 2.2, 2.2, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-2.2, -2.2, 2.2, 2.2, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-2.581, -2.581, 2.581, 2.581, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-2.2, 2.881, eTopOverlay, '.Designator', 0.635);
    AddTxt(-2.2, -3.381, eMechanical3, COMPANY, 0.508);
    AddTxt(-2.2, -4.143, eMechanical4, 'SYMBOL: PKG_VQFN-29-4X4', 0.508);
    AddTxt(-2.2, -4.905, eMechanical4, 'COMP HEIGHT: 39 MIL', 0.508);
    AddTxt(-2.2, -5.667, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-2.2, -6.429, eMechanical5, 'MANUFACTURE: Texas Instruments', 0.508);
    AddTxt(-2.2, -7.191, eMechanical5, 'P/N: BQ25792RQMR', 0.508);
    AddBody(-2, -2, 2, 2, 1);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_VQFN-29-4X4');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_VSON-8-3X3
  StartFp(Lib, 'PKG_VSON-8-3X3');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'BQ29209DRBR | VSON-8 3x3mm (DRB) + thermal pad, pitch 0.65mm | BQ29209 datasheet: DRB0008B package outline + example board layout (p21-22) | DFA_DEV_CLASS=mlf';
    CurFp.Height := MMsToCoord(1);
    AddPad('1', -1.4, 0.975, 0.6, 0.3, 0.05, 0);
    AddPad('2', -1.4, 0.325, 0.6, 0.3, 0.05, 0);
    AddPad('3', -1.4, -0.325, 0.6, 0.3, 0.05, 0);
    AddPad('4', -1.4, -0.975, 0.6, 0.3, 0.05, 0);
    AddPad('5', 1.4, -0.975, 0.6, 0.3, 0.05, 0);
    AddPad('6', 1.4, -0.325, 0.6, 0.3, 0.05, 0);
    AddPad('7', 1.4, 0.325, 0.6, 0.3, 0.05, 0);
    AddPad('8', 1.4, 0.975, 0.6, 0.3, 0.05, 0);
    AddPad('9', 0, 0, 1.65, 2.4, 0.05, -0.825);
    AddFill(-0.735, 0.1, 0.735, 1.16, eTopPaste);
    AddFill(-0.735, -1.16, 0.735, -0.1, eTopPaste);
    AddTrk(-1.05, 1.5, -1.5, 1.05, eMechanical13, 0.1);
    AddTrk(-1.675, -1.675, 1.675, -1.675, eTopOverlay, 0.15);
    AddTrk(1.675, -1.675, 1.675, -1.35, eTopOverlay, 0.15);
    AddTrk(1.675, 1.35, 1.675, 1.675, eTopOverlay, 0.15);
    AddTrk(-1.675, 1.675, 1.675, 1.675, eTopOverlay, 0.15);
    AddTrk(-1.675, -1.675, -1.675, -1.35, eTopOverlay, 0.15);
    AddTrk(-1.675, 1.35, -1.675, 1.675, eTopOverlay, 0.15);
    AddBox(-1.5, -1.5, 1.5, 1.5, eMechanical13, 0.1);
    AddArc(-2.1, 0.975, 0.075, 0.15, eTopOverlay);
    AddBox(-1.7, -1.5, 1.7, 1.5, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-1.7, -1.5, 1.7, 1.5, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-2.081, -1.881, 2.081, 1.881, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-1.7, 2.181, eTopOverlay, '.Designator', 0.635);
    AddTxt(-1.7, -2.681, eMechanical3, COMPANY, 0.508);
    AddTxt(-1.7, -3.443, eMechanical4, 'SYMBOL: PKG_VSON-8-3X3', 0.508);
    AddTxt(-1.7, -4.205, eMechanical4, 'COMP HEIGHT: 39 MIL', 0.508);
    AddTxt(-1.7, -4.967, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-1.7, -5.729, eMechanical5, 'MANUFACTURE: Texas Instruments', 0.508);
    AddTxt(-1.7, -6.491, eMechanical5, 'P/N: BQ29209DRBR', 0.508);
    AddBody(-1.5, -1.5, 1.5, 1.5, 1);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_VSON-8-3X3');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_WSON-6-2X2_TVS1800
  StartFp(Lib, 'PKG_WSON-6-2X2_TVS1800');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'TVS1800DRVR | WSON-6 (DRV0006A) 2x2mm + EP 1.0x1.6, pitch 0.65mm; 1-3 GND, 4-6 IN, 7 GND | TVS1800 SLVSED4A: DRV0006A 4222173/D (outline, example board layout, stencil) - cung ban ve voi TVS2200 | DFA_DEV_CLASS=mlf';
    CurFp.Height := MMsToCoord(0.8);
    AddPad('1', -0.975, 0.65, 0.45, 0.3, 0.05, 0);
    AddPad('2', -0.975, 0, 0.45, 0.3, 0.05, 0);
    AddPad('3', -0.975, -0.65, 0.45, 0.3, 0.05, 0);
    AddPad('4', 0.975, -0.65, 0.45, 0.3, 0.05, 0);
    AddPad('5', 0.975, 0, 0.45, 0.3, 0.05, 0);
    AddPad('6', 0.975, 0.65, 0.45, 0.3, 0.05, 0);
    AddPad('7', 0, 0, 1, 1.6, 0.05, -0.5);
    AddFill(-0.5, 0.1, 0.5, 0.8, eTopPaste);
    AddFill(-0.5, -0.8, 0.5, -0.1, eTopPaste);
    AddTrk(-0.7, 1, -1, 0.7, eMechanical13, 0.1);
    AddTrk(-1.175, -1.175, 1.175, -1.175, eTopOverlay, 0.15);
    AddTrk(-1.175, 1.175, 1.175, 1.175, eTopOverlay, 0.15);
    AddBox(-1, -1, 1, 1, eMechanical13, 0.1);
    AddArc(-1.6, 0.65, 0.075, 0.15, eTopOverlay);
    AddBox(-1.2, -1, 1.2, 1, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-1.2, -1, 1.2, 1, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-1.581, -1.381, 1.581, 1.381, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-1.2, 1.681, eTopOverlay, '.Designator', 0.635);
    AddTxt(-1.2, -2.181, eMechanical3, COMPANY, 0.508);
    AddTxt(-1.2, -2.943, eMechanical4, 'SYMBOL: PKG_WSON-6-2X2_TVS1800', 0.508);
    AddTxt(-1.2, -3.705, eMechanical4, 'COMP HEIGHT: 31 MIL', 0.508);
    AddTxt(-1.2, -4.467, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-1.2, -5.229, eMechanical5, 'MANUFACTURE: Texas Instruments', 0.508);
    AddTxt(-1.2, -5.991, eMechanical5, 'P/N: TVS1800DRVR', 0.508);
    AddBody(-1, -1, 1, 1, 0.8);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_WSON-6-2X2_TVS1800');
    PCBServer.PostProcess;
  End;
  Try
  // ===== PKG_WSON-6-2X2_TVS2200
  StartFp(Lib, 'PKG_WSON-6-2X2_TVS2200');
  If CurFp <> Nil Then
  Begin
    CurFp.Description := 'TVS2200DRVR | WSON-6 (DRV0006A) 2x2mm + EP 1.0x1.6, pitch 0.65mm; 1-3 GND, 4-6 IN, 7 GND | TVS2200 SLVSED5C: DRV0006A outline (p18), example board layout (p19), stencil (p20) | DFA_DEV_CLASS=mlf';
    CurFp.Height := MMsToCoord(0.8);
    AddPad('1', -0.975, 0.65, 0.45, 0.3, 0.05, 0);
    AddPad('2', -0.975, 0, 0.45, 0.3, 0.05, 0);
    AddPad('3', -0.975, -0.65, 0.45, 0.3, 0.05, 0);
    AddPad('4', 0.975, -0.65, 0.45, 0.3, 0.05, 0);
    AddPad('5', 0.975, 0, 0.45, 0.3, 0.05, 0);
    AddPad('6', 0.975, 0.65, 0.45, 0.3, 0.05, 0);
    AddPad('7', 0, 0, 1, 1.6, 0.05, -0.5);
    AddFill(-0.5, 0.1, 0.5, 0.8, eTopPaste);
    AddFill(-0.5, -0.8, 0.5, -0.1, eTopPaste);
    AddTrk(-0.7, 1, -1, 0.7, eMechanical13, 0.1);
    AddTrk(-1.175, -1.175, 1.175, -1.175, eTopOverlay, 0.15);
    AddTrk(-1.175, 1.175, 1.175, 1.175, eTopOverlay, 0.15);
    AddBox(-1, -1, 1, 1, eMechanical13, 0.1);
    AddArc(-1.6, 0.65, 0.075, 0.15, eTopOverlay);
    AddBox(-1.2, -1, 1.2, 1, eMechanical15, 0.1016);   // PLACE_BOUND_TOP
    AddBox(-1.2, -1, 1.2, 1, eMechanical14, 0.1016);   // DFA_BOUND_TOP
    AddBox(-1.581, -1.381, 1.581, 1.381, eMechanical16, 0.1016);   // NO_PROBE_TOP
    AddTxt(0, 0, eMechanical2, 'center', 0.508);
    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);
    AddTxt(-1.2, 1.681, eTopOverlay, '.Designator', 0.635);
    AddTxt(-1.2, -2.181, eMechanical3, COMPANY, 0.508);
    AddTxt(-1.2, -2.943, eMechanical4, 'SYMBOL: PKG_WSON-6-2X2_TVS2200', 0.508);
    AddTxt(-1.2, -3.705, eMechanical4, 'COMP HEIGHT: 31 MIL', 0.508);
    AddTxt(-1.2, -4.467, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);
    AddTxt(-1.2, -5.229, eMechanical5, 'MANUFACTURE: Texas Instruments', 0.508);
    AddTxt(-1.2, -5.991, eMechanical5, 'P/N: TVS2200DRVR', 0.508);
    AddBody(-1, -1, 1, 1, 0.8);
    Done;
  End;
  Except
    Report.Add('LOI khi tao: ' + 'PKG_WSON-6-2X2_TVS2200');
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
