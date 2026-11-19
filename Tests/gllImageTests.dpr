(* Copyright (c) 2026 Ian Branch. All rights reserved.
 *
 * Use of this source code is governed by a BSD-style
 * license that can be found in the LICENSE file.
 *)

/// <summary>
///   DUnitX console runner for gllImage: the format-loader registry, TgllImageView and TgllDBImage.
/// </summary>
program gllImageTests;

{$APPTYPE CONSOLE}
{$STRONGLINKTYPES ON}

{$R *.res}

uses
  // FastMM5 FIRST, as the memory manager the per-test leak check measures ( GllDUnitX.SuiteRunner )
  FastMM5,
  System.SysUtils,
  Vcl.Themes,
  Vcl.Styles,
  DUnitX.TestFramework,
  GllDUnitX.SuiteRunner,
  gllImage.Consts in '..\Source\gllImage.Consts.pas',
  gllImage.Utils in '..\Source\gllImage.Utils.pas',
  gllImage.DragDrop in '..\Source\gllImage.DragDrop.pas',
  gllImage.View in '..\Source\gllImage.View.pas',
  gllImage.DB in '..\Source\gllImage.DB.pas',
  TestGllImage in 'TestGllImage.pas',
  gllImage.Skia in '..\Source\gllImage.Skia.pas',
  TestGllImageSkia in 'TestGllImageSkia.pas';

begin

  // A suite that puts a form or control on screen runs under the estate's VCL style (Ian, 2026-10-23), so the tests
  // meet the UI as it presents in use.  The .dproj embeds Windows Modern MountainMist; the lines below activate it.
  // TrySetStyle runs without its error dialog, which would hang an unattended run on a modal; a style that is
  // not linked stops the run with 251 (the runner-failed exit code) rather than letting it run unstyled.
  if not TStyleManager.TrySetStyle( 'Windows Modern MountainMist', False ) then
  begin
    System.Writeln( 'Windows Modern MountainMist VCL style is not linked into this runner - UI tests must run styled' );
    Halt( 251 );
  end;
  TStyleManager.UseParentPaintBuffers := True;

  try
    // A test that asserts nothing fails ( the default ), and string comparisons are case-sensitive unless a test asks
    // otherwise.
    Assert.IgnoreCaseDefault := False;
    // Every test is checked for memory leaks by GllDUnitX.SuiteRunner: DUnitX's command line ( an unknown option
    // exits 251 ), a warm-up pass, the measured pass under FastMM5 with the console and NUnit XML loggers ( the XML
    // path given as the unnamed argument, as test_run does, or by --xmlfile, when it carries a folder; otherwise
    // <exe name>-results.xml beside the exe ), then a re-run of each flagged test; only a leak that repeats counts.
    // Exit code: 0 all passed; n = failures + errors ( warm-up failures and
    // confirmed leaks included ), clamped to 249; 250 no tests found; 251 the runner raised.
    RunGllSuite( TGllSuiteOptions.Defaults );
    {$IFNDEF CI}
    if ( TDUnitX.Options.ExitBehavior = TDUnitXExitBehavior.Pause ) then
    begin
      Write( 'Done, press Enter to continue.' );
      Readln;
    end;
    {$ENDIF}
  except
    on E: Exception do
    begin
      Writeln( 'Runner error  : ', E.ClassName, ': ', E.Message );
      ExitCode := 251;
    end;
  end;
end.
