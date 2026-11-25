# Installing this Windows release

Use the released Windows x64 ZIP linked from README.md. The versioned Windows installer ZIP includes changes.bin and the pinned relay. Its download link is in README.md and the release notes.

1. Download the versioned Windows installer ZIP into a local working folder. Compare its SHA-256 with SHA256SUMS.txt from the same repository tag. Extract the complete ZIP.
2. In the extracted folder run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Beta.ps1 -Action Check`. Stop on a nonzero exit code. Report the unsupported installation if the fingerprints differ.
3. If installation or upgrade was requested and the check is compatible, let the user save work and quit T3 Code (Beta) from the tray if it is running. Run the same command with `-Action Install`, then with `-Action Check`. A successful final check prints `Installed: readable-details release.` If that was the initial state, the requested version is already installed.
4. For an explicit restore, run `-Action Restore` and then `-Action Check`. The expected result is the compatible original Beta. Existing user projects and provider accounts belong to the user's T3 data directory.
