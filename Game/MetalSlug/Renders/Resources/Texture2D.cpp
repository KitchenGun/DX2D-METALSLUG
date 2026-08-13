#include "stdafx.h"
#include "Texture2D.h"

vector<TextureDesc> Textures::descs;

Texture2D::Texture2D(const wstring& filePath)
	: filePath(filePath)
{
	Textures::Load(this);
}

Texture2D::~Texture2D() = default;

void Textures::Create() {}

void Textures::Delete()
{
	for (TextureDesc& desc : descs)
		SAFE_RELEASE(desc.view);
	descs.clear();
}

void Textures::Load(Texture2D* texture)
{
	for (const TextureDesc& cached : descs)
	{
		if (cached.file == texture->filePath)
		{
			texture->width = cached.width;
			texture->height = cached.height;
			texture->view = cached.view;
			return;
		}
	}

	ID3D11Resource* resource = nullptr;
	ID3D11ShaderResourceView* view = nullptr;
	HRESULT hr = DirectX::CreateWICTextureFromFile(DEVICE, DC, texture->filePath.c_str(), &resource, &view);
	ASSERT(hr);
	if (FAILED(hr)) return;

	ID3D11Texture2D* textureResource = nullptr;
	hr = resource->QueryInterface(__uuidof(ID3D11Texture2D), reinterpret_cast<void**>(&textureResource));
	ASSERT(hr);
	if (FAILED(hr))
	{
		SAFE_RELEASE(resource);
		SAFE_RELEASE(view);
		return;
	}
	D3D11_TEXTURE2D_DESC resourceDesc{};
	textureResource->GetDesc(&resourceDesc);
	SAFE_RELEASE(textureResource);
	SAFE_RELEASE(resource);

	TextureDesc desc;
	desc.file = texture->filePath;
	desc.width = resourceDesc.Width;
	desc.height = resourceDesc.Height;
	desc.view = view;
	descs.push_back(desc);

	texture->width = desc.width;
	texture->height = desc.height;
	texture->view = view;
}
