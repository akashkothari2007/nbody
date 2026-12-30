#pragma once
// galaxy setup, colors, total energy (for drift checks)
#include "common.h"
#include "particles.h"

Color LerpColor(Color a, Color b, float t) {
    return {
        (unsigned char)(a.r + (b.r - a.r) * t),
        (unsigned char)(a.g + (b.g - a.g) * t),
        (unsigned char)(a.b + (b.b - a.b) * t),
        255
    };
}

// inner = pink, middle = purple, outer = blue
Color GalaxyColor(float u) {
    Color pink   = {255, 150, 210, 255};
    Color purple = {170, 110, 255, 255};
    Color blue   = { 90, 160, 255, 255};
    if (u < 0.5f) return LerpColor(pink, purple, u * 2);
    return LerpColor(purple, blue, (u - 0.5f) * 2);
}

// ---------------------------------------------------------------------------
// galaxy builder

struct GalaxyConfig {
    Vector2 center = {0, 0};
    Vector2 velocity = {0, 0};
    int count = 2000;
    float centralMass = 20000;
    float centralRadius = 8.0f;
    float minR = 50;
    float maxR = 250;
    float minMass = 1;
    float maxMass = 2;
    float particleScale = 2.0f;
    bool clockwise = true;
};

void MakeGalaxy(Particles& ps, const GalaxyConfig& cfg, float G, float softening) {
    // heavy center (transparent color = no trail, drawn as a glow instead)
    ps.add(cfg.center, cfg.velocity, cfg.centralMass, cfg.centralRadius, Color{0, 0, 0, 0});

    for (int i = 0; i < cfg.count; i++) {
        float theta = RandomFloat(0, 2 * PI);
        float u = RandomFloat(0, 1);
        float r = cfg.minR + (cfg.maxR - cfg.minR) * u;
        Vector2 startPos = cfg.center + (Vector2{std::cos(theta), std::sin(theta)} * r);
        // circular orbit speed for SOFTENED gravity (plain sqrt(GM/r) is too fast near the core)
        float speed = std::sqrt(G * cfg.centralMass * r * r / std::pow(r * r + softening * softening, 1.5f));
        Vector2 orbitVel = Vector2{std::sin(theta), -std::cos(theta)} * speed;
        if (cfg.clockwise) {
            orbitVel = orbitVel * -1;
        }
        orbitVel = orbitVel + cfg.velocity;
        float mass = RandomFloat(cfg.minMass, cfg.maxMass);
        ps.add(startPos, orbitVel, mass, std::sqrt(mass) * cfg.particleScale, GalaxyColor(u)); // color by how far out it spawned
    }
}
