#include "stdafx.h"
#include "ViewFactory.h"

void ViewFactory::GenerateSRV(const wstring& path, ID3D11ShaderResourceView** srv)
{
	HRESULT hr = DirectX::CreateWICTextureFromFile(DEVICE, DC, path.c_str(), nullptr, srv);
	ASSERT(hr);
}
