#include "raylib.h"
#include <algorithm>
#include <iostream>
#include <vector>
#include <cmath>
#include <string>

#include "nbody.h"   // Particle + vector math
#include "setups.h"  // everything for building scenes: galaxies, bodies, colors, setups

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



int main(int argc, char** argv) {

    //global variables
    int screenWidth = 1280;
    int screenHeight = 720;
    Vector2 offset = {screenWidth/2.0f, screenHeight/2.0f};

    float accumulator = 0.0f; // add up the time
    float energyAccumulator = 0.0f; // calculating energy drift
    InitWindow(screenWidth, screenHeight, "N-Body Particle Sim");
    SetTargetFPS(60);

    // offscreen buffer for trails: we fade it a little each frame instead of clearing it
    RenderTexture2D trails = LoadRenderTexture(screenWidth, screenHeight);
    BeginTextureMode(trails);
    ClearBackground(BLACK);
    EndTextureMode();

    //particle setup, (0, 0) is screen center, adjusted by drawing function

    std::vector<Particle> particles;
    particles.reserve(5000);

    // pick the setup by name: ./nbody figure8   (no name = collision)
    std::string setupName = (argc > 1) ? argv[1] : "collision";
    SimSettings settings;
    if (!LoadSetup(setupName, particles, settings)) {
        UnloadRenderTexture(trails);
        CloseWindow();
        return 1;
    }

    // the setup decides these
    float G = settings.G;
    float softening = settings.softening;
    float dt = settings.dt; // fixed physics timestep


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
        DrawRectangle(0, 0, screenWidth, screenHeight, Fade(BLACK, settings.trailFade)); // lower = longer trails

        BeginBlendMode(BLEND_ADDITIVE); // overlapping particles add up and glow
        for (const Particle& p: particles) {
            // short line from last frame's spot to now: continuous trails instead of beads
            // (galaxy cores have no color, so they leave no trail; 3-body bodies do)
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
