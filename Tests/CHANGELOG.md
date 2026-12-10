# Changelog

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

> The change record of the `gllImageTests` test suite (`Tests`).  Kept beside the suite since 2026-10-25 (Ian: "every
> test suite should have its own change log"); test-only entries recorded before that in the repository's
> `CHANGELOG.md` were moved here the same day.  Product changes, including those that change a product unit together
> with its tests, stay in the repository's `CHANGELOG.md`.

## [In-Service]

### Added

- (2026-10-25) **This change log** — `CHANGELOG.md`.  The suite's own record, per the estate rule that every test
  suite has one; test-only history moved in from `..\CHANGELOG.md` ( 1 entry ).

### Changed
- (2026-12-10) **Range and overflow checks on in Release** — `gllImageTests.dproj`.  Release builds now raise `ERangeError` / `EIntOverflow` where an out-of-range index or an integer overflow used to give a silently wrong value; code that relies on wrap-round keeps its own local `{$R-}` / `{$Q-}`.  **Why:** Ian, 2026-12-10: fail fast on our own bugs, applied to the forks our applications link ( `delphi-build.md`, Range and overflow checks in Release ).
- (2026-12-08) **Appearance: back to the Aqua Light Slate style** — `gllImageTests.dproj`, `gllImageTests.dpr`.  `gllImageTests` runs in the `Aqua Light Slate` VCL style again, in place of `Windows Modern MountainMist` ( Ian, 2026-12-08: every project, library, package and fork returns to Aqua Light Slate ).  The `.dproj` embeds the style and the `.dpr` selects it; the docs name it.

- (2026-11-19) **The runner checks every test for memory leaks under FastMM5** (Ian) — `gllImageTests.dpr`, `gllImageTests.dproj`, `TestGllImage.pas`.  `FastMM5` is first in the uses clause and the hand-written runner is replaced by `GllDUnitX.SuiteRunner.RunGllSuite` ( `D:\gllDUnitX\Source\Gll` added to the unit search path ): a warm-up pass, the measured pass with a per-test leak check, a re-run of each flagged test ( only a leak that repeats counts ), and the GITLAK exit codes ( 0; n failures + errors + confirmed leaks, clamped at 249; 250 no tests; 251 the runner raised, where the old runner exited 1 for every failure ).  Kept: the Windows Modern MountainMist style or exit 251, `FailsOnNoAsserts`, `Assert.IgnoreCaseDefault := False`, the results file `<exe name>-results.xml` beside the exe, the `--exit:pause` prompt ( now outside CI only ).  Two confirmed leaks, both test-side, fixed: `TearDown` now clears `TTestDragDrop.FFolder` and `TTestImageView.FDropped`, which the next `Setup` or drop used to release.  50 of 50 pass.
- (2026-11-11) **Appearance: the Windows Modern MountainMist style** — `gllImageTests.dproj`, `gllImageTests.dpr`.  The runner `gllImageTests` embeds and activates the `Windows Modern MountainMist` VCL style in place of `Aqua Light Slate` ( Ian, 2026-11-11: every `.exe` project uses it ), and the tests that name the suite's style name the new one.
- (2026-10-26) **Unit-scope names in every `uses` clause** — `TestGllImage.pas`.  2 scoped names respelt as the unit declares itself; generated code is byte-identical in every mode built.  **Why:** Ian, 2026-10-26: "all the gll* forks are our own code because they have all been modified to suite our needs/preferences/standards".
- (2026-10-23) The test suite now runs under the Aqua Light Slate VCL style — `gllImageTests.dpr`, `gllImageTests.dproj`.  The view tests parent a `TgllImageView` to a form and paint it, and Ian's rule (2026-10-23) is that any test producing UI uses the style "to ensure that all UI presents properly and completely".  The `.dproj` embeds the style and the runner activates it with `TStyleManager.TrySetStyle` before any form exists.  All 50 tests pass on Win64 and Win32 with no test changed.  The runner calls `TrySetStyle` without its error dialog and, when the style is not linked, prints one line and stops with exit code 251 (the runner-failed code), so it can neither hang on a modal nor run unstyled; a scratch build without the style proved it.
