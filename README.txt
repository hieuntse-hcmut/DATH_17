DATH_17 - Windows local launcher
1. Extract all files into D:\DATH_17 (next to backend and frontend).
2. Start Docker Desktop. Java and Node.js/npm must be installed.
3. Double-click run-local.bat. Keep the backend and frontend windows open.
4. The browser opens http://localhost:5173 after health checks pass.
5. To stop, press Ctrl+C in both server windows, close them, then double-click stop-local.bat.
The MySQL volume is preserved. No production credentials are loaded.
The local JWT key is stored in LOCALAPPDATA, outside the repository.
If ports 8080/5173 are occupied, stop previous servers first.
If MySQL credentials differ in an existing volume, inspect the database configuration; do not delete the volume blindly.
If dependencies change, run npm ci in frontend again.
