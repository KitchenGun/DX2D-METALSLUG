#include "stdafx.h"
#include "System/Window.h"

namespace
{
	bool SetWorkingDirectoryToExecutable()
	{
		wchar_t path[32768]{};
		const DWORD length = GetModuleFileNameW(nullptr, path, _countof(path));
		return length > 0 && length < _countof(path) &&
			SetCurrentDirectoryW(std::filesystem::path(path).parent_path().c_str()) != FALSE;
	}
}
int WINAPI WinMain(HINSTANCE instance, HINSTANCE prevInstance, LPSTR param,int command)
{
	if (!SetWorkingDirectoryToExecutable())
	{
		MessageBoxW(nullptr, L"Failed to set the executable directory as the working directory.", L"DX2D-METALSLUG", MB_OK | MB_ICONERROR);
		return EXIT_FAILURE;
	}

	srand((unsigned int)time(NULL));
	WinDesc desc;
	desc.AppName = L"D2DGame";
	desc.instance = instance;
	desc.handle = NULL;
	desc.width = WinMaxWidth;
	desc.height = WinMaxHeight;

	Window* window = new Window(desc);
	WPARAM wParam = window->Run();
	delete(window);

	return wParam;

}