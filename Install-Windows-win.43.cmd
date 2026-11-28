@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "T3_SETUP_PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
"%T3_SETUP_PS%" -NoLogo -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12;" ^
  "$base='https://raw.githubusercontent.com/WillyKitten/t3code-quota-ui-windows/e913e2fac3ca6bbbf016eb4eceacc49b1d27f79a';" ^
  "$name='T3Code-Beta-Quota-0.1.12-win.43-Windows-x64.zip'; $sha='84c9ca085e763086f4b4159124484d96bdf8bfa27d191fd165b8a8fed58f5c4a';" ^
  "$folder=Join-Path ([IO.Path]::GetTempPath()) ('t3-win43-setup-'+[guid]::NewGuid().ToString('N')); $rc=0;" ^
  "try { [void][IO.Directory]::CreateDirectory($folder); $zip=Join-Path $folder $name; $sumFile=Join-Path $folder 'SHA256SUMS.txt';" ^
  "Write-Host 'Downloading T3 Code (Beta) Windows x64 win.43...'; Invoke-WebRequest -UseBasicParsing ($base+'/SHA256SUMS.txt') -OutFile $sumFile; $rows=@(Get-Content -LiteralPath $sumFile | Where-Object {($_ -split '\s+',2)[1] -ceq $name});" ^
  "if($rows.Count -ne 1 -or ($rows[0] -split '\s+',2)[0] -ine $sha){throw 'The release checksum list does not match win.43.'};" ^
  "Invoke-WebRequest -UseBasicParsing ($base+'/'+$name) -OutFile $zip; if((Get-FileHash -Algorithm SHA256 -LiteralPath $zip).Hash -ine $sha){throw 'The downloaded ZIP failed SHA-256 verification.'};" ^
  "$pkg=Join-Path $folder 'package'; Expand-Archive -LiteralPath $zip -DestinationPath $pkg; $installer=Join-Path $pkg 'Beta.ps1';" ^
  "function CheckRelease { $lines = @(& $installer -Action Check 6>&1); $message=($lines -join [Environment]::NewLine).Trim(); Write-Host $message; return $message };" ^
  "$installed='Installed: v0.1.12-win.43.'; $state=CheckRelease; if($state -ne $installed) {" ^
  "if($state -notin @('Compatible: official Windows x64 T3 Code (Beta) 0.1.12.','Compatible: earlier community Beta; upgrade available.')){throw 'Unsupported T3 Code installation.'};" ^
  "$live=Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'Programs\t3code\T3 Code (Beta).exe';" ^
  "while(Get-Process -Name 'T3 Code (Beta)' -ErrorAction SilentlyContinue | Where-Object {!$_.Path -or $_.Path -ieq $live}){ [void](Read-Host 'Save your work and quit T3 Code (Beta) from the system tray, then press Enter to continue') };" ^
  "& $installer -Action Install; if((CheckRelease) -ne $installed){throw 'The final version check failed.'}; Write-Host 'You can now open T3 Code (Beta) from Start.' }" ^
  "} catch { [Console]::Error.WriteLine($_.Exception.Message); $rc=1 } finally {" ^
  "if(Test-Path -LiteralPath $folder){ $work=(Resolve-Path -LiteralPath $folder).ProviderPath; $tmp=(Resolve-Path -LiteralPath ([IO.Path]::GetTempPath())).ProviderPath.TrimEnd('\');" ^
  "if([IO.Path]::GetDirectoryName($work) -ieq $tmp -and [IO.Path]::GetFileName($work) -match '^t3-win43-setup-[0-9a-f]{32}$' -and !((Get-Item -LiteralPath $work).Attributes -band [IO.FileAttributes]::ReparsePoint)){Remove-Item -LiteralPath $work -Recurse -Force} } }; exit $rc"
set "T3_SETUP_RESULT=%ERRORLEVEL%"
if /I not "%~1"=="--no-pause" pause
exit /b %T3_SETUP_RESULT%
