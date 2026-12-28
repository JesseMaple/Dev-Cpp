unit ModernUI;

{
  Fluent Light appearance for Embarcadero Dev-C++.

  The theme is derived from the stock Flat UI Light VCL style at runtime so
  the project keeps its existing style distribution and does not require a
  binary .vsf file to be checked in. All other built-in styles stay available.
}

interface

uses
  Winapi.Windows, System.SysUtils, System.Types, System.Classes,
  System.UITypes, Vcl.Graphics, Vcl.Controls, Vcl.ComCtrls, Vcl.Themes;

const
  FluentLightStyleName = 'Fluent Light';
  FluentLightStyleIndex = 9;
  FluentLightFallbackStyleIndex = 1; // Windows10
  FluentLightPreviewImageIndex = 7;  // Flat UI Light preview image

  { TColor stores $00BBGGRR, so these constants look reversed in RGB terms. }
  FluentAccentColor        = TColor($00EB6325); // #2563EB
  FluentAccentPressedColor = TColor($00D84E1D); // #1D4ED8
  FluentCanvasColor        = TColor($00FBF7F4); // #F4F7FB
  FluentSurfaceColor       = TColor($00FFFFFF); // #FFFFFF
  FluentBorderColor        = TColor($00EEE4DC); // #DCE4EE
  FluentTextColor          = TColor($003A2A1C); // #1C2A3A
  FluentMutedTextColor     = TColor($00826F5F); // #5F6F82
  FluentControlColor       = TColor($00FFF1E8); // #E8F1FF
  FluentDisabledColor      = TColor($00F7F2EE); // #EEF2F7
  FluentGridColor          = TColor($00F3ECE6); // #E6ECF3
  FluentCloseHotColor      = TColor($00E8E8FD); // #FDE8E8
  FluentCloseGlyphColor    = TColor($008B7464); // #64748B
  FluentDangerColor        = TColor($003B41C2); // #C2413B

{ Creates and registers Fluent Light from the stock light VCL style.
  Safe to call repeatedly. Returns False when the source style is unavailable. }
function EnsureFluentLightStyle: Boolean;

{ True only while Fluent Light is the active VCL style. }
function IsFluentLightActive: Boolean;

{ Returns the usable style index, falling back to Windows10 if Fluent Light
  cannot be derived from the styles compiled into the application. }
function EffectiveStyleIndex(StyleIndex: Integer): Integer;

{ Maps the Fluent Light index to the existing Flat UI Light preview image. }
function StylePreviewIndex(StyleIndex: Integer): Integer;

{ Draws an editor tab and returns the hit rectangle of its close button. }
procedure DrawFluentEditorTab(Control: TPageControl; const ARect: TRect;
  Active, CloseIsHot: Boolean; const Caption: string; out ACloseRect: TRect);

implementation

uses
  System.IOUtils, Vcl.Styles, Vcl.Styles.Ext, Vcl.Styles.Utils;

procedure SetFluentPalette(Style: TCustomStyleExt);
begin
  // Surfaces and structure
  Style.SetStyleColor(scWindow, FluentSurfaceColor);
  Style.SetStyleColor(scPanel, FluentSurfaceColor);
  Style.SetStyleColor(scPanelDisabled, FluentCanvasColor);
  Style.SetStyleColor(scGenericBackground, FluentCanvasColor);
  Style.SetStyleColor(scGenericGradientBase, FluentCanvasColor);
  Style.SetStyleColor(scGenericGradientEnd, FluentCanvasColor);
  Style.SetStyleColor(scToolBarGradientBase, FluentCanvasColor);
  Style.SetStyleColor(scToolBarGradientEnd, FluentCanvasColor);
  Style.SetStyleColor(scBorder, FluentBorderColor);
  Style.SetStyleColor(scGrid, FluentGridColor);
  Style.SetStyleColor(scSplitter, FluentGridColor);

  // Lists and editable controls
  Style.SetStyleColor(scListBox, FluentSurfaceColor);
  Style.SetStyleColor(scListBoxDisabled, FluentDisabledColor);
  Style.SetStyleColor(scListView, FluentSurfaceColor);
  Style.SetStyleColor(scTreeView, FluentSurfaceColor);
  Style.SetStyleColor(scEdit, FluentSurfaceColor);
  Style.SetStyleColor(scEditDisabled, FluentDisabledColor);
  Style.SetStyleColor(scComboBox, FluentSurfaceColor);
  Style.SetStyleColor(scComboBoxDisabled, FluentDisabledColor);

  // Buttons
  Style.SetStyleColor(scButtonNormal, FluentSurfaceColor);
  Style.SetStyleColor(scButtonHot, FluentControlColor);
  Style.SetStyleColor(scButtonPressed, FluentControlColor);
  Style.SetStyleColor(scButtonFocused, FluentControlColor);
  Style.SetStyleColor(scButtonDisabled, FluentDisabledColor);

  // Text
  Style.SetStyleFontColor(sfWindowTextNormal, FluentTextColor);
  Style.SetStyleFontColor(sfWindowTextDisabled, FluentMutedTextColor);
  Style.SetStyleFontColor(sfButtonTextNormal, FluentTextColor);
  Style.SetStyleFontColor(sfButtonTextHot, FluentAccentPressedColor);
  Style.SetStyleFontColor(sfButtonTextPressed, FluentAccentPressedColor);
  Style.SetStyleFontColor(sfButtonTextFocused, FluentTextColor);
  Style.SetStyleFontColor(sfButtonTextDisabled, FluentMutedTextColor);
  Style.SetStyleFontColor(sfTabTextActiveNormal, FluentTextColor);
  Style.SetStyleFontColor(sfTabTextActiveHot, FluentAccentPressedColor);
  Style.SetStyleFontColor(sfTabTextInactiveNormal, FluentMutedTextColor);
  Style.SetStyleFontColor(sfTabTextInactiveHot, FluentTextColor);
  Style.SetStyleFontColor(sfMenuItemTextNormal, FluentTextColor);
  Style.SetStyleFontColor(sfMenuItemTextHot, FluentAccentPressedColor);
  Style.SetStyleFontColor(sfPopupMenuItemTextNormal, FluentTextColor);
  Style.SetStyleFontColor(sfPopupMenuItemTextSelected, FluentAccentPressedColor);
  Style.SetStyleFontColor(sfCheckBoxTextNormal, FluentTextColor);
  Style.SetStyleFontColor(sfRadioButtonTextNormal, FluentTextColor);
  Style.SetStyleFontColor(sfGroupBoxTextNormal, FluentTextColor);
  Style.SetStyleFontColor(sfTextLabelNormal, FluentTextColor);
end;

function EnsureFluentLightStyle: Boolean;
var
  Style: TVclStylesUtils;
  StyleInfo: TStyleInfo;
  BaseStyleName: string;
  TempFile: string;
begin
  if TStyleManager.StyleLoaded(FluentLightStyleName) then
    Exit(True);

  // Accessing StyleNames makes the linker register all compiled-in VCL styles.
  // Flat UI Light is already light (including non-client areas); Windows10 is
  // the compatibility fallback used by the rest of this fork.
  BaseStyleName := 'Flat UI Light';
  if not TStyleManager.StyleLoaded(BaseStyleName) then
    TStyleManager.StyleNames;
  if not TStyleManager.StyleLoaded(BaseStyleName) then
  begin
    BaseStyleName := 'Windows10';
    if not TStyleManager.StyleLoaded(BaseStyleName) then
      Exit(False);
  end;

  Result := False;
  TempFile := TPath.Combine(TPath.GetTempPath,
    'devcpp-fluent-light-' + IntToHex(GetCurrentProcessId, 8) + '.vsf');

  try
    Style := TVclStylesUtils.Create(BaseStyleName, True);
    try
      StyleInfo := Style.StyleExt.StyleInfo;
      StyleInfo.Name := FluentLightStyleName;
      StyleInfo.Author := 'Dev-C++';
      StyleInfo.AuthorEMail := '';
      StyleInfo.AuthorURL := '';
      StyleInfo.Version := '1.0';
      Style.StyleExt.StyleInfo := StyleInfo;

      SetFluentPalette(Style.StyleExt);
      Style.ApplyChanges;
      Style.SaveToFile(TempFile);
    finally
      Style.Free;
    end;

    if FileExists(TempFile) then
    begin
      TStyleManager.LoadFromFile(TempFile);
      Result := TStyleManager.StyleLoaded(FluentLightStyleName);
    end;
  except
    // An appearance enhancement must never prevent the IDE from starting.
    Result := False;
  end;

  if FileExists(TempFile) then
    System.SysUtils.DeleteFile(TempFile);
end;

function IsFluentLightActive: Boolean;
begin
  Result := False;
  if not StyleServices.Enabled then
    Exit;
  if TStyleManager.ActiveStyle = nil then
    Exit;
  Result := SameText(TStyleManager.ActiveStyle.Name, FluentLightStyleName);
end;

function EffectiveStyleIndex(StyleIndex: Integer): Integer;
begin
  if (StyleIndex = FluentLightStyleIndex) and not EnsureFluentLightStyle then
    Result := FluentLightFallbackStyleIndex
  else
    Result := StyleIndex;
end;

function StylePreviewIndex(StyleIndex: Integer): Integer;
begin
  if StyleIndex = FluentLightStyleIndex then
    Result := FluentLightPreviewImageIndex
  else
    Result := StyleIndex;
end;

procedure DrawFluentEditorTab(Control: TPageControl; const ARect: TRect;
  Active, CloseIsHot: Boolean; const Caption: string; out ACloseRect: TRect);
var
  Canvas: TCanvas;
  TextRect: TRect;
  LeftX, RightX, TopY, BottomY, CloseSize, Dpi: Integer;

  function Px(Value: Integer): Integer;
  begin
    Result := MulDiv(Value, Dpi, 96);
  end;

begin
  Canvas := Control.Canvas;
  Dpi := GetDeviceCaps(Canvas.Handle, LOGPIXELSY);
  if Dpi <= 0 then
    Dpi := 96;
  CloseSize := Px(18);

  // The tab strip is deliberately quiet; only the active tab gets a surface.
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := FluentCanvasColor;
  Canvas.Pen.Style := psClear;
  Canvas.FillRect(ARect);

  if Active then
  begin
    Canvas.Brush.Color := FluentSurfaceColor;
    Canvas.Pen.Style := psClear;
    Canvas.RoundRect(ARect.Left + Px(1), ARect.Top + Px(5),
      ARect.Right - Px(1), ARect.Bottom + Px(10), Px(12), Px(12));
  end;

  // One-pixel separator, with a short accent indicator under the active tab.
  Canvas.Pen.Style := psSolid;
  Canvas.Pen.Width := 1;
  Canvas.Pen.Color := FluentBorderColor;
  Canvas.MoveTo(ARect.Left, ARect.Bottom - Px(1));
  Canvas.LineTo(ARect.Right, ARect.Bottom - Px(1));
  if Active then
  begin
    Canvas.Pen.Style := psClear;
    Canvas.Brush.Color := FluentAccentColor;
    Canvas.FillRect(Rect(ARect.Left + Px(12), ARect.Bottom - Px(3),
      ARect.Right - Px(12), ARect.Bottom));
  end;

  ACloseRect := Rect(ARect.Right - Px(7) - CloseSize,
    ARect.Top + (ARect.Height - CloseSize) div 2,
    ARect.Right - Px(7),
    ARect.Top + (ARect.Height + CloseSize) div 2);

  if CloseIsHot then
  begin
    Canvas.Brush.Color := FluentCloseHotColor;
    Canvas.Pen.Style := psClear;
    Canvas.RoundRect(ACloseRect, Px(6), Px(6));
  end;

  Canvas.Pen.Style := psSolid;
  Canvas.Pen.Width := 1;
  if CloseIsHot then
    Canvas.Pen.Color := FluentDangerColor
  else
    Canvas.Pen.Color := FluentCloseGlyphColor;
  LeftX := ACloseRect.Left + Px(5);
  RightX := ACloseRect.Right - Px(5);
  TopY := ACloseRect.Top + Px(5);
  BottomY := ACloseRect.Bottom - Px(5);
  Canvas.MoveTo(LeftX, TopY);
  Canvas.LineTo(RightX, BottomY);
  Canvas.MoveTo(LeftX, BottomY);
  Canvas.LineTo(RightX, TopY);

  // Caption sits between the rounded edge and the close button.
  Canvas.Font.Assign(Control.Font);
  Canvas.Font.Style := [];
  if Active then
    Canvas.Font.Color := FluentTextColor
  else
    Canvas.Font.Color := FluentMutedTextColor;
  SetBkMode(Canvas.Handle, TRANSPARENT);
  TextRect := Rect(ARect.Left + Px(12), ARect.Top + Px(2),
    ACloseRect.Left - Px(5), ARect.Bottom - Px(2));
  DrawText(Canvas.Handle, PChar(Caption), Length(Caption), TextRect,
    DT_SINGLELINE or DT_VCENTER or DT_LEFT or DT_END_ELLIPSIS or DT_NOPREFIX);
end;

end.
