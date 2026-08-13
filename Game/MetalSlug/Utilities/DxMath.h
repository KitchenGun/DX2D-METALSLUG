#pragma once

#include <DirectXMath.h>
#include <directxtk/SimpleMath.h>

using Vector2 = DirectX::SimpleMath::Vector2;
using Vector3 = DirectX::SimpleMath::Vector3;
using Vector4 = DirectX::SimpleMath::Vector4;
using Matrix = DirectX::SimpleMath::Matrix;

struct Color : DirectX::SimpleMath::Vector4
{
    using Vector4::Vector4;

    Color() noexcept = default;
    Color(uint32_t argb) noexcept
        : Vector4(
            ((argb >> 16) & 0xff) / 255.0f,
            ((argb >> 8) & 0xff) / 255.0f,
            (argb & 0xff) / 255.0f,
            ((argb >> 24) & 0xff) / 255.0f)
    {
    }

};

namespace DxMath
{
    inline void Identity(Matrix* out) { *out = Matrix::Identity; }
    inline void Scaling(Matrix* out, float x, float y, float z) { *out = Matrix::CreateScale(x, y, z); }
    inline void RotationZ(Matrix* out, float radians) { *out = Matrix::CreateRotationZ(radians); }
    inline void Translation(Matrix* out, float x, float y, float z) { *out = Matrix::CreateTranslation(x, y, z); }
    inline void Transpose(Matrix* out, const Matrix* value) { *out = value->Transpose(); }

    inline void Inverse(Matrix* out, float* determinant, const Matrix* value)
    {
        DirectX::XMVECTOR det;
        DirectX::XMStoreFloat4x4(out, DirectX::XMMatrixInverse(&det, DirectX::XMLoadFloat4x4(value)));
        if (determinant)
            *determinant = DirectX::XMVectorGetX(det);
    }

    inline void LookAtLH(Matrix* out, const Vector3* eye, const Vector3* target, const Vector3* up)
    {
        DirectX::XMStoreFloat4x4(out, DirectX::XMMatrixLookAtLH(
            DirectX::XMLoadFloat3(eye), DirectX::XMLoadFloat3(target), DirectX::XMLoadFloat3(up)));
    }

    inline void OrthoOffCenterLH(Matrix* out, float left, float right, float bottom, float top, float nearZ, float farZ)
    {
        DirectX::XMStoreFloat4x4(out, DirectX::XMMatrixOrthographicOffCenterLH(left, right, bottom, top, nearZ, farZ));
    }

    inline void TransformCoord(Vector3* out, const Vector3* value, const Matrix* transform)
    {
        DirectX::XMStoreFloat3(out, DirectX::XMVector3TransformCoord(
            DirectX::XMLoadFloat3(value), DirectX::XMLoadFloat4x4(transform)));
    }

    inline void TransformNormal(Vector3* out, const Vector3* value, const Matrix* transform)
    {
        DirectX::XMStoreFloat3(out, DirectX::XMVector3TransformNormal(
            DirectX::XMLoadFloat3(value), DirectX::XMLoadFloat4x4(transform)));
    }
}
