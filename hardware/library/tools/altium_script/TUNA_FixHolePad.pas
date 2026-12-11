{ Doi ten pad 'PF' cua footprint HOLE_KFS2-M3 thanh '0' de lo vit noi GND (chan 0 cua symbol MOUNTING_HOLE).
  Cach dung: focus TUNA_Altium_Lib.PcbLib, File > Run Script > Run. }
Procedure Run;
Var
  Lib : IPCB_Library;
  Fp : IPCB_LibComponent;
  It : IPCB_GroupIterator;
  O : IPCB_Primitive;
  n : Integer;
Begin
  Lib := PCBServer.GetCurrentPCBLibrary;
  If Lib = Nil Then Begin ShowMessage('Hay focus PcbLib truoc.'); Exit; End;
  Fp := Lib.GetComponentByName('HOLE_KFS2-M3');
  If Fp = Nil Then Begin ShowMessage('Khong thay HOLE_KFS2-M3'); Exit; End;
  n := 0;
  PCBServer.PreProcess;
  It := Fp.GroupIterator_Create;
  It.AddFilter_ObjectSet(MkSet(ePadObject));
  O := It.FirstPCBObject;
  While O <> Nil Do
  Begin
    PCBServer.SendMessageToRobots(O.I_ObjectAddress, c_Broadcast, PCBM_BeginModify, c_NoEventData);
    O.Name := '0';
    PCBServer.SendMessageToRobots(O.I_ObjectAddress, c_Broadcast, PCBM_EndModify, c_NoEventData);
    Inc(n);
    O := It.NextPCBObject;
  End;
  Fp.GroupIterator_Destroy(It);
  PCBServer.PostProcess;
  Lib.Board.ViewManager_FullUpdate;
  ShowMessage('Da doi ten ' + IntToStr(n) + ' pad thanh 0. Luu PcbLib (Ctrl+S).');
End;
