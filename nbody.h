#pragma once
// core types shared by the physics (main.cpp) and the setups (setups.h)

#include "raylib.h"
#include <vector>

struct Particle {
    Vector2 position;
    Vector2 velocity;
    float radius;
    float mass;
    Vector2 acceleration;
    Color color; // rendering only (Session 5: pull this out of the hot physics data)
};

// vector math shortcuts

inline Vector2 operator+(const Vector2& lhs, const Vector2& rhs) {
    return {lhs.x + rhs.x, lhs.y + rhs.y};
}
inline Vector2 operator-(const Vector2& lhs, const Vector2& rhs) {
    return {lhs.x - rhs.x, lhs.y - rhs.y};
}

inline Vector2 operator*(const Vector2& lhs, float rhs) {
    return {lhs.x * rhs, lhs.y * rhs};
}
inline Vector2 operator/(const Vector2& lhs, float rhs) {
    return {lhs.x / rhs, lhs.y / rhs};
}
