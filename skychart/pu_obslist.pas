unit pu_obslist;

{
Copyright (C) 2013 Patrick Chevalley

http://www.ap-i.net
pch@ap-i.net

This program is free software; you can redistribute it and/or
modify it under the terms of the GNU General Public License
as published by the Free Software Foundation; either version 2
of the License, or (at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program; if not, write to the Free Software
Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.
}
{
 Observing list
}

{$mode objfpc}{$H+}

interface

uses
  u_help, u_translation, u_constant, u_util, u_projection, cu_planet,
  pu_tour, UScaleDPI, u_constellation, fu_obslist,
  Math, Classes, SysUtils, LazUTF8, LazFileUtils, Forms, Controls, Graphics,
  Dialogs, ExtCtrls, Grids, EditBtn, StdCtrls, Menus, ComCtrls, Buttons;

type

  TSelectObject = procedure(obj: string; ra, de: double) of object;
  TGetObjectCoord = procedure(obj: string; var lbl: string; var ra, de: double) of object;

  { Tf_obslist }

  Tf_obslist = class(TForm)
    AllLabels: TCheckBox;
    Button1: TButton;
    Buttoncolor: TShape;
    Label5: TLabel;
    Label6: TLabel;
    PageControl2: TPageControl;
    Panel1: TPanel;
    Panel2: TPanel;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    RadioButton3: TRadioButton;
    RefreshTimer: TTimer;
    btnAddList: TSpeedButton;
    btnDelList: TSpeedButton;
    ToggleBox1: TToggleBox;
    ToggleBox2: TToggleBox;
    HourAngleCombo: TComboBox;
    AirmassCombo: TComboBox;
    LimitAirmassTonight: TCheckBox;
    LimitAirmassNow: TCheckBox;
    LimitHourangleTonight: TCheckBox;
    LimitHourangleNow: TCheckBox;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    PageControl1: TPageControl;
    PanelBot: TPanel;
    PanelTop: TPanel;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    procedure AirmassComboChange(Sender: TObject);
    procedure AllLabelsChange(Sender: TObject);
    procedure btnAddListClick(Sender: TObject);
    procedure btnDelListClick(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure ButtonCloseClick(Sender: TObject);
    procedure ButtoncolorMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure LimitAirmassTonightChange(Sender: TObject);
    procedure LimitAirmassNowChange(Sender: TObject);
    procedure LimitHourangleTonightChange(Sender: TObject);
    procedure LimitHourangleNowChange(Sender: TObject);
    procedure HourAngleComboChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure PageControl1Change(Sender: TObject);
    procedure PageControl2Change(Sender: TObject);
    procedure RadioGroup1Click(Sender: TObject);
    procedure RefreshTimerTimer(Sender: TObject);
    procedure ToggleBox1Click(Sender: TObject);
    procedure ToggleBox2Click(Sender: TObject);
  private
    { private declarations }
    FDefaultList: string;
    Faltitude: double;
    FMeridianSide: integer;
    gridchanged, limitairmass, limittransit, locktogglebox, locknewlist: boolean;
    FSelectObject, FSlew: TSelectObject;
    FGetObjectCoord: TGetObjectCoord;
    FObjLabelChange: TNotifyEvent;
    FObjLabels, FEmptyObjLabels: TStringList;
    FbtnReload: TPortableNetworkGraphic;
    FDefaultColor: TColor;
    procedure ClearLists;
    procedure AddList(t: TTabSheet);
    procedure SetMeridianSide(Value: integer);
    procedure SetLimitType(Value: integer);
    function GetLimitType: integer;
    function GetObjCount: integer;
    function GetRowcount: integer;
    procedure SetBtnReload(btn: TPortableNetworkGraphic);
    procedure ListTitleChange(Sender: TObject);
    procedure UpdObjLabel(Sender: TObject);
    procedure SetDefaultColor(value:TColor);
  public
    { public declarations }
    cfgsc: Tconf_skychart;
    planet: Tplanet;
    tour: Tf_tour;
    NumList,ActiveList: integer;
    Lists: array of Tfr_obslist;
    procedure SetLang;
    procedure SetLists(n: integer; listarray: array of TObslist);
    procedure ClearCurrent;
    procedure LoadObsList(fn: string);
    procedure Add(obj: string; ra, de: double; upd:boolean=true);
    function FirstObj: boolean;
    function LastObj: boolean;
    function NextObj: boolean;
    function PrevObj: boolean;
    function GetCurrentObj: string;
    procedure CheckModified;
    procedure ComputeLimits;
    procedure ComputeAirmassTime;
    procedure ComputeTransitTime;
    procedure Refresh(data:PtrInt=0);
    procedure SetChartConfig(c: Tconf_skychart);
    // total number of object added or loaded from the file
    property ObjCount: integer read GetObjCount;
    // number of object within visibility criterion
    property RowCount: integer read GetRowcount;
    property BtnReload: TPortableNetworkGraphic read FbtnReload write SetBtnReload;
    property DefaultList: string read FDefaultList;
    property ObjLabels: TStringList read FObjLabels;
    property EmptyObjLabels: TStringList read FEmptyObjLabels;
    property MeridianSide: integer read FMeridianSide write SetMeridianSide;
    property LimitType: integer read GetLimitType write SetLimitType;
    property DefaultColor: TColor read FDefaultColor write SetDefaultColor;
    property onSelectObject: TSelectObject read FSelectObject write FSelectObject;
    property onGetObjectCoord: TGetObjectCoord
      read FGetObjectCoord write FGetObjectCoord;
    property onObjLabelChange: TNotifyEvent read FObjLabelChange write FObjLabelChange;
    property onSlew: TSelectObject read FSlew write FSlew;
  end;

var
  f_obslist: Tf_obslist;

implementation

const
  objl = 32;
  radecl = 10;
  MaxList = 3;

{$R *.lfm}

{ Tf_obslist }

procedure Tf_obslist.SetLang;
var am: double;
    i: integer;
begin
  Caption := rsObservingLis;
  AirmassCombo.Items[6] := rsHorizon;
  ToggleBox1.Caption := rsAirmass;
  Label1.Caption := rsLimit;
  LimitAirmassTonight.Caption := rsOnlyObjectsW;
  LimitAirmassNow.Caption := rsOnlyObjectsW2;
  ToggleBox2.Caption := rsTransit;
  Label1.Caption := rsLimit;
  Label3.Caption := rsLimit;
  Label4.Caption := rsHours;
  RadioButton1.Caption := rsEastSide;
  RadioButton2.Caption := rsCrossMeridia;
  RadioButton3.Caption := rsWestSide;
  LimitHourangleTonight.Caption := rsOnlyObjectsW3;
  LimitHourangleNow.Caption := rsOnlyObjectsW4;
  AllLabels.Caption := rsAddLabelForE;
  button1.Caption := rshelp;
  SetHelp(self, hlpObslist);
  // childs
  for i:=0 to NumList-1 do
    Lists[i].SetLang;
  // airmass label
  am := StrToFloatDef(trim(AirmassCombo.Text), -99);
  if am < 0 then
  begin
    Faltitude := -0.5;
    label2.Caption := rsAltitude + ': ' + rsHorizon;
  end
  else
  begin
    if am < 1 then
      am := 1;
    Faltitude := 90 - rad2deg * arccos(1 / am);
    label2.Caption := rsAltitude + ': ' + formatfloat('0', Faltitude) + ldeg;
  end;
end;

procedure Tf_obslist.ClearCurrent;
begin
  Lists[ActiveList].ButtonClearClick(nil);
end;

procedure Tf_obslist.LoadObsList(fn: string);
begin
  Lists[ActiveList].LoadObsList(fn);
end;

procedure Tf_obslist.Add(obj: string; ra, de: double; upd:boolean=true);
begin
  Lists[ActiveList].Add(obj,ra,de,upd);
end;

function Tf_obslist.FirstObj: boolean;
begin
  result:=Lists[ActiveList].FirstObj;
end;

function Tf_obslist.LastObj: boolean;
begin
  result:=Lists[ActiveList].LastObj;
end;

function Tf_obslist.NextObj: boolean;
begin
  result:=Lists[ActiveList].NextObj;
end;

function Tf_obslist.PrevObj: boolean;
begin
  result:=Lists[ActiveList].PrevObj;
end;

function Tf_obslist.GetCurrentObj: string;
begin
  result:=Lists[ActiveList].GetCurrentObj;
end;

procedure Tf_obslist.ComputeLimits;
begin
  case PageControl1.ActivePageIndex of
    0: ComputeAirmassTime;
    1: ComputeTransitTime;
  end;
end;

procedure Tf_obslist.Refresh(data:PtrInt=0);
var i: integer;
begin
  ComputeLimits;
  for i:=0 to NumList-1 do
    Lists[i].SetVisibleRows(i=(NumList-1));
end;

procedure Tf_obslist.ComputeAirmassTime;
var
  i: integer;
  am: double;
begin
  limitairmass := True;
  limittransit := False;
  am := StrToFloatDef(trim(AirmassCombo.Text), -99);
  if am < 0 then
  begin
    Faltitude := -0.5;
    label2.Caption := rsAltitude + ': ' + rsHorizon;
  end
  else
  begin
    if am < 1 then
      am := 1;
    Faltitude := 90 - rad2deg * arccos(1 / am);
    label2.Caption := rsAltitude + ': ' + formatfloat('0', Faltitude) + ldeg;
  end;
  for i:=0 to NumList-1 do begin
    Lists[i].Faltitude:=Faltitude;
    Lists[i].ComputeAirmassTime;
  end;
end;

procedure Tf_obslist.ComputeTransitTime;
var
  i: integer;
  ha: double;
begin
  limitairmass := False;
  limittransit := True;
  ha := StrToFloatDef(trim(HourAngleCombo.Text), -99);
  if ha < 0 then
    ha := 1;
  if ha > 12 then
    ha := 12;
  for i:=0 to NumList-1 do begin
    Lists[i].FHourAngle:=ha;
    Lists[i].ComputeTransitTime;
  end;
end;

procedure Tf_obslist.ClearLists;
var i: integer;
begin
  for i:=0 to NumList-1 do
    Lists[i].Free;
  SetLength(Lists,0);
  PageControl2.Clear;
end;

procedure Tf_obslist.SetLists(n: integer; listarray: array of TObslist);
var ts: TTabSheet;
    i: integer;
begin
if n>0 then begin
  ClearLists;
  NumList:=0;
  for i:=0 to n-1 do begin
    ts:=PageControl2.AddTabSheet;
    AddList(ts);
    ActiveList:=NumList-1;
    Lists[ActiveList].LoadObsList(listarray[i].fn);
    Lists[ActiveList].LabelColor := listarray[i].labelcolor;
    Lists[ActiveList].LimitAirmassTonight:=LimitAirmassTonight.Checked;
    Lists[ActiveList].LimitAirmassNow:=LimitAirmassNow.Checked;
    Lists[ActiveList].LimitHourangleTonight:=LimitHourangleTonight.Checked;
    Lists[ActiveList].LimitHourangleNow:=LimitHourangleNow.Checked;
  end;
  ActiveList:=0;
  PageControl2.ActivePageIndex:=ActiveList;
  Buttoncolor.Brush.Color:=Lists[ActiveList].LabelColor;
end;
end;

procedure Tf_obslist.PageControl2Change(Sender: TObject);
begin
  ActiveList:=PageControl2.ActivePageIndex;
  Buttoncolor.Brush.Color:=Lists[ActiveList].LabelColor;
end;

procedure Tf_obslist.ButtoncolorMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Lists[ActiveList].ColorDialog1.Execute then begin
     Lists[ActiveList].LabelColor:=Lists[ActiveList].ColorDialog1.Color;
     Buttoncolor.Brush.Color:=Lists[ActiveList].LabelColor;
     Lists[ActiveList].UpdateLabels(Sender,True);
  end;
end;

procedure Tf_obslist.AddList(t: TTabSheet);
begin
  inc(NumList);
  SetLength(Lists, NumList);
  Lists[NumList-1]:=Tfr_obslist.Create(self);
  Lists[NumList-1].SetLang;
  Lists[NumList-1].Parent:=t;
  Lists[NumList-1].FMainForm:=Self;
  Lists[NumList-1].cfgsc:=cfgsc;
  Lists[NumList-1].planet:=planet;
  Lists[NumList-1].tour:=tour;
  Lists[NumList-1].LabelColor:=FDefaultColor;
  Lists[NumList-1].ButtonLoad.Glyph.Assign(FbtnReload);
  Lists[NumList-1].onSelectObject := FSelectObject;
  Lists[NumList-1].onGetObjectCoord := FGetObjectCoord;
  Lists[NumList-1].onObjLabelChange := @UpdObjLabel;
  Lists[NumList-1].onTitleChange := @ListTitleChange;
  Lists[NumList-1].onSlew := FSlew;
end;

procedure Tf_obslist.FormCreate(Sender: TObject);
var ts: TTabSheet;
begin
  ScaleDPI(Self);
  FbtnReload:=TPortableNetworkGraphic.Create;
  NumList:=0;
  ts:=PageControl2.AddTabSheet;
  AddList(ts);
  ActiveList:=NumList-1;
  FObjLabels := TStringList.Create;
  FEmptyObjLabels := TStringList.Create;
  FDefaultList := 'NewObsList.txt';
  FDefaultColor := clLime;
  locknewlist := False;
  locktogglebox := False;
  gridchanged := False;
end;


procedure Tf_obslist.FormDestroy(Sender: TObject);
begin
  FbtnReload.Free;
  ClearLists;
  FObjLabels.Free;
  FEmptyObjLabels.Free;
end;

procedure Tf_obslist.CheckModified;
var i: integer;
begin
  for i:=0 to NumList-1 do
    Lists[i].CheckModified;
end;

procedure Tf_obslist.FormShow(Sender: TObject);
begin
  SetLang;
  AllLabels.Checked:=cfgsc.ObslistAlLabels;
  Application.QueueAsyncCall(@Refresh,0);
end;

procedure Tf_obslist.SetChartConfig(c: Tconf_skychart);
var i: integer;
begin
  cfgsc:=c;
  for i:=0 to NumList-1 do
    Lists[i].cfgsc:=cfgsc;
end;

procedure Tf_obslist.RadioGroup1Click(Sender: TObject);
var i: integer;
begin
  if RadioButton1.Checked then
    FMeridianSide := 0
  else if RadioButton2.Checked then
    FMeridianSide := 1
  else if RadioButton3.Checked then
    FMeridianSide := 2;
  for i:=0 to NumList-1 do
    Lists[i].MeridianSide:=FMeridianSide;
  Refresh;
end;

procedure Tf_obslist.RefreshTimerTimer(Sender: TObject);
begin
  Refresh;
end;


procedure Tf_obslist.SetMeridianSide(Value: integer);
begin
  FMeridianSide := Value;
  case FMeridianSide of
    0: RadioButton1.Checked := True;
    1: RadioButton2.Checked := True;
    2: RadioButton3.Checked := True;
    else
      RadioButton2.Checked := True;
  end;
end;

procedure Tf_obslist.SetLimitType(Value: integer);
begin
  PageControl1.ActivePageIndex := Value;
  locktogglebox := True;
  ToggleBox1.Checked := (PageControl1.ActivePageIndex = 0);
  ToggleBox2.Checked := not ToggleBox1.Checked;
  PageControl1Change(PageControl1);
  locktogglebox := False;
  Refresh;
end;

function Tf_obslist.GetObjCount: integer;
var i: integer;
begin
  result:=0;
  for i:=0 to NumList-1 do
    result:=Result+Lists[i].ObjCount;
end;

function Tf_obslist.GetRowcount: integer;
var i: integer;
begin
  result:=0;
  for i:=0 to NumList-1 do
    result:=Result+Lists[i].RowCount;
end;

function Tf_obslist.GetLimitType: integer;
begin
  Result := PageControl1.ActivePageIndex;
end;

procedure Tf_obslist.PageControl1Change(Sender: TObject);
begin
  locktogglebox := True;
  ToggleBox1.Checked := (PageControl1.ActivePageIndex = 0);
  ToggleBox2.Checked := not ToggleBox1.Checked;
  locktogglebox := False;
  Refresh;
end;

procedure Tf_obslist.ToggleBox1Click(Sender: TObject);
begin
  if locktogglebox then
    exit;
  locktogglebox := True;
  ToggleBox1.Checked := True;
  ToggleBox2.Checked := False;
  PageControl1.ActivePageIndex := 0;
  PageControl1Change(PageControl1);
  locktogglebox := False;
end;

procedure Tf_obslist.ToggleBox2Click(Sender: TObject);
begin
  if locktogglebox then
    exit;
  locktogglebox := True;
  ToggleBox1.Checked := False;
  ToggleBox2.Checked := True;
  PageControl1.ActivePageIndex := 1;
  PageControl1Change(PageControl1);
  locktogglebox := False;
end;

procedure Tf_obslist.AirmassComboChange(Sender: TObject);
var
  h: double;
  buf: string;
begin
  buf := trim(AirmassCombo.Text);
  if (buf = '') or (buf = '.') then
    exit;
  if buf <> rsHorizon then
  begin
    h := StrToFloatDef(buf, -99);
    if h = -99 then
    begin
      AirmassCombo.ItemIndex := -1;
      AirmassCombo.ItemIndex := 2;  // default 1.5
    end
    else if h > 15 then
    begin
      AirmassCombo.ItemIndex := -1;
      AirmassCombo.ItemIndex := 6; // horizon
    end;
  end;
  Refresh;
end;

procedure Tf_obslist.AllLabelsChange(Sender: TObject);
begin
  cfgsc.ObslistAlLabels := AllLabels.Checked;
  if Assigned(FObjLabelChange) then
    FObjLabelChange(self);
end;

procedure Tf_obslist.btnAddListClick(Sender: TObject);
var ts: TTabSheet;
    oldlist: string;
begin
  if PageControl2.PageCount<MaxList then begin
    ts:=PageControl2.AddTabSheet;
    AddList(ts);
    ActiveList:=NumList-1;
    PageControl2.ActivePageIndex:=ActiveList;
    PageControl2Change(nil);
    oldlist:=Lists[ActiveList].FileNameEdit1.FileName;
    Lists[ActiveList].FileNameEdit1.RunDialog;
    if Lists[ActiveList].FileNameEdit1.FileName=oldlist then
      Lists[ActiveList].ButtonLoadClick(nil);
    Lists[ActiveList].LimitAirmassTonight:=LimitAirmassTonight.Checked;
    Lists[ActiveList].LimitAirmassNow:=LimitAirmassNow.Checked;
    Lists[ActiveList].LimitHourangleTonight:=LimitHourangleTonight.Checked;
    Lists[ActiveList].LimitHourangleNow:=LimitHourangleNow.Checked;
    Lists[ActiveList].MeridianSide:=FMeridianSide;
    Refresh;
    btnAddList.Enabled:=(NumList<MaxList);
  end;
end;

procedure Tf_obslist.btnDelListClick(Sender: TObject);
var i,n: integer;
begin
  if PageControl2.PageCount>1 then begin
    if MessageDlg('Remove observing list '+Lists[ActiveList].Edit1.Text+' ?',mtConfirmation,mbYesNo,0)=mrYes then begin
       n:=ActiveList;
       Lists[n].Free;
       for i:=n to NumList-2 do
         Lists[i]:=Lists[i+1];
       NumList:=NumList-1;
       ActiveList:=NumList-1;
       SetLength(Lists,NumList);
       PageControl2.Pages[n].Free;
       btnAddList.Enabled:=(NumList<MaxList);
    end;
  end;
end;

procedure Tf_obslist.Button1Click(Sender: TObject);
begin
  ShowHelp;
end;

procedure Tf_obslist.HourAngleComboChange(Sender: TObject);
var
  ha: double;
  buf: string;
begin
  buf := trim(HourAngleCombo.Text);
  if (buf = '') or (buf = '.') then
    exit;
  ha := StrToFloatDef(buf, -99);
  if ha < 0 then
  begin
    HourAngleCombo.ItemIndex := -1;
    HourAngleCombo.ItemIndex := 1;  // default 2.0
  end
  else if ha > 12 then
  begin
    HourAngleCombo.Text := '12.0';
  end;
  Refresh;
end;

procedure Tf_obslist.ButtonCloseClick(Sender: TObject);
begin
  Close;
end;

procedure Tf_obslist.LimitAirmassTonightChange(Sender: TObject);
var i: integer;
begin
  if LimitAirmassTonight.Checked then
    LimitAirmassNow.Checked := False;
  for i:=0 to NumList-1 do begin
    Lists[i].LimitAirmassTonight:=LimitAirmassTonight.Checked;
    Lists[i].LimitAirmassNow:=LimitAirmassNow.Checked;
    Lists[i].SetVisibleRows(i=(NumList-1));
  end;
end;

procedure Tf_obslist.LimitAirmassNowChange(Sender: TObject);
var i: integer;
begin
  if LimitAirmassNow.Checked then
    LimitAirmassTonight.Checked := False;
  RefreshTimer.Enabled := (LimitAirmassNow.Checked or LimitHourangleNow.Checked);
  for i:=0 to NumList-1 do begin
    Lists[i].LimitAirmassTonight:=LimitAirmassTonight.Checked;
    Lists[i].LimitAirmassNow:=LimitAirmassNow.Checked;
    Lists[i].SetVisibleRows(i=(NumList-1));
  end;
end;

procedure Tf_obslist.LimitHourangleTonightChange(Sender: TObject);
var i: integer;
begin
  if LimitHourangleTonight.Checked then
    LimitHourangleNow.Checked := False;
  for i:=0 to NumList-1 do begin
    Lists[i].LimitHourangleTonight:=LimitHourangleTonight.Checked;
    Lists[i].LimitHourangleNow:=LimitHourangleNow.Checked;
    Lists[i].SetVisibleRows(i=(NumList-1));
  end;
end;

procedure Tf_obslist.LimitHourangleNowChange(Sender: TObject);
var i: integer;
begin
  if LimitHourangleNow.Checked then
    LimitHourangleTonight.Checked := False;
  RefreshTimer.Enabled := (LimitAirmassNow.Checked or LimitHourangleNow.Checked);
  for i:=0 to NumList-1 do begin
    Lists[i].LimitHourangleTonight:=LimitHourangleTonight.Checked;
    Lists[i].LimitHourangleNow:=LimitHourangleNow.Checked;
    Lists[i].SetVisibleRows(i=(NumList-1));
  end;
end;

procedure Tf_obslist.SetBtnReload(btn: TPortableNetworkGraphic);
var i: integer;
begin
  FbtnReload.Assign(btn);
  for i:=0 to NumList-1 do begin
    Lists[i].ButtonLoad.Glyph.Assign(FbtnReload);
  end;
end;

procedure Tf_obslist.ListTitleChange(Sender: TObject);
begin
  if Sender is Tfr_obslist then begin
    TTabSheet(Tfr_obslist(Sender).Parent).Caption:=Tfr_obslist(Sender).Edit1.Text;
  end;
end;

procedure Tf_obslist.UpdObjLabel(Sender: TObject);
var i: integer;
begin
  FObjLabels.Clear;
  FObjLabels.Sorted := False;
  for i:=0 to NumList-1 do begin
    FObjLabels.AddStrings(Lists[i].ObjLabels);
  end;
  FObjLabels.Sorted := True;
  if Assigned(FObjLabelChange) then FObjLabelChange(self);
end;

procedure Tf_obslist.SetDefaultColor(value:TColor);
var i: integer;
begin
  if value<>FDefaultColor then begin
    for i:=0 to NumList-1 do begin
      if Lists[i].LabelColor=FDefaultColor then
        Lists[i].LabelColor:=value;
        Lists[i].UpdateLabels(nil,True);
    end;
    FDefaultColor:=value;
    Buttoncolor.Brush.Color:=Lists[ActiveList].LabelColor;
  end;
end;

end.
