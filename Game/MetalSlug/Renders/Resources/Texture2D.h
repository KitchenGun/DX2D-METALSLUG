#pragma once

class Texture2D
{
public:
	friend class Textures;

	Texture2D(const wstring& filePath);
	~Texture2D();

	wstring GetFilePath() const { return filePath; }
	UINT GetWidth() const { return width; }
	UINT GetHeight() const { return height; }

	ID3D11ShaderResourceView* GetSRV() const { return view; }
private:
	wstring filePath;
	UINT width = 0;
	UINT height = 0;
	ID3D11ShaderResourceView* view = nullptr;
};

struct TextureDesc
{
	wstring file;
	UINT width = 0;
	UINT height = 0;
	ID3D11ShaderResourceView* view = nullptr;

};

class Textures
{
public:
	friend class Texture2D;

	static void Create();
	static void Delete();

private:
	static void Load(Texture2D* texture);
	static vector<TextureDesc> descs;
};
