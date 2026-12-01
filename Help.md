# gllImage — Help & Troubleshooting

Building, deploying, and the things that look wrong and are not.  For how to use the controls, see [Users Guide.md](Users%20Guide.md).

**Delphi 13 (RAD Studio 37.0), Win32 and Win64, VCL.**

---

## 1. What is where

| Path | What |
|---|---|
| `Source\gllImage.View.pas` | `TgllCustomImageView` (all the viewing) and `TgllImageView` |
| `Source\gllImage.DB.pas` | `TgllDBImage`: the data link on top of the viewer |
| `Source\gllImage.Utils.pas` | Format detection, loading, rotate / flip / thumbnail / print, the loader registry |
| `Source\gllImage.DragDrop.pas` | OLE drag and drop: the drop target (real and virtual files), the drop source and the drag-out helpers |
| `Source\gllImage.Consts.pas` | Resource strings and constants |
| `Source\gllImage.Skia.pas` | The optional Skia renderer for `RenderMode = rmSkia` (`TgllSkiaImageRenderer`); registers itself when linked |
| `Source\gllImage.Register.pas` + `.dcr` | Palette registration and icons (design-time only) |
| `Packages\gllImageR` / `gllImageSkiaR` / `gllImageD` | Runtime, optional Skia renderer, and design-time packages; `gllImage.groupproj` builds all three, the tests and the demo |
| `Tests\gllImageTests` | DUnitX suite (console runner, every test checked for memory leaks under FastMM5; results in `gllImageTests-results.xml`) |
| `Demo\gllImageDemo` | Both controls side by side, with `Sample-Landscape.jxl` (lossy) and `Sample-Portrait.jxl` (lossless) |

## 2. Building

- Build the packages in all four modes (Win32 / Win64 × Debug / Release), runtime before design-time, Release last.  The group project lists them in that order and makes `gllImageD` depend on `gllImageR`.
- Outputs follow the estate standard: BPL / DCP in `$(BDSCOMMONDIR)\Bpl|Dcp\<Platform>` (Release) and `...\<Platform>\Debug`; DCUs project-local.
- `gllImageR` **requires `LibJxl`**, the package of [libjxl-delphi](https://github.com/ijbranch/libjxl-delphi); build it first if its DCP is missing (`E2202 Required package 'LibJxl' not found`).
- An application compiling the source needs **both** gllImage's `Source` folder and libjxl-delphi's `Source` folder on its search path.
- **`gllImageSkiaR` requires `gllImageR`, `Skia.Package.RTL` and `Skia.Package.VCL`**, so build `gllImageR` in Release first: a Debug build of `gllImageSkiaR` resolves `gllImageR` from the shared Release DCP, and a stale one gives `E2003 Undeclared identifier: 'TgllImageRenderer'`.  The Skia packages are RAD Studio's bundled ones until the gllSkia4Delphi switch-over, then the fork's.  `gllImageR` stays free of Skia: only applications that set `RenderMode = rmSkia` link `gllImage.Skia`.
- **The tests and the demo look for libjxl-delphi at `D:\gllLibJxl\delphi`** (search path, and the post-build step that runs its `CopyJxlDlls.ps1`).  With it elsewhere, change both in `Tests\gllImageTests.dproj` and `Demo\gllImageDemo.dproj`.
- Install `gllImageD` from `bin64\bds.exe` only.  If a form reports `Class TgllDBImage not found`, the package is not installed: **never click Ignore** (saving would remove the control from the `.dfm`).

## 3. Deploying: `jxl.dll`

The JPEG XL binding loads `jxl.dll` (or upstream's `jxl.dll` + `jxl_threads.dll` + `jxl_cms.dll`) **only when a JPEG XL is decoded or encoded**.  Without it every other format works, and a JPEG XL fails with a load error in `LastError`.  libjxl-delphi's `CopyJxlDlls.ps1 -Platform Win64 -OutputDir <exe folder>` copies the right DLLs and checks them; the tests and the demo run it as a post-build step.

**`sk4d.dll`, for `RenderMode = rmSkia`.**  An application that links `gllImage.Skia` loads `sk4d.dll` when it starts (Skia binds it in its units' initialisation), so it must be beside the exe, of the exe's bitness, and match the Skia units it was compiled against; on this PC every copy is gllSkia4Delphi's, which serves both RAD's and the fork's units.  The test runner copies `$(BDS)\Redist\<Platform>\sk4d.dll` after building ( the fork's DLL since 2026-10-21; a RAD Studio update puts RAD's older copy back there ).  Since 2026-10-22 the `Skia.Package.*` this package requires are gllSkia4Delphi's ( RAD's bundled Skia is quarantined ), so build that fork's packages before `gllImageSkiaR`.

## 4. Things that look wrong and are not

- **`RenderMode = rmSkia` looks exactly like `rmNormal`.**  Either `gllImage.Skia` is not linked (a debugger's Event Log shows "gllImage: RenderMode is rmSkia, but gllImage.Skia is not linked" once), the picture is shown at exactly 100%, or it is one Skia leaves to `StretchDraw`: a metafile, an icon, an animated GIF or colour-keyed transparency.

- **`Stretch` and `Proportional` are never written to a `.dfm`.**  They are `TDBImage` compatibility: reading an old form maps them onto `ShrinkToFit`, `ZoomToFit` and `MaintainAspectRatio`, which are what gets saved.
- **A rotated or flipped JPEG is re-encoded.**  Changing pixels needs a new encode; the format and its settings are kept, but a lossy format loses a little each time.  PNG and BMP are lossless.  A decoded JPEG XL does not know how its file was encoded, so it is re-encoded at libjxl's default (distance 1.0, visually lossless).
- **`ZoomFactor` changes when you zoom a fitted picture.**  Zooming leaves fit mode at the scale shown, so the next step starts from what is on screen.
- **Setting `Picture` on a `TgllDBImage` marks the record modified.**  That is how a change reaches the field.  For a display-only turn (an EXIF orientation, say) set `Rotation`, never rotate `Picture`.
- **`LoadFromFile` on `TgllDBImage` leaves the record in edit.**  The field holds the file's bytes; **Post** stores them.  It no longer re-encodes them on Post (it did until 2026-10-19).
- **A dropped virtual file has a temporary name.**  An e-mail attachment or an image from a browser exists only in the program it came from, so the control writes it to `%TEMP%\gllImage\{GUID}\` for the length of the drop and deletes it afterwards.  An `OnFilesDropped` handler that keeps a file must copy it.
- **A dragged-out picture's file stays in `%TEMP%\gllImage` until the next drag-out or the control is freed.**  A drop target (Explorer among them) may copy it after the drag has ended, on a thread of its own.
- **Only one OLE drop target per window.**  With `EnableDragDrop` on, the control registers its own; a form that puts another drop-target component on the control (gllDragAndDrop's `TDropFileTarget` / `TDropComboTarget`, say) must set `EnableDragDrop := False`, or whichever registers first wins.  In the designer the control registers none.  The registration is revoked when the control's window is destroyed, however that happens ( since 1.0.1 also when its parent form is freed, which destroys the window without the VCL's `DestroyWnd`; before, OLE kept the drop target alive ).
- **TIFF without GraphicEx.**  The optional GraphicEx support was removed; TIFF decodes through the VCL's `TWICImage` (Windows Imaging Component).

## 5. Tests

`Tests\gllImageTests` (DUnitX, Win64 Release console, `FailsOnNoAsserts`): the loader registry, the viewer (load, read-only, flips and rotation keeping their format, pan limits centred / uncentred / rotated / fitted, zoom from fit, `Stretch` / `Proportional`, a real `WM_DROPFILES`, the drop rules and drag-out file, `.jxl` saving), OLE drag and drop (the shell's data object for a real file, virtual files from an HGLOBAL and a stream with safe unique names, the drop target refusing or handing over a file that exists only during the drop, safe file names), the data link (load from the field, edit / modify / Post, read-only, the old header, byte-exact `LoadFromFile`, a JPEG XL round trip, the `TGDBImage` alias, drag-out of the field's bytes and of an unposted flip) and format detection, and `TestGllImageSkia` for `RenderMode` (the default, which pictures Skia takes, the 1:1 decline, 1-px stripes shrunk 4:1 and 13:1 coming out mid-grey with Skia where `StretchDraw` keeps whole columns, the fallback without a renderer drawing byte-for-byte as normal, and no stale picture after a change).  The JPEG XL tests need `jxl.dll` beside the runner, and the Skia tests `sk4d.dll` (the post-build step copies it).  Every behaviour fix is mutation-checked: the fix was reverted and the suite shown to fail.
