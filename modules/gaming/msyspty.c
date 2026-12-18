// msyspty: run a Windows console program with stdout on a named pipe named like an
// MSYS2 pty ("msys-...-pty..."), relaying its bytes to our own stdout unchanged.
// Rust's IsTerminal treats such a pipe as a terminal, so the program keeps its
// interactive screens, while its VT output skips Wine's console (which mangles it).
// Keys still reach it through the console it inherits from us.
#include <windows.h>
#include <stdio.h>

static HANDLE out;

static DWORD WINAPI relay(LPVOID pipe)
{
    char buf[65536];
    DWORD n, w;
    while (ReadFile((HANDLE)pipe, buf, sizeof buf, &n, NULL) && n)
        if (!WriteFile(out, buf, n, &w, NULL)) break;
    return 0;
}

int wmain(void)
{
    // Our command line minus argv[0] is the program to run.
    LPWSTR cmd = GetCommandLineW();
    BOOL quoted = FALSE;
    while (*cmd && (quoted || (*cmd != L' ' && *cmd != L'\t'))) {
        if (*cmd == L'"') quoted = !quoted;
        cmd++;
    }
    while (*cmd == L' ' || *cmd == L'\t') cmd++;
    if (!*cmd) { fputs("usage: msyspty <program> [args]\n", stderr); return 2; }

    wchar_t name[96];
    swprintf(name, 96, L"\\\\.\\pipe\\msys-%08lx-pty0-to-master", GetCurrentProcessId());
    HANDLE server = CreateNamedPipeW(name, PIPE_ACCESS_INBOUND, PIPE_TYPE_BYTE | PIPE_WAIT,
                                     1, 65536, 65536, 0, NULL);
    if (server == INVALID_HANDLE_VALUE) { fprintf(stderr, "msyspty: CreateNamedPipe %lu\n", GetLastError()); return 1; }
    SECURITY_ATTRIBUTES sa = { sizeof sa, NULL, TRUE };
    HANDLE client = CreateFileW(name, GENERIC_WRITE, 0, &sa, OPEN_EXISTING, 0, NULL);
    if (client == INVALID_HANDLE_VALUE) { fprintf(stderr, "msyspty: open pipe %lu\n", GetLastError()); return 1; }

    out = GetStdHandle(STD_OUTPUT_HANDLE);
    STARTUPINFOW si = { sizeof si };
    si.dwFlags = STARTF_USESTDHANDLES;
    si.hStdInput = GetStdHandle(STD_INPUT_HANDLE);
    si.hStdOutput = client;
    si.hStdError = GetStdHandle(STD_ERROR_HANDLE);
    PROCESS_INFORMATION pi;
    if (!CreateProcessW(NULL, cmd, NULL, NULL, TRUE, 0, NULL, NULL, &si, &pi)) {
        fprintf(stderr, "msyspty: CreateProcess %lu\n", GetLastError());
        return 1;
    }
    CloseHandle(client); // the child now holds the only write end: EOF when it exits
    HANDLE t = CreateThread(NULL, 0, relay, server, 0, NULL);
    WaitForSingleObject(pi.hProcess, INFINITE);
    WaitForSingleObject(t, 2000);
    DWORD code = 1;
    GetExitCodeProcess(pi.hProcess, &code);
    return (int)code;
}
