"""k2alt.py - chuyen .kicad_mod (ban goc) -> DelphiScript tao footprint trong PcbLib Altium,
kem cac lop theo convention (Allegro -> Altium):
  F.Cu pad            -> pad Top (mask/paste theo pad KiCad)
  pad custom (poly)   -> pad (anchor) + Region Top
  pad "" F.Mask       -> Fill Top Solder (o mo mask rieng)
  pad "" F.Paste      -> Fill Top Paste (o stencil rieng)
  F.Fab               -> Mech13 ASSEMBLY_TOP          F.SilkS -> Top Overlay
  zone keepout        -> Region Keep-Out              Cmts.User text -> Mech5 REV
  (tinh them) PLACE_BOUND M15 = than U pad, DFA_BOUND M14 = M15, NO_PROBE M16 = M15 + 15 mil,
  BODY_CENTER M2 'center', PROP M3, COMP_DIM M4, REV M5, .Designator (M13 + Overlay),
  Height, Description co DFA_DEV_CLASS=, than 3D dun (M1 BODY_3D) neu tao duoc.
Dung: python k2alt.py <thu_muc.pretty> <out.pas>
"""
import sys, os, re, glob, datetime

def sexp(s):
    toks = re.findall(r'\(|\)|"(?:[^"\\]|\\.)*"|[^\s()]+', s)
    st = [[]]
    for t in toks:
        if t == '(':
            st.append([])
        elif t == ')':
            x = st.pop(); st[-1].append(x)
        else:
            st[-1].append(t[1:-1] if t.startswith('"') else t)
    return st[0][0]

def find(node, key):
    return [c for c in node if isinstance(c, list) and c and c[0] == key]

def one(node, key):
    r = find(node, key); return r[0] if r else None

def nums(node, key):
    n = one(node, key); return [float(v) for v in n[1:]] if n else None

MIL = 0.0254
def q(s): return "'" + str(s).replace("'", "''") + "'"
def m(v): return ('%.4f' % v).rstrip('0').rstrip('.') if abs(v) > 1e-9 else '0'

def convert(path):
    t = sexp(open(path, encoding='utf-8').read())
    name = t[1]
    props = {p[1]: p[2] for p in find(t, 'property')}
    descr = one(t, 'descr')[1] if one(t, 'descr') else ''
    part = descr.split(' | ')[0]
    d_short = ' | '.join(descr.split(' | ')[:3])
    dfa = props.get('DFA_DEV_CLASS', 'TBD'); h = float(props.get('Height', '0'))
    L = []; A = L.append
    boxes = []        # cho place bound (mm, Y len tren)
    fab = []
    A("  // ===== %s" % name)
    A("  StartFp(Lib, %s);" % q(name))
    A("  If CurFp <> Nil Then")
    A("  Begin")
    A("    CurFp.Description := %s;" % q(d_short + ' | DFA_DEV_CLASS=' + dfa))
    A("    CurFp.Height := MMsToCoord(%s);" % m(h))
    for p in find(t, 'pad'):
        num, typ, shape = p[1], p[2], p[3]
        x, y = nums(p, 'at')[:2]; y = -y
        w, hh = nums(p, 'size')
        lay = one(p, 'layers')[1:]
        mm = nums(p, 'solder_mask_margin'); mm = mm[0] if mm else 0.0
        if num == '':
            if lay == ['F.Mask']:
                A("    AddFill(%s, %s, %s, %s, eTopSolder);" % (m(x - w/2), m(y - hh/2), m(x + w/2), m(y + hh/2)))
            elif lay == ['F.Paste']:
                A("    AddFill(%s, %s, %s, %s, eTopPaste);" % (m(x - w/2), m(y - hh/2), m(x + w/2), m(y + hh/2)))
            continue
        if typ in ('thru_hole', 'np_thru_hole'):
            dn = one(p, 'drill')
            if len(dn) > 1 and dn[1] == 'oval':
                dw, dh = float(dn[2]), float(dn[3])
            else:
                dw = dh = float(dn[1])
            shp = {'rect': 0, 'circle': 1, 'oval': 1}.get(shape, 0)
            A("    AddPadTH(%s, %s, %s, %s, %s, %d, %s, %s, %s, %s);" % (q(num), m(x), m(y), m(w), m(hh), shp,
              m(min(dw, dh)), m(max(dw, dh)), 'True' if typ == 'thru_hole' else 'False', m(mm)))
            boxes.append((x - w/2, y - hh/2, x + w/2, y + hh/2))
            continue
        msk = m(mm) if 'F.Mask' in lay else m(-min(w, hh) / 2)     # khong co mask -> phu kin
        if shape in ('circle', 'oval'):
            pst = '0' if 'F.Paste' in lay else m(-min(w, hh) / 2)
            A("    AddPadR(%s, %s, %s, %s, %s, %s, %s);" % (q(num), m(x), m(y), m(w), m(hh), msk, pst))
            boxes.append((x - w/2, y - hh/2, x + w/2, y + hh/2))
            continue
        pst = '0' if 'F.Paste' in lay else m(-min(w, hh) / 2)       # khong co paste -> khong in
        A("    AddPad(%s, %s, %s, %s, %s, %s, %s);" % (q(num), m(x), m(y), m(w), m(hh), msk, pst))
        boxes.append((x - w/2, y - hh/2, x + w/2, y + hh/2))
        if shape == 'custom':
            for poly in find(one(p, 'primitives'), 'gr_poly'):
                # toa do primitive tuong doi tam pad, truc Y KiCad huong xuong
                pts = [(x + float(a_[1]), y - float(a_[2])) for a_ in one(poly, 'pts')[1:]]
                A("    Ct := PCBServer.PCBContourFactory;")
                for (px, py) in pts:
                    A("    Ct.AddPoint(MMsToCoord(%s) + OX, MMsToCoord(%s) + OY);" % (m(px), m(py)))
                A("    AddRegion(Ct, eTopLayer);")
                xs = [a_ for a_, _ in pts]; ys = [b_ for _, b_ in pts]
                bb = (min(xs), min(ys), max(xs), max(ys))
                boxes.append(bb)
                if 'F.Mask' in lay:      # region dong khong tu mo mask trong Altium -> them o mo mask
                    A("    AddFill(%s, %s, %s, %s, eTopSolder);" % (m(bb[0] - mm), m(bb[1] - mm), m(bb[2] + mm), m(bb[3] + mm)))
                if 'F.Paste' in lay:
                    A("    AddFill(%s, %s, %s, %s, eTopPaste);" % (m(bb[0]), m(bb[1]), m(bb[2]), m(bb[3])))
    for ln in find(t, 'fp_line'):
        x1, y1 = nums(ln, 'start'); x2, y2 = nums(ln, 'end')
        st = one(ln, 'stroke'); wd = float(one(st, 'width')[1])
        ly = one(ln, 'layer')[1]
        tgt = {'F.SilkS': 'eTopOverlay', 'F.Fab': 'eMechanical13'}.get(ly)
        if tgt:
            A("    AddTrk(%s, %s, %s, %s, %s, %s);" % (m(x1), m(-y1), m(x2), m(-y2), tgt, m(wd)))
    for rc in find(t, 'fp_rect'):
        x1, y1 = nums(rc, 'start'); x2, y2 = nums(rc, 'end'); ly = one(rc, 'layer')[1]
        wd = float(one(one(rc, 'stroke'), 'width')[1])
        if ly == 'F.Fab':
            l, r = min(x1, x2), max(x1, x2); b, tp = min(-y1, -y2), max(-y1, -y2)
            fab.append((l, b, r, tp))
            A("    AddBox(%s, %s, %s, %s, eMechanical13, %s);" % (m(l), m(b), m(r), m(tp), m(wd)))
    for c in find(t, 'fp_circle'):
        cx, cy = nums(c, 'center'); ex, ey = nums(c, 'end'); ly = one(c, 'layer')[1]
        wd = float(one(one(c, 'stroke'), 'width')[1])
        if ly == 'F.SilkS':
            R = ((ex - cx) ** 2 + (ey - cy) ** 2) ** 0.5 + wd / 2       # ban kinh cham dac
            A("    AddArc(%s, %s, %s, %s, eTopOverlay);" % (m(cx), m(-cy), m(R / 2), m(R)))
    z = one(t, 'zone')
    if z is not None and one(z, 'keepout') is not None:
        pts = [(float(a[1]), -float(a[2])) for a in one(one(z, 'polygon'), 'pts')[1:]]
        A("    Ct := PCBServer.PCBContourFactory;")
        for (px, py) in pts:
            A("    Ct.AddPoint(MMsToCoord(%s) + OX, MMsToCoord(%s) + OY);" % (m(px), m(py)))
        A("    AddRegion(Ct, eKeepOutLayer);")
    # ---- convention
    allb = boxes + fab
    l = min(b[0] for b in allb); b_ = min(b[1] for b in allb); r = max(b[2] for b in allb); tp = max(b[3] for b in allb)
    np_ = 15 * MIL
    A("    AddBox(%s, %s, %s, %s, eMechanical15, 0.1016);   // PLACE_BOUND_TOP" % (m(l), m(b_), m(r), m(tp)))
    A("    AddBox(%s, %s, %s, %s, eMechanical14, 0.1016);   // DFA_BOUND_TOP" % (m(l), m(b_), m(r), m(tp)))
    A("    AddBox(%s, %s, %s, %s, eMechanical16, 0.1016);   // NO_PROBE_TOP" % (m(l - np_), m(b_ - np_), m(r + np_), m(tp + np_)))
    A("    AddTxt(0, 0, eMechanical2, 'center', 0.508);")
    A("    AddTxt(0, 0, eMechanical13, '.Designator', 0.635);")
    A("    AddTxt(%s, %s, eTopOverlay, '.Designator', 0.635);" % (m(l), m(tp + np_ + 0.3)))
    ty = b_ - np_ - 0.8
    A("    AddTxt(%s, %s, eMechanical3, COMPANY, 0.508);" % (m(l), m(ty)))
    A("    AddTxt(%s, %s, eMechanical4, %s, 0.508);" % (m(l), m(ty - 0.762), q('SYMBOL: ' + name)))
    A("    AddTxt(%s, %s, eMechanical4, %s, 0.508);" % (m(l), m(ty - 1.524), q('COMP HEIGHT: %d MIL' % round(h / MIL))))
    A("    AddTxt(%s, %s, eMechanical5, 'MODIFIED BY ' + AUTHOR + ' - ' + UpperCase(FormatDateTime('ddmmmyy', Now)), 0.508);" % (m(l), m(ty - 2.286)))
    cm = [u[2] for u in find(t, 'fp_text') if u[1] == 'user' and one(u, 'layer')[1] == 'Cmts.User']
    for i, s in enumerate(cm):
        A("    AddTxt(%s, %s, eMechanical5, %s, 0.508);" % (m(l), m(ty - 3.048 - 0.762 * i), q(s)))
    if fab:
        fl, fb, fr, ft = fab[0]
        A("    AddBody(%s, %s, %s, %s, %s);" % (m(fl), m(fb), m(fr), m(ft), m(h)))
    A("    Done;")
    A("  End;")
    return name, '\n'.join(L)

HEAD = r"""{==============================================================================
  TUNA_FP_Create_DS.pas  -  sinh tu dong boi k2alt.py tu thu vien KiCad LabUAV_DS.pretty
  (ban goc = .kicad_mod; KHONG sua tay file nay, sua .kicad_mod roi sinh lai).
  Tao %(n)d footprint trong PcbLib DANG MO (focus). Footprint trung ten da co -> BO QUA.
  Cach dung: mo PcbLib (ban thu truoc), File > Run Script > TUNA_FP_Create_DS > Run.
  Sinh luc: %(ts)s
==============================================================================}
Const
  AUTHOR  = 'TUNA';
  COMPANY = 'LAB UAV';
  DBGFILE = '%(dbg)s';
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
"""

TAIL = r"""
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
"""

if __name__ == '__main__':
    src, out = sys.argv[1], sys.argv[2]
    files = sorted(glob.glob(os.path.join(src, '*.kicad_mod')))
    blocks = []
    for fpath in files:
        nm, b = convert(fpath)
        # moi footprint boc Try de 1 cai loi khong lam hong cac cai khac
        blocks.append("  Try\n" + b + "\n  Except\n    Report.Add('LOI khi tao: ' + %s);\n    PCBServer.PostProcess;\n  End;" % q(nm))
    dbg = sys.argv[3] if len(sys.argv) > 3 else ''
    txt = HEAD % dict(n=len(files), ts=datetime.datetime.now().strftime('%Y-%m-%d %H:%M'), dbg=dbg) + '\n'.join(blocks) + TAIL
    open(out, 'w', newline='\r\n').write(txt)
    print('ok', len(files), 'footprints ->', out)
