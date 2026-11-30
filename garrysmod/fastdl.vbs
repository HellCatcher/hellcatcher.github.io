Set fso = CreateObject("Scripting.FileSystemObject")
Set sh = CreateObject("WScript.Shell")

dir = fso.GetParentFolderName(WScript.ScriptFullName)
cmd = "powershell -NoProfile -ExecutionPolicy Bypass -Sta -WindowStyle Hidden -File """ & dir & "\fastdl.ps1"""

sh.Run cmd, 0, False
