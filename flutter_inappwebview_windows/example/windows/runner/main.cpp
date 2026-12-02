#include <cstdlib>
#include <filesystem>
#include <fstream>

#include <flutter/dart_project.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"

namespace {

int RunProbe(const std::filesystem::path& directory) {
  flutter::DartProject primary_project(L"data");
  primary_project.set_dart_entrypoint_arguments({"primary"});
  flutter::DartProject secondary_project(L"data");
  secondary_project.set_dart_entrypoint_arguments({"secondary"});
  FlutterWindow primary(primary_project);
  FlutterWindow secondary(secondary_project);
  const Win32Window::Size size(640, 480);
  if (!primary.Create(L"InAppWebView primary", {10, 10}, size) ||
      !secondary.Create(L"InAppWebView secondary", {40, 40}, size)) {
    return EXIT_FAILURE;
  }
  primary.SetQuitOnClose(true);

  const UINT_PTR timer = ::SetTimer(nullptr, 0, 100, nullptr);
  if (!timer) return EXIT_FAILURE;

  bool secondary_closed = false;
  bool primary_survived = false;
  MSG message{};
  while (::GetMessage(&message, nullptr, 0, 0) > 0) {
    if (message.message == WM_TIMER && !message.hwnd &&
        message.wParam == timer) {
      if (std::filesystem::exists(directory / "primary-error") ||
          std::filesystem::exists(directory / "secondary-error")) {
        break;
      }

      if (!secondary_closed &&
          std::filesystem::exists(directory / "primary-ready") &&
          std::filesystem::exists(directory / "secondary-ready")) {
        ::SendMessage(secondary.GetHandle(), WM_CLOSE, 0, 0);
        if (secondary.GetHandle()) break;

        std::ofstream marker(directory / "secondary-closed");
        marker << "Secondary window and engine closed\n";
        marker.close();
        if (!marker) break;
        secondary_closed = true;
      } else if (secondary_closed &&
                 std::filesystem::exists(directory / "primary-survived")) {
        ::SendMessage(primary.GetHandle(), WM_CLOSE, 0, 0);
        primary_survived = !primary.GetHandle();
        if (!primary_survived) break;
      }
      continue;
    }
    ::TranslateMessage(&message);
    ::DispatchMessage(&message);
  }

  ::KillTimer(nullptr, timer);
  return primary_survived && message.message == WM_QUIT && message.wParam == 0
             ? EXIT_SUCCESS
             : EXIT_FAILURE;
}

}  // namespace

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t* command_line, _In_ int show_command) {
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  constexpr DWORD kBufferSize = 32768;
  wchar_t probe_directory[kBufferSize];
  const DWORD length = ::GetEnvironmentVariableW(
      L"INAPPWEBVIEW_WINDOWS_PROBE_DIR", probe_directory, kBufferSize);
  if (!length || length >= kBufferSize) return EXIT_FAILURE;

  if (FAILED(::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED))) {
    return EXIT_FAILURE;
  }
  const int result = RunProbe(probe_directory);
  ::CoUninitialize();
  return result;
}
