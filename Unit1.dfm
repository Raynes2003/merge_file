object Form1: TForm1
  Left = 516
  Top = 180
  Caption = 'Form1'
  ClientHeight = 669
  ClientWidth = 954
  Color = clAzure
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poDesigned
  TextHeight = 15
  object btnLoadFile1: TButton
    Left = 192
    Top = 96
    Width = 97
    Height = 41
    Cursor = crHandPoint
    BiDiMode = bdLeftToRight
    Caption = #3648#3621#3639#3629#3585#3652#3615#3621#3660' 1'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentBiDiMode = False
    ParentFont = False
    TabOrder = 0
    OnClick = btnLoadFile1Click
  end
  object btnLoadFile2: TButton
    Left = 560
    Top = 96
    Width = 97
    Height = 41
    Cursor = crHandPoint
    Caption = #3648#3621#3639#3629#3585#3652#3615#3621#3660'2'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 1
    OnClick = btnLoadFile2Click
  end
  object chkFile1: TCheckListBox
    Left = 176
    Top = 143
    Width = 153
    Height = 179
    ItemHeight = 15
    TabOrder = 2
  end
  object chkFile2: TCheckListBox
    Left = 520
    Top = 143
    Width = 153
    Height = 179
    ItemHeight = 15
    TabOrder = 3
  end
  object btnMerge: TButton
    Left = 376
    Top = 200
    Width = 105
    Height = 41
    Cursor = crHandPoint
    Caption = 'Merge'
    TabOrder = 4
    OnClick = btnMergeClick
  end
  object gridOutput: TStringGrid
    Left = 264
    Top = 328
    Width = 361
    Height = 201
    ScrollBars = ssNone
    TabOrder = 5
  end
  object btnSave: TButton
    Left = 534
    Top = 552
    Width = 91
    Height = 41
    Cursor = crHandPoint
    Caption = #3610#3633#3609#3607#3638#3585#3652#3615#3621#3660
    TabOrder = 6
    OnClick = btnSaveClick
  end
  object OpenDialog1: TOpenDialog
    Left = 864
    Top = 472
  end
  object SaveDialog1: TSaveDialog
    Left = 848
    Top = 568
  end
end
