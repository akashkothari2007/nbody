#pragma once
// starting setups. each one fills the particles and picks its own physics/visual settings.
// add a new one: write a SetupXxx function, then add a line for it in LoadSetup at the bottom.

#include "nbody.h"
#include <vector>
#include <cmath>
#include <string>
#include <iostream>

struct SimSettings {
    float G = 100;
    float softening = 5;
    float dt = 1.0f / 60.0f;  // fixed physics timestep
    float trailFade = 0.25f;  // lower = longer trails
};

// ---------------------------------------------------------------------------
// building blocks for setups

inline float RandomFloat(float min, float max) {
    return min + (max - min) * (GetRandomValue(0, 10000) / 10000.0f);
}

inline Color LerpColor(Color a, Color b, float t) {
    return {
        (unsigned char)(a.r + (b.r - a.r) * t),
        (unsigned char)(a.g + (b.g - a.g) * t),
        (unsigned char)(a.b + (b.b - a.b) * t),
        255
    };
}

// inner = pink, middle = purple, outer = blue
inline Color GalaxyColor(float u) {
    Color pink   = {255, 150, 210, 255};
    Color purple = {170, 110, 255, 255};
    Color blue   = { 90, 160, 255, 255};
    if (u < 0.5f) return LerpColor(pink, purple, u * 2);
    return LerpColor(purple, blue, (u - 0.5f) * 2);
}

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

inline void MakeGalaxy(std::vector<Particle>& particles, const GalaxyConfig& cfg, float G, float softening)  {
    Vector2 center = cfg.center;
    Vector2 velocity = cfg.velocity;
    int count = cfg.count;
    float centralMass = cfg.centralMass;
    float centralRadius = cfg.centralRadius;
    float minR = cfg.minR;
    float maxR = cfg.maxR;
    float minMass = cfg.minMass;
    float maxMass = cfg.maxMass;
    float particleScale = cfg.particleScale;
    bool clockwise = cfg.clockwise;

    Particle centralParticle = {
        center,
        velocity,
        centralRadius,
        centralMass
    };
    particles.push_back(centralParticle);

    for (int i = 0; i < count; i++) {
        float theta = RandomFloat(0, 2 * PI);
        float u = RandomFloat(0, 1);
        float r = minR + (maxR - minR) * u;
        Vector2 startPos = center + (Vector2{std::cos(theta), std::sin(theta)} * r);
        // circular orbit speed for SOFTENED gravity (plain sqrt(GM/r) is too fast near the core)
        float speed = std::sqrt(G * centralMass * r * r / std::pow(r * r + softening * softening, 1.5f));
        Vector2 orbitVel = (Vector2{std::sin(theta), -std::cos(theta)} * speed);
        if (clockwise) {
            orbitVel = orbitVel * -1;
        }
        orbitVel = orbitVel + velocity;
        float mass = RandomFloat(minMass, maxMass);
        Particle newParticle = {
            startPos,
            orbitVel,
            std::sqrt(mass) * particleScale,
            mass
        };
        newParticle.color = GalaxyColor(u); // color by how far out it spawned
        particles.push_back(newParticle);


    }

}

// helper for setups with a few hand-placed heavy bodies
inline void AddBody(std::vector<Particle>& particles, Vector2 pos, Vector2 vel, float mass, Color color, float radius = 4.0f) {
    Particle p = {pos, vel, radius, mass};
    p.color = color;
    particles.push_back(p);
}

// colorless = leaves no trail (good for big glowing centers)
const Color NO_TRAIL = {0, 0, 0, 0};

// subtract the center-of-mass velocity so the whole scene doesn't slowly slide off screen
inline void ZeroNetMomentum(std::vector<Particle>& particles) {
    float totalMass = 0;
    Vector2 momentum = {0, 0};
    for (const Particle& p : particles) {
        totalMass += p.mass;
        momentum = momentum + p.velocity * p.mass;
    }
    Vector2 drift = momentum / totalMass;
    for (Particle& p : particles) p.velocity = p.velocity - drift;
}

// circular orbit speed at distance r around mass M, matching our softened gravity
inline float OrbitSpeed(float G, float M, float r, float softening) {
    return std::sqrt(G * M * r * r / std::pow(r * r + softening * softening, 1.5f));
}

// unit vector pointing counterclockwise-around-the-origin at angle theta (90 degrees ahead)
inline Vector2 Tangent(float theta) {
    return {-std::sin(theta), std::cos(theta)};
}
inline Vector2 Polar(float r, float theta) {
    return {r * std::cos(theta), r * std::sin(theta)};
}

// ---------------------------------------------------------------------------
// collision: two disk galaxies (your favourite setup)
inline void SetupCollision(std::vector<Particle>& particles, SimSettings& s) {
    s.G = 100;
    s.softening = 5;
    s.dt = 1.0f / 60.0f;
    s.trailFade = 0.25f;

    GalaxyConfig cfg1;
    cfg1.center = {-600, 0};
    cfg1.velocity = {30, 15};
    MakeGalaxy(particles, cfg1, s.G, s.softening);

    GalaxyConfig cfg2;
    cfg2.center = {600, 0};
    cfg2.velocity = {-60, -10};
    MakeGalaxy(particles, cfg2, s.G, s.softening);
}

// ---------------------------------------------------------------------------
// figure8: the stable 3-body choreography (Chenciner & Montgomery, 2000).
// three equal masses chase each other around one figure-eight, forever.
// textbook numbers are for G = 1, m = 1; we scale lengths by L pixels and
// pick the mass so one time unit is about 1 second (period ~6.3 s).
inline void SetupFigure8(std::vector<Particle>& particles, SimSettings& s) {
    s.G = 100;
    s.softening = 0.5f;        // basically none, or the orbit changes
    s.dt = 1.0f / 480.0f;      // small steps: only 3 bodies, so it's free
    s.trailFade = 0.03f;       // long trails to see the figure-eight

    float L = 300.0f;                          // pixels per textbook length unit
    float M = L * L * L / s.G;                 // makes G*M/L^3 = 1 -> 1 time unit = 1 s
    float V = std::sqrt(s.G * M / L);          // velocity scale

    Vector2 x1 = { 0.97000436f, -0.24308753f};
    Vector2 v3 = {-0.93240737f, -0.86473146f};
    Vector2 v1 = v3 * -0.5f;                   // v1 = v2 = -v3 / 2

    AddBody(particles, x1 * L,         v1 * V, M, Color{255, 150, 210, 255}); // pink
    AddBody(particles, x1 * (-L),      v1 * V, M, Color{170, 110, 255, 255}); // purple
    AddBody(particles, Vector2{0, 0},  v3 * V, M, Color{ 90, 160, 255, 255}); // blue
}

// ---------------------------------------------------------------------------
// pythagorean: Burrau's problem (1913). masses 3, 4, 5 start at rest on the
// corners of a 3-4-5 triangle. chaotic dance with close calls, then one gets
// flung out. real solution needs tiny steps at close calls, so ours drifts
// from the textbook one, but the chaos is the point.
inline void SetupPythagorean(std::vector<Particle>& particles, SimSettings& s) {
    s.G = 100;
    s.softening = 2.0f;
    s.dt = 1.0f / 2000.0f;     // close encounters need very small steps
    s.trailFade = 0.02f;

    float L = 70.0f;                           // pixels per unit
    float mu = L * L * L / s.G;                // mass unit -> 1 time unit = 1 s

    AddBody(particles, Vector2{ 1,  3} * L, Vector2{0, 0}, 3 * mu, Color{255, 150, 210, 255});
    AddBody(particles, Vector2{-2, -1} * L, Vector2{0, 0}, 4 * mu, Color{170, 110, 255, 255});
    AddBody(particles, Vector2{ 1, -1} * L, Vector2{0, 0}, 5 * mu, Color{ 90, 160, 255, 255});
}


// ---------------------------------------------------------------------------
// binary: two stars orbiting each other, wrapped in a disk of light particles.
// far particles see "one big star" and orbit calmly. close ones keep getting
// yanked by the spinning pair and get flung out -> the middle clears into a
// cavity and the disk grows spiral arms. (real thing: circumbinary disks)
inline void SetupBinary(std::vector<Particle>& particles, SimSettings& s) {
    s.G = 100;
    s.softening = 2.0f;
    s.dt = 1.0f / 240.0f;      // the stars orbit every ~2 s, so smaller steps
    s.trailFade = 0.2f;

    float M = 20000;           // each star
    float d = 80;              // distance between the stars
    // equal masses orbit their middle: G M^2 / d^2 = M v^2 / (d/2)  ->  v^2 = G M / (2d)
    float v = std::sqrt(s.G * M / (2 * d));
    AddBody(particles, {-d / 2, 0}, {0, -v}, M, NO_TRAIL);
    AddBody(particles, { d / 2, 0}, {0,  v}, M, NO_TRAIL);

    // disk: from close (unstable zone) to far (stable), orbiting the total mass
    for (int i = 0; i < 1200; i++) {
        float u = RandomFloat(0, 1);
        float r = 100 + 220 * u;
        float theta = RandomFloat(0, 2 * PI);
        float speed = OrbitSpeed(s.G, 2 * M, r, s.softening);
        AddBody(particles, Polar(r, theta), Tangent(theta) * speed, 0.05f, GalaxyColor(u), 1.5f);
    }
}

// ---------------------------------------------------------------------------
// trojans: a sun, a planet, and two swarms of asteroids parked 60 degrees
// ahead of and behind the planet (Lagrange points L4/L5). they ride along
// with the planet forever, slowly wobbling in tadpole shapes. Jupiter really
// has these. plus an inner asteroid belt for scale.
inline void SetupTrojans(std::vector<Particle>& particles, SimSettings& s) {
    s.G = 100;
    s.softening = 2.0f;
    s.dt = 1.0f / 120.0f;
    s.trailFade = 0.15f;

    float M = 100000;          // sun
    float m = 800;             // planet (1/125 of the sun: small enough for stable L4/L5)
    float R = 250;             // planet orbit radius
    float total = M + m;

    AddBody(particles, {0, 0}, {0, 0}, M, NO_TRAIL);
    float vp = std::sqrt(s.G * total / R);
    AddBody(particles, Polar(R, 0), Tangent(0) * vp, m, Color{255, 170, 90, 255}, 6.0f);

    // L4 is 60 deg ahead of the planet, L5 is 60 deg behind, same radius
    for (int side = -1; side <= 1; side += 2) {
        float center = side * PI / 3;
        for (int i = 0; i < 300; i++) {
            float r = R + RandomFloat(-10, 10);
            float theta = center + RandomFloat(-0.12f, 0.12f);
            float speed = std::sqrt(s.G * total / r);
            Color c = side < 0 ? Color{120, 200, 255, 255} : Color{255, 140, 210, 255};
            AddBody(particles, Polar(r, theta), Tangent(theta) * speed, 0.01f, c, 1.5f);
        }
    }

    // inner belt
    for (int i = 0; i < 400; i++) {
        float u = RandomFloat(0, 1);
        float r = 100 + 60 * u;
        float theta = RandomFloat(0, 2 * PI);
        AddBody(particles, Polar(r, theta), Tangent(theta) * OrbitSpeed(s.G, M, r, s.softening),
                0.01f, Color{150, 130, 255, 255}, 1.2f);
    }

    ZeroNetMomentum(particles); // sun gets a tiny wobble so the system stays put
}

// ---------------------------------------------------------------------------
// saturn: a planet with a wide ring, and a moon orbiting INSIDE the ring.
// the moon kicks ring particles near its path, carving a gap and leaving
// wavy wakes on both edges. (real thing: Pan carving the Encke gap)
inline void SetupSaturn(std::vector<Particle>& particles, SimSettings& s) {
    s.G = 100;
    s.softening = 2.0f;
    s.dt = 1.0f / 120.0f;
    s.trailFade = 0.3f;

    float M = 50000;
    float moonR = 175;
    float moonMass = 400;      // heavy enough to clear a visible gap, light enough not to wreck the ring

    AddBody(particles, {0, 0}, {0, 0}, M, NO_TRAIL);
    float vm = std::sqrt(s.G * (M + moonMass) / moonR);
    AddBody(particles, Polar(moonR, 0), Tangent(0) * vm, moonMass, Color{255, 220, 160, 255}, 5.0f);

    for (int i = 0; i < 1600; i++) {
        float u = RandomFloat(0, 1);
        float r = 110 + 130 * u;
        float theta = RandomFloat(0, 2 * PI);
        Color c = LerpColor(Color{255, 225, 180, 255}, Color{200, 160, 255, 255}, u); // sandy to lilac
        AddBody(particles, Polar(r, theta), Tangent(theta) * OrbitSpeed(s.G, M, r, s.softening), 0.01f, c, 1.3f);
    }
    ZeroNetMomentum(particles);
}

// ---------------------------------------------------------------------------
// clumpy: no center at all. one flat disk of equal-mass particles, spinning a
// bit too slowly to hold itself up. it can't stay smooth: it fragments into
// knots and spiral arms that merge into bigger clumps. (real thing: how star
// clusters form out of gas disks)
inline void SetupClumpy(std::vector<Particle>& particles, SimSettings& s) {
    s.G = 100;
    s.softening = 10.0f;       // bigger = fewer violent slingshots out of the clumps
    s.dt = 1.0f / 120.0f;
    s.trailFade = 0.25f;

    int n = 1800;
    float R = 230;             // leaves room on screen for the clumps to swing around
    float totalMass = 33000;   // edge speed ~120 px/s
    float m = totalMass / n;
    float spin = 0.9f;         // < 1 = too slow to balance gravity = fragments

    for (int i = 0; i < n; i++) {
        float u = RandomFloat(0, 1);
        float r = R * std::sqrt(u);              // sqrt = evenly spread over the disk's area
        float theta = RandomFloat(0, 2 * PI);
        float massInside = totalMass * (r / R) * (r / R);
        float speed = spin * OrbitSpeed(s.G, massInside, r, s.softening);
        AddBody(particles, Polar(r, theta), Tangent(theta) * speed, m, GalaxyColor(r / R), 1.6f);
    }
    ZeroNetMomentum(particles);
}

// ---------------------------------------------------------------------------
// stream: a big galaxy swallows a small one. the satellite (gold) falls in on
// a loopy orbit and gets torn apart by tides into long arcs that wrap around
// the big galaxy. (real thing: the Sagittarius stream around the Milky Way)
inline void SetupStream(std::vector<Particle>& particles, SimSettings& s) {
    s.G = 100;
    s.softening = 3.0f;
    s.dt = 1.0f / 240.0f;      // satellite stars orbit fast, need smaller steps
    s.trailFade = 0.2f;

    GalaxyConfig big;
    big.centralMass = 40000;
    big.count = 800;
    big.minR = 40;
    big.maxR = 220;
    big.minMass = 0.5f;
    big.maxMass = 1.0f;
    big.particleScale = 1.6f;
    MakeGalaxy(particles, big, s.G, s.softening);

    // satellite: small and tight, moving too slowly for a circle -> it plunges in
    float dist = 380;
    float circular = std::sqrt(s.G * 40800 / dist);
    int satStart = particles.size();
    GalaxyConfig sat;
    sat.center = {dist, 0};
    sat.velocity = {0, -0.75f * circular};   // < 1 = loopy orbit that dips into the big galaxy
    sat.centralMass = 4000;
    sat.count = 300;
    sat.minR = 10;
    sat.maxR = 40;
    sat.minMass = 0.5f;
    sat.maxMass = 1.0f;
    sat.particleScale = 1.6f;
    sat.clockwise = false;
    MakeGalaxy(particles, sat, s.G, s.softening);

    // recolor the satellite gold so the stream pops
    for (size_t i = satStart + 1; i < particles.size(); i++) {
        particles[i].color = LerpColor(Color{255, 215, 120, 255}, Color{255, 150, 80, 255}, RandomFloat(0, 1));
    }
    ZeroNetMomentum(particles); // big galaxy gets the matching recoil
}

// ---------------------------------------------------------------------------
// lens: one heavy mass sitting still, and a long sheet of light particles
// streaming past it. every path bends toward the mass, so the top half (pink)
// and bottom half (blue) cross over behind it and swap sides, braiding into an
// X. particles that pass really close get slung around in big U-turns.
inline void SetupLens(std::vector<Particle>& particles, SimSettings& s) {
    s.G = 100;
    s.softening = 8.0f;
    s.dt = 1.0f / 120.0f;
    s.trailFade = 0.08f;

    // bend angle ~ 2*G*M / (b * v^2) for a particle passing at distance b.
    // M = 5000 at v = 160 bends a b=100 particle ~22 degrees, so paths cross
    // about 100-600 px behind the mass: right on screen.
    float M = 5000;
    AddBody(particles, {-350, 0}, {0, 0}, M, NO_TRAIL);

    // a long column starting off-screen left, so particles keep arriving for ~15 s
    for (int i = 0; i < 2000; i++) {
        float x = RandomFloat(-3000, -650);
        float y = RandomFloat(-320, 320);
        // top half pink, bottom half blue; brighter near the center line
        float t = std::fabs(y) / 320;
        Color c = (y < 0) ? LerpColor(Color{255, 170, 220, 255}, Color{200, 90, 200, 255}, t)
                          : LerpColor(Color{140, 200, 255, 255}, Color{70, 110, 230, 255}, t);
        AddBody(particles, {x, y}, {160, 0}, 0.001f, c, 1.3f);
    }
}

// ---------------------------------------------------------------------------
// implode: a thin ring of particles, almost at rest, with a tiny bit of spin.
// gravity pulls it all inward at once. the spin makes them miss the exact
// middle, so they whip around and burst back out as a swirling flower.
inline void SetupImplode(std::vector<Particle>& particles, SimSettings& s) {
    s.G = 100;
    s.softening = 6.0f;
    s.dt = 1.0f / 120.0f;
    s.trailFade = 0.12f;

    int n = 1500;
    float R = 280;
    float totalMass = 24000;   // falls in ~3 s
    float spinSpeed = 18;      // tangential speed: small = tight flower, big = whirlpool

    for (int i = 0; i < n; i++) {
        float theta = RandomFloat(0, 2 * PI);
        float r = R + RandomFloat(-4, 4);
        // color goes around the ring, so you can watch where each part ends up
        float hueT = theta / (2 * PI);
        Color c = hueT < 0.5f ? LerpColor(Color{255, 150, 210, 255}, Color{90, 160, 255, 255}, hueT * 2)
                              : LerpColor(Color{90, 160, 255, 255}, Color{255, 150, 210, 255}, (hueT - 0.5f) * 2);
        AddBody(particles, Polar(r, theta), Tangent(theta) * spinSpeed, totalMass / n, c, 1.6f);
    }
    ZeroNetMomentum(particles);
}

// ---------------------------------------------------------------------------
// figure8moons: the figure-eight dance, but every body carries its own little
// disk of moons. inner moons hang on, outer ones get ripped off at every close
// pass and sprayed along the figure-eight. chaos riding on a perfect orbit.
inline void SetupFigure8Moons(std::vector<Particle>& particles, SimSettings& s) {
    s.G = 100;
    s.softening = 0.5f;
    s.dt = 1.0f / 1000.0f;     // moons orbit in ~0.2 s, need tiny steps
    s.trailFade = 0.12f;

    float L = 300.0f;
    float M = L * L * L / s.G;
    float V = std::sqrt(s.G * M / L);
    Vector2 x1 = { 0.97000436f, -0.24308753f};
    Vector2 v3 = {-0.93240737f, -0.86473146f};
    Vector2 v1 = v3 * -0.5f;

    Vector2 pos[3]  = {x1 * L, x1 * (-L), Vector2{0, 0}};
    Vector2 vel[3]  = {v1 * V, v1 * V, v3 * V};
    Color   col[3]  = {Color{255, 150, 210, 255}, Color{170, 110, 255, 255}, Color{90, 160, 255, 255}};

    for (int b = 0; b < 3; b++) {
        AddBody(particles, pos[b], vel[b], M, col[b]);
        // inner moons (< ~60 px) are safe; outer ones reach into the other
        // bodies' pull and get ripped off at close passes
        for (int i = 0; i < 200; i++) {
            float r = RandomFloat(15, 120);
            float theta = RandomFloat(0, 2 * PI);
            Vector2 moonVel = vel[b] + Tangent(theta) * OrbitSpeed(s.G, M, r, s.softening);
            AddBody(particles, pos[b] + Polar(r, theta), moonVel, 0.01f,
                    LerpColor(col[b], WHITE, 0.35f), 1.2f);
        }
    }
}


// ---------------------------------------------------------------------------
// solved 3-body shapes (Suvakov & Dmitrasinovic, 2013). they found 13 new
// families of repeating 3-body orbits; these all start the same way: bodies at
// (-1,0), (1,0), (0,0), the outer two moving with velocity (p1,p2) and the
// middle one with -2*(p1,p2). only p1, p2 change the shape. bodies pass very
// close to each other, so they need tiny steps (free with just 3 bodies).
// heads-up: unlike figure8, most of these are unstable, so after a few loops
// float rounding pushes them off the exact path and they go chaotic.
inline void SetupThreeBodyShape(std::vector<Particle>& particles, SimSettings& s, float p1, float p2, float L) {
    s.G = 100;
    s.softening = 0.05f;       // close passes are ~3 px, so softening must be tiny
    s.dt = 1.0f / 20000.0f;    // ~330 steps per frame, trivial for 3 bodies
    s.trailFade = 0.015f;      // very long trails so you see the whole shape

    float M = L * L * L / s.G; // 1 time unit = 1 second
    float V = L;               // velocity scale sqrt(G*M/L) = L with this M
    Vector2 v = Vector2{p1, p2} * V;
    AddBody(particles, {-L, 0}, v,         M, Color{255, 150, 210, 255}); // pink
    AddBody(particles, { L, 0}, v,         M, Color{170, 110, 255, 255}); // purple
    AddBody(particles, { 0, 0}, v * -2.0f, M, Color{ 90, 160, 255, 255}); // blue
}
inline void SetupButterfly(std::vector<Particle>& p, SimSettings& s) { SetupThreeBodyShape(p, s, 0.306893f, 0.125507f, 250); } // repeats every 6.2 s
inline void SetupMoth(std::vector<Particle>& p, SimSettings& s)      { SetupThreeBodyShape(p, s, 0.464445f, 0.396060f, 230); } // 14.9 s
inline void SetupYinYang(std::vector<Particle>& p, SimSettings& s)   { SetupThreeBodyShape(p, s, 0.513938f, 0.304736f, 230); } // 17.3 s
inline void SetupGoggles(std::vector<Particle>& p, SimSettings& s)   { SetupThreeBodyShape(p, s, 0.083300f, 0.127889f, 280); } // 10.5 s

// ---------------------------------------------------------------------------
// doublebinary: two pairs of stars. each pair spins around itself, and the two
// pairs orbit each other. every star traces a braided, wiggly loop. stays
// stable because the pairs are much tighter (70 px) than the gap between them
// (320 px). (real thing: Epsilon Lyrae, the "double double" star)
inline void SetupDoubleBinary(std::vector<Particle>& particles, SimSettings& s) {
    s.G = 10000;               // big G so masses stay small (no glow, nice trails)
    s.softening = 0.5f;
    s.dt = 1.0f / 480.0f;
    s.trailFade = 0.02f;

    float m = 508;             // each star
    float D = 320;             // distance between the two pairs' centers
    float sep = 70;            // distance between the two stars inside a pair

    // outer orbit: each pair (mass 2m) circles the middle at D/2
    float vOuter = std::sqrt(s.G * (2 * m) / (2 * D));
    // inner orbit: the two stars of a pair circle their own middle at sep/2
    float vInner = std::sqrt(s.G * m / (2 * sep));

    Color cols[4] = {{255, 150, 210, 255}, {255, 210, 150, 255}, {90, 160, 255, 255}, {150, 240, 255, 255}};
    for (int pair = 0; pair < 2; pair++) {
        float side = pair == 0 ? -1.0f : 1.0f;
        Vector2 center = {side * D / 2, 0};
        Vector2 centerVel = {0, side * vOuter};          // pairs circle counterclockwise
        for (int k = 0; k < 2; k++) {
            float ks = k == 0 ? -1.0f : 1.0f;
            Vector2 offset = {0, ks * sep / 2};          // stars stacked vertically
            Vector2 spin = {-ks * vInner, 0};            // also counterclockwise
            AddBody(particles, center + offset, centerVel + spin, m, cols[pair * 2 + k], 4.0f);
        }
    }
}

// ---------------------------------------------------------------------------
// rosette: a sun with six planets in a perfect hexagon, and each planet drags
// a big moon. the moons make every trail scalloped, and the six-way symmetry
// turns it into a spinning mandala. (Maxwell figured out in 1859 that a ring
// like this only holds together if the center is heavy enough: for 6 planets
// the sun must outweigh each one ~94x. this one is ~128x.)
inline void SetupRosette(std::vector<Particle>& particles, SimSettings& s) {
    s.G = 2000;
    s.softening = 0.5f;
    s.dt = 1.0f / 480.0f;
    s.trailFade = 0.02f;

    int n = 6;
    float M = 15000;           // sun (glows)
    float m = 90;              // each planet
    float mm = 27;             // each moon (30% of its planet: a big moon)
    float R = 230;             // ring radius
    float d = 11;              // planet-moon distance (about 1/3 of the planet's pull zone)

    AddBody(particles, {0, 0}, {0, 0}, M, NO_TRAIL);

    // ring speed: sun's pull plus the other planets' pull (exact formula for a regular polygon)
    float sum = 0;
    for (int k = 1; k < n; k++) sum += 1.0f / std::sin(PI * k / n);
    float vRing = std::sqrt(s.G / R * (M + (m + mm) * sum / 4));

    // planet + moon spin around their shared middle
    float vRel = std::sqrt(s.G * (m + mm) / d);

    for (int i = 0; i < n; i++) {
        float theta = 2 * PI * i / n;
        Vector2 center = Polar(R, theta);
        Vector2 centerVel = Tangent(theta) * vRing;
        Vector2 out = Polar(1, theta);                     // pointing away from the sun
        // split the pair around its middle by mass
        Vector2 planetPos = center - out * (d * mm / (m + mm));
        Vector2 moonPos   = center + out * (d * m  / (m + mm));
        Vector2 planetVel = centerVel - Tangent(theta) * (vRel * mm / (m + mm));
        Vector2 moonVel   = centerVel + Tangent(theta) * (vRel * m  / (m + mm));
        float hue = (float)i / n;
        AddBody(particles, planetPos, planetVel, m,  GalaxyColor(hue), 4.0f);
        AddBody(particles, moonPos,   moonVel,   mm, LerpColor(GalaxyColor(hue), WHITE, 0.5f), 2.5f);
    }
}


// ---------------------------------------------------------------------------
// swarm: a giant galaxy in the middle eating five small ones. each little
// galaxy (its own color) is on a different looping orbit: some tight, some
// wide, some going the other way around. every close pass rips off its outer
// stars, so they unravel one by one into colored streams that weave around
// the giant and cross through each other. (real thing: galaxy clusters, where
// the big central galaxy slowly cannibalizes its neighbors)
// why one giant instead of five equals: five equal heavy galaxies just
// slingshot each other off screen. with one dominant mass, everything stays
// bound and on screen.
// exactly 1000 particles by default, and clumpy like a real universe, which
// makes it a good benchmark scene (especially later for Barnes-Hut).
inline void SetupSwarm(std::vector<Particle>& particles, SimSettings& s, int totalParticles = 1000) {
    s.G = 100;
    s.softening = 10.0f;       // stars stripped off fall straight at the giant: this caps the force there
    s.dt = 1.0f / 240.0f;      // and smaller steps so those dives don't fling them out
    s.trailFade = 0.12f;

    float giantMass = 60000;
    AddBody(particles, {0, 0}, {0, 0}, giantMass, NO_TRAIL);

    int galaxies = 5;
    int perGalaxy = (totalParticles - 1) / galaxies;   // 1 core + disk each
    int diskCount = perGalaxy - 1;
    // 1/300 of the giant. heavier little galaxies spin so fast inside that
    // their shredded stars fly off with too much speed and escape the giant.
    float coreMass = 200;
    float minR = 8, maxR = 22;  // small gap around each core so it reads as a galaxy

    // each little galaxy starts at its farthest point and falls in on a loop.
    // speedFrac < 1 = elongated orbit (lower = dives closer to the giant).
    struct Orbit { float dist; float angle; float speedFrac; float dir; };
    Orbit orbits[5] = {
        {320, 0.0f,  0.70f,  1},
        {280, 1.3f,  0.60f, -1},   // retrograde: goes the other way around
        {240, 2.6f,  0.80f,  1},
        {300, 3.7f,  0.65f, -1},
        {210, 5.0f,  0.75f,  1},
    };
    Color palette[5][2] = {
        {{255, 150, 210, 255}, {255, 90, 160, 255}},   // pink
        {{180, 120, 255, 255}, {120, 80, 230, 255}},   // purple
        {{110, 170, 255, 255}, { 60, 110, 240, 255}},  // blue
        {{120, 240, 220, 255}, { 40, 190, 180, 255}},  // teal
        {{255, 210, 120, 255}, {255, 150, 70, 255}},   // gold
    };

    for (int g = 0; g < galaxies; g++) {
        const Orbit& o = orbits[g];
        // last galaxy takes the leftover so the total is exactly totalParticles
        if (g == galaxies - 1) diskCount = (totalParticles - 1) - (galaxies - 1) * perGalaxy - 1;
        Vector2 center = Polar(o.dist, o.angle);
        float vCircle = std::sqrt(s.G * giantMass / o.dist);
        Vector2 gVel = Tangent(o.angle) * (o.speedFrac * vCircle * o.dir);
        float spin = (g % 2 == 0) ? 1.0f : -1.0f;

        // visible core: bright dot in the galaxy's color, a bit bigger than its stars
        AddBody(particles, center, gVel, coreMass, LerpColor(palette[g][0], WHITE, 0.6f), 3.5f);
        for (int i = 0; i < diskCount; i++) {
            float u = RandomFloat(0, 1);
            float r = minR + (maxR - minR) * u;
            float theta = RandomFloat(0, 2 * PI);
            float speed = OrbitSpeed(s.G, coreMass, r, s.softening);
            AddBody(particles, center + Polar(r, theta), gVel + Tangent(theta) * (speed * spin),
                    0.1f, LerpColor(palette[g][0], palette[g][1], u), 1.6f);
        }
    }
    ZeroNetMomentum(particles);
}

// ---------------------------------------------------------------------------
// pick a setup by name. returns false if the name is unknown.
inline bool LoadSetup(const std::string& name, std::vector<Particle>& particles, SimSettings& s) {
    if      (name == "collision")   SetupCollision(particles, s);
    else if (name == "figure8")     SetupFigure8(particles, s);
    else if (name == "pythagorean") SetupPythagorean(particles, s);
    else if (name == "binary")      SetupBinary(particles, s);
    else if (name == "trojans")     SetupTrojans(particles, s);
    else if (name == "saturn")      SetupSaturn(particles, s);
    else if (name == "clumpy")      SetupClumpy(particles, s);
    else if (name == "stream")      SetupStream(particles, s);
    else if (name == "lens")        SetupLens(particles, s);
    else if (name == "implode")     SetupImplode(particles, s);
    else if (name == "figure8moons") SetupFigure8Moons(particles, s);
    else if (name == "butterfly")   SetupButterfly(particles, s);
    else if (name == "moth")        SetupMoth(particles, s);
    else if (name == "yinyang")     SetupYinYang(particles, s);
    else if (name == "goggles")     SetupGoggles(particles, s);
    else if (name == "doublebinary") SetupDoubleBinary(particles, s);
    else if (name == "rosette")     SetupRosette(particles, s);
    else if (name == "swarm")       SetupSwarm(particles, s);
    else {
        std::cout << "unknown setup '" << name << "'. options: collision, figure8, pythagorean, "
                     "binary, trojans, saturn, clumpy, stream, lens, implode, figure8moons, "
                     "butterfly, moth, yinyang, goggles, doublebinary, rosette, swarm" << std::endl;
        return false;
    }
    return true;
}
