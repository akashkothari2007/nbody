#pragma once
// particle storage (struct of arrays) + small math helpers
#include "common.h"

// Struct of Arrays: one array per field, so each array is packed with only that field
struct Particles {
    // physics
    std::vector<float> x, y;     // position
    std::vector<float> vx, vy;   // velocity
    std::vector<float> ax, ay;   // acceleration
    std::vector<float> mass;
    std::vector<float> gm;       // G * mass, precomputed once (Session 7): saves one multiply per pair
    // rendering only, the physics never touches these
    std::vector<float> radius;
    std::vector<Color> color;

    size_t size() const { return x.size(); }

    void reserve(size_t n) {
        x.reserve(n); y.reserve(n); vx.reserve(n); vy.reserve(n);
        ax.reserve(n); ay.reserve(n); mass.reserve(n);
        radius.reserve(n); color.reserve(n);
    }

    void add(Vector2 pos, Vector2 vel, float m, float r, Color c) {
        x.push_back(pos.x);  y.push_back(pos.y);
        vx.push_back(vel.x); vy.push_back(vel.y);
        ax.push_back(0);     ay.push_back(0);
        mass.push_back(m);
        radius.push_back(r);
        color.push_back(c);
    }
};

//helpful shortcuts

Vector2 operator+(const Vector2& lhs, const Vector2& rhs) {
    return {lhs.x + rhs.x, lhs.y + rhs.y};
}
Vector2 operator-(const Vector2& lhs, const Vector2& rhs) {
    return {lhs.x - rhs.x, lhs.y - rhs.y};
}
Vector2 operator*(const Vector2& lhs, float rhs) {
    return {lhs.x * rhs, lhs.y * rhs};
}
Vector2 operator/(const Vector2& lhs, float rhs) {
    return {lhs.x / rhs, lhs.y / rhs};
}

float RandomFloat(float min, float max) {
    return min + (max - min) * (GetRandomValue(0, 10000) / 10000.0f);
}
