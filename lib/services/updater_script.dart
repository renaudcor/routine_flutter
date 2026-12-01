String windowsUpdateBatch({
  required int pid,
  required String sourceDir,
  required String destDir,
  required String exePath,
}) {
  return '''
@echo off
setlocal
timeout /t 1 /nobreak >nul
taskkill /F /PID $pid /T >nul 2>&1
timeout /t 1 /nobreak >nul
robocopy "$sourceDir" "$destDir" /E /IS /IT /NFL /NDL /NJH /NJS /nc /ns /np /R:2 /W:1
if errorlevel 8 exit /b 1
start "" "$exePath"
''';
}

String windowsHiddenCmdLauncher(String cmdPath) {
  final escaped = cmdPath.replaceAll('"', '""');
  return '''
Set sh = CreateObject("Wscript.Shell")
sh.Run "cmd.exe /c ""$escaped""", 0, False
''';
}
