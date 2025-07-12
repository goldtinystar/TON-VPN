#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>
#include <dwmapi.h> 

#include "flutter_window.h"
#include "utils.h" 

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  flutter::DartProject project(L"data");

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(375, 777);  // Set fixed window size
  if (!window.Create(L"OutLine VPN", origin, size)) {
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  // Set window styles to prevent resizing
  HWND hwnd = window.GetHandle();
  SetWindowLong(hwnd, GWL_STYLE, 
    GetWindowLong(hwnd, GWL_STYLE) & ~WS_THICKFRAME & ~WS_MAXIMIZEBOX & ~WS_MINIMIZEBOX);
  SetWindowPos(hwnd, HWND_TOPMOST, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE);

  // Hide window from taskbar
  LONG exStyle = GetWindowLong(hwnd, GWL_EXSTYLE);
  exStyle &= ~WS_EX_APPWINDOW;
  exStyle |= WS_EX_TOOLWINDOW;
  SetWindowLong(hwnd, GWL_EXSTYLE, exStyle);
  ShowWindow(hwnd, SW_HIDE);
  ShowWindow(hwnd, SW_SHOW);  

  HRGN hRgn = CreateRoundRectRgn(0, 0, size.width, size.height, 4, 4); // 20 is the corner radius
  SetWindowRgn(hwnd, hRgn, TRUE);

  // Enable DWM shadow
  BOOL enable = TRUE;
  DwmSetWindowAttribute(hwnd, 2, &enable, sizeof(enable));

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  ::CoUninitialize();
  return EXIT_SUCCESS;
}
