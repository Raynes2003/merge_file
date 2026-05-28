unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.CheckLst, Math,
  Vcl.Grids, Data.Win.ADODB, Data.DB;

type
  TForm1 = class(TForm)
    btnLoadFile1: TButton;
    btnLoadFile2: TButton;
    OpenDialog1: TOpenDialog;
    chkFile1: TCheckListBox;
    chkFile2: TCheckListBox;
    btnMerge: TButton;
    gridOutput: TStringGrid;
    btnSave: TButton;
    SaveDialog1: TSaveDialog;
    procedure btnLoadFile1Click(Sender: TObject);
    procedure btnLoadFile2Click(Sender: TObject);
    procedure btnMergeClick(Sender: TObject);
    procedure btnSaveClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    procedure ReadXLSX(const FileName: String; Output: TStringList);
  end;

var
  Form1: TForm1;
  DataFile1: TStringList;
  DataFile2: TStringList;

implementation

{$R *.dfm}
procedure TForm1.ReadXLSX(const FileName: String; Output: TStringList);
var
  Conn: TADOConnection;
  Query: TADOQuery;
  Tables: TStringList;
  i: Integer;
  Line, SheetName: String;
begin
  Conn := TADOConnection.Create(nil);
  Query := TADOQuery.Create(nil);
  Tables := TStringList.Create;
  try
    Conn.ConnectionString :=
      'Provider=Microsoft.ACE.OLEDB.12.0;' +
      'Data Source=' + FileName + ';' +
      'Extended Properties="Excel 12.0 Xml;HDR=YES;IMEX=1"';
    Conn.LoginPrompt := False;
    Conn.Open;

    Query.Connection := Conn;

    // ดึงชื่อ Sheet แรก
    Conn.GetTableNames(Tables);
    if Tables.Count = 0 then Exit;
    SheetName := Tables[0];

    Query.SQL.Text := 'SELECT * FROM [' + SheetName + ']';
    Query.Open;

    // Header Row
    Line := '';
    for i := 0 to Query.FieldCount - 1 do
    begin
      if i > 0 then Line := Line + ',';
      Line := Line + Query.Fields[i].FieldName;
    end;
    Output.Add(Line);

    // Data Rows
    while not Query.Eof do
    begin
      Line := '';
      for i := 0 to Query.FieldCount - 1 do
      begin
        if i > 0 then Line := Line + ',';
        Line := Line + Query.Fields[i].AsString;
      end;
      Output.Add(Line);
      Query.Next;
    end;

  finally
    Tables.Free;
    Query.Free;
    Conn.Free;
  end;
end;

procedure TForm1.btnLoadFile1Click(Sender: TObject);
var
  HeaderRow: TStringList;
  i: Integer;
  Ext: String;
begin
  OpenDialog1.Filter := 'All Support|*.csv;*.txt;*.xlsx|CSV|*.csv|Text|*.txt|Excel|*.xlsx';

  if OpenDialog1.Execute then
  begin
    if DataFile1 = nil then
      DataFile1 := TStringList.Create;
    DataFile1.Clear;

    // เช็คนามสกุลไฟล์
    Ext := LowerCase(ExtractFileExt(OpenDialog1.FileName));

    if Ext = '.xlsx' then
      ReadXLSX(OpenDialog1.FileName, DataFile1)
    else
      DataFile1.LoadFromFile(OpenDialog1.FileName, TEncoding.UTF8);

    HeaderRow := TStringList.Create;
    HeaderRow.Delimiter := ',';
    HeaderRow.StrictDelimiter := True;
    try
      HeaderRow.DelimitedText := DataFile1[0];
      chkFile1.Clear;
      for i := 0 to HeaderRow.Count - 1 do
        chkFile1.Items.Add(HeaderRow[i]);
    finally
      HeaderRow.Free;
    end;
  end;
end;


procedure TForm1.btnLoadFile2Click(Sender: TObject);
var
  HeaderRow: TStringList;
  i: Integer;
  Ext: String;
begin
  OpenDialog1.Filter := 'All Support|*.csv;*.txt;*.xlsx|CSV|*.csv|Text|*.txt|Excel|*.xlsx';

  if OpenDialog1.Execute then
  begin
    if DataFile2 = nil then
      DataFile2 := TStringList.Create;
    DataFile2.Clear;

    // เช็คนามสกุลไฟล์
    Ext := LowerCase(ExtractFileExt(OpenDialog1.FileName));

    if Ext = '.xlsx' then
      ReadXLSX(OpenDialog1.FileName, DataFile2)
    else
      DataFile2.LoadFromFile(OpenDialog1.FileName, TEncoding.UTF8);

    HeaderRow := TStringList.Create;
    HeaderRow.Delimiter := ',';
    HeaderRow.StrictDelimiter := True;
    try
      HeaderRow.DelimitedText := DataFile2[0];
      chkFile2.Clear;
      for i := 0 to HeaderRow.Count - 1 do
        chkFile2.Items.Add(HeaderRow[i]);
    finally
      HeaderRow.Free;
    end;
  end;
end;

procedure TForm1.btnMergeClick(Sender: TObject);
var
  i, j, ColIndex: Integer;
  SelectedFields: TStringList;
  HeaderRow1, HeaderRow2, DataRow: TStringList;
begin
  SelectedFields := TStringList.Create;
  HeaderRow1 := TStringList.Create;
  HeaderRow2 := TStringList.Create;
  DataRow := TStringList.Create;
  HeaderRow1.Delimiter := ',';
  HeaderRow1.StrictDelimiter := True;
  HeaderRow2.Delimiter := ',';
  HeaderRow2.StrictDelimiter := True;
  DataRow.Delimiter := ',';
  DataRow.StrictDelimiter := True;

  try
    // เก็บฟิลด์ที่เลือกพร้อมบอกว่ามาจากไฟล์ไหน
    for i := 0 to chkFile1.Count - 1 do
      if chkFile1.Checked[i] then
        SelectedFields.Add('1|' + chkFile1.Items[i]);

    for i := 0 to chkFile2.Count - 1 do
      if chkFile2.Checked[i] then
        SelectedFields.Add('2|' + chkFile2.Items[i]);

    // อ่าน Header ทั้งสองไฟล์
    HeaderRow1.DelimitedText := DataFile1[0];
    HeaderRow2.DelimitedText := DataFile2[0];

    // ตั้งค่า Grid
    gridOutput.ColCount := SelectedFields.Count;
    gridOutput.RowCount := Max(DataFile1.Count, DataFile2.Count);
    gridOutput.FixedRows := 1;

    // ใส่ Header ใน Grid แถวแรก
    for i := 0 to SelectedFields.Count - 1 do
    begin
      var Parts := SelectedFields[i].Split(['|']);
      gridOutput.Cells[i, 0] := Parts[1];
    end;

    // ใส่ข้อมูลใน Grid
    for j := 1 to Max(DataFile1.Count, DataFile2.Count) - 1 do
    begin
      for i := 0 to SelectedFields.Count - 1 do
      begin
        var Parts := SelectedFields[i].Split(['|']);
        var FileNum := Parts[0];
        var FieldName := Parts[1];

        DataRow.Clear;

        if FileNum = '1' then
        begin
          if j < DataFile1.Count then
          begin
            DataRow.DelimitedText := DataFile1[j];
            ColIndex := HeaderRow1.IndexOf(FieldName);
            if ColIndex >= 0 then
              gridOutput.Cells[i, j] := DataRow[ColIndex];
          end;
        end
        else
        begin
          if j < DataFile2.Count then
          begin
            DataRow.DelimitedText := DataFile2[j];
            ColIndex := HeaderRow2.IndexOf(FieldName);
            if ColIndex >= 0 then
              gridOutput.Cells[i, j] := DataRow[ColIndex];
          end;
        end;
      end;
    end;

  finally
    SelectedFields.Free;
    HeaderRow1.Free;
    HeaderRow2.Free;
    DataRow.Free;
  end;
end;

procedure TForm1.btnSaveClick(Sender: TObject);
var
  OutputList: TStringList;
  Row, Line: String;
  i, j: Integer;
begin
  SaveDialog1.Filter := 'CSV Files|*.csv';
  SaveDialog1.DefaultExt := 'csv';
  if SaveDialog1.Execute then
  begin
    OutputList := TStringList.Create;
    try
      // บันทึก Header แถวแรก
      Line := '';
      for i := 0 to gridOutput.ColCount - 1 do
      begin
        if i > 0 then Line := Line + ',';
        Line := Line + gridOutput.Cells[i, 0];
      end;
      OutputList.Add(Line);
      // บันทึกข้อมูลแต่ละแถว
      for j := 1 to gridOutput.RowCount - 1 do
      begin
        Line := '';
        for i := 0 to gridOutput.ColCount - 1 do
        begin
          if i > 0 then Line := Line + ',';
          Line := Line + gridOutput.Cells[i, j];
        end;
        OutputList.Add(Line);
      end;
      // Save ลงไฟล์
      OutputList.SaveToFile(SaveDialog1.FileName, TEncoding.UTF8);
      ShowMessage('บันทึกไฟล์สำเร็จ!');
    finally
      OutputList.Free;
    end;
  end;
end;
end.
