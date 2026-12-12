#include "raylib.h"
#include <algorithm>
#include <iostream>
#include <vector>
#include <cmath>
#include <chrono>

struct Particle {
    Vector2 position;
    Vector2 velocity;
    float radius;
    float mass;
    Vector2 acceleration;
    Color color; // rendering only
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

void MakeGalaxy(std::vector<Particle>& particles, const GalaxyConfig& cfg, float G, float softening) {
    // heavy center (no color = no trail, drawn as a glow instead)
    Particle centralParticle = {cfg.center, cfg.velocity, cfg.centralRadius, cfg.centralMass};
    particles.push_back(centralParticle);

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
        Particle newParticle = {startPos, orbitVel, std::sqrt(mass) * cfg.particleScale, mass};
        newParticle.color = GalaxyColor(u); // color by how far out it spawned
        particles.push_back(newParticle);
    }
}

// ---------------------------------------------------------------------------
// physics

float TotalEnergy(const std::vector<Particle>& particles, float G, float softening) {
    int n = particles.size();
    float kinetic = 0.0f;
    float potential = 0.0f;

    for (int i = 0; i < n; i++) {
        const Particle& p = particles[i];
        // kinetic: 1/2 m v^2
        kinetic += 0.5f * p.mass * (p.velocity.x * p.velocity.x + p.velocity.y * p.velocity.y);

        // potential: each pair once (j > i), softened to match the force
        for (int j = i + 1; j < n; j++) {
            const Particle& p2 = particles[j];
            Vector2 r = p2.position - p.position;
            float dist = std::sqrt(r.x * r.x + r.y * r.y + softening * softening);
            potential -= G * p.mass * p2.mass / dist;
        }
    }

    return kinetic + potential;
}

__attribute__((noinline))
void ComputeAccelerations(std::vector<Particle>& particles, float G, float softening) {
    int numParticles = particles.size();
    for (int i = 0; i < numParticles; i++) {
        Particle& p = particles[i];
        // calculate acceleration due to each mass
        Vector2 totalAccel = {0, 0};
        for (int j = 0; j < numParticles; j++) {
            if (i == j) continue;
            const Particle& p2 = particles[j];
            Vector2 r = p2.position - p.position;
            float distSq = r.x*r.x + r.y*r.y + softening * softening;
            Vector2 acceleration = (r * (G * p2.mass)) / (distSq * std::sqrt(distSq));
            totalAccel = totalAccel + acceleration;
        }
        p.acceleration = totalAccel;
    }
}

void PhysicsStep(std::vector<Particle>& particles, float G, float softening, float dt) {
    // leapfrog: half kick + drift (old acceleration)
    for (Particle& p: particles) {
        p.velocity = p.velocity + (p.acceleration * (dt/2));
        p.position = p.position + (p.velocity * dt);
    }

    // recompute accelerations at the new positions
    ComputeAccelerations(particles, G, softening);

    // second half kick (new acceleration)
    for (Particle& p: particles) {
        p.velocity = p.velocity + (p.acceleration * (dt/2));
    }
}

void Bench(int numParticles, float G, float softening, float dt) {
   
    std::vector<Particle> particles;
    std::cout << "--------------------------------------" << std::endl;
    std::cout << "N = " << numParticles << std::endl;
    //random repeatable seed
    SetRandomSeed(42);
    
    //particle setup
    particles.reserve(numParticles);

    for (int i = 0; i < numParticles; i++) {
        Particle p;
        p.position = {RandomFloat(-500, 500), RandomFloat(-500, 500)};
        p.velocity = {RandomFloat(-10, 10), RandomFloat(-10, 10)};
        p.acceleration = {0, 0};
        p.mass = RandomFloat(1, 2);
        p.radius = 2;
        p.color = WHITE;
        particles.push_back(p);
    }

    //benchmark setup
    ComputeAccelerations(particles, G, softening);

    auto start = std::chrono::steady_clock::now();
    int iterations = (int)(1.4e9 / ((double)numParticles*(numParticles - 1)));
    for (int i = 0; i < iterations; i++) {
        PhysicsStep(particles, G, softening, dt);
    }

    auto end = std::chrono::steady_clock::now();
    double seconds = std::chrono::duration<double>(end - start).count();
    double secondsPerStep = seconds/iterations;
     

    
    std::cout << TextFormat("total time: %.9f", seconds) << std::endl;
    std::cout << TextFormat("ms per step: %.9f", (secondsPerStep * 1000)) << std::endl;
    std::cout << TextFormat("interactions per second: %.9f", ((double)numParticles * (numParticles - 1) / secondsPerStep)) << std::endl;

    // checksum: fingerprint of final positions, should match exactly across runs and optimizations
    double checksum = 0;
    for (const Particle& p : particles) checksum += p.position.x + p.position.y;
    std::cout << TextFormat("checksum: %.6f", checksum) << std::endl;
}

// ---------------------------------------------------------------------------
 
int main(int argc, char* argv[]) {
  
    //global variables
    int screenWidth = 1280;
    int screenHeight = 720;
    Vector2 offset = {screenWidth/2.0f, screenHeight/2.0f};

    float G = 100;
    float softening = 5;
    float dt = 1.0f / 60.0f; // fixed physics timestep
    float accumulator = 0.0f; // add up the time
    float energyAccumulator = 0.0f; // calculating energy drift


    // particle setup
    

    if (argc > 1 && std::string(*(argv + 1)) == "--bench") {

        for (int n : {1000, 2000, 4000, 8000, 16000}) Bench(n, G, softening, dt);


        return 0;

    } else {
        //normal drawing shit
        std::vector<Particle> particles;
        //partcle setup
        particles.reserve(5000);

        GalaxyConfig cfg1;
        cfg1.center = {-600, 0};
        cfg1.velocity = {30, 15};
        MakeGalaxy(particles, cfg1, G, softening);

        GalaxyConfig cfg2;
        cfg2.center = {600, 0};
        cfg2.velocity = {-60, -10};
        MakeGalaxy(particles, cfg2, G, softening);
    

        //window setup
        InitWindow(screenWidth, screenHeight, "N-Body Particle Sim");
        SetTargetFPS(60);

        // offscreen buffer for trails: we fade it a little each frame instead of clearing it
        RenderTexture2D trails = LoadRenderTexture(screenWidth, screenHeight);
        BeginTextureMode(trails);
        ClearBackground(BLACK);
        EndTextureMode();


        // initial accelerations so the first half kick has something to use
        ComputeAccelerations(particles, G, softening);

        float startingEnergy = TotalEnergy(particles, G, softening);
        float driftPercent = 0;


        // running loop
        while (!WindowShouldClose()) {
            //update particle positions

            float frame_time = GetFrameTime();
            energyAccumulator += frame_time;

            frame_time = std::min(frame_time, 0.1f); //one really laggy frame, could build up the accumulator, run a bunch of physics steps and cause this frame to lag as well
            accumulator += frame_time;

            // however many physics steps passed compute for each one, decoupling frame and physics
            while (accumulator >= dt) {
                PhysicsStep(particles, G, softening, dt);
                accumulator -= dt;
            }

            // check total energy every second to see drift
            if (energyAccumulator > 1) {
                float newEnergy = TotalEnergy(particles, G, softening);
                driftPercent = ((newEnergy - startingEnergy) / std::fabs(startingEnergy)) * 100;
                energyAccumulator = 0;
            }


            //drawings
            // 1) draw into the trail buffer: darken last frame a bit, then add particles with glow
            BeginTextureMode(trails);
            DrawRectangle(0, 0, screenWidth, screenHeight, Fade(BLACK, 0.25f)); // lower = longer trails

            BeginBlendMode(BLEND_ADDITIVE); // overlapping particles add up and glow
            for (const Particle& p: particles) {
                // short line from last frame's spot to now: continuous trails instead of beads
                // (cores have no color, so they leave no trail)
                Vector2 screenPos = p.position + offset;
                Vector2 tail = screenPos - p.velocity * (1.0f / 60.0f);
                DrawLineEx(tail, screenPos, p.radius, Fade(p.color, 0.45f));
            }
            EndBlendMode();
            EndTextureMode();

            // 2) show the trail buffer on screen (render textures are upside down, hence the negative height)
            BeginDrawing();
            ClearBackground(BLACK);

            BeginBlendMode(BLEND_ALPHA_PREMULTIPLY);
            DrawTextureRec(trails.texture, Rectangle{0, 0, (float)screenWidth, -(float)screenHeight}, Vector2{0, 0}, WHITE);
            EndBlendMode();

            // galaxy cores: soft warm glow, drawn fresh every frame (no trail)
            BeginBlendMode(BLEND_ADDITIVE);
            for (const Particle& p: particles) {
                if (p.mass <= 1000) continue;
                Vector2 screenPos = p.position + offset;
                // smooth radial falloff to fully transparent: reads as light, not a disc
                DrawCircleGradient(screenPos, 70, Fade(Color{255, 190, 140, 255}, 0.30f), Fade(Color{255, 150, 100, 255}, 0.0f)); // wide warm halo
                DrawCircleGradient(screenPos, 22, Fade(Color{255, 240, 220, 255}, 0.90f), Fade(Color{255, 200, 160, 255}, 0.0f)); // bright bulge
                DrawCircleV(screenPos, 3, WHITE); // hot center
            }
            EndBlendMode();

            DrawText(TextFormat("FPS: %d", GetFPS()), 20, 20, 20, RED);
            DrawText(TextFormat("ED: %.3f%%", driftPercent), 20, 50, 20, RED);
            EndDrawing();
        }

        UnloadRenderTexture(trails);
        CloseWindow();

        return 0;
    }

}
