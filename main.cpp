#include "raylib.h"
#include <algorithm>
#include <iostream>
#include <vector>
#include <cmath>

struct Particle {
    Vector2 position;
    Vector2 velocity;
    float radius;
    float mass;
    Vector2 acceleration;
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



int main() {

    //global variables
    int screenWidth = 1280;
    int screenHeight = 720;
    Vector2 offset = {screenWidth/2.0f, screenHeight/2.0f};

    int numParticles = 2000;
    float particleMass = 5;
    float particleRadius = 2;
    float G = 100;
    float softening = 5;

    float dt = 1.0f / 60.0f; // fixed physics timestep
    float accumulator = 0.0f; // add up the time
    float energyAccumulator = 0.0f; // calculating energy drift
    InitWindow(screenWidth, screenHeight, "N-Body Particle Sim");
    SetTargetFPS(60);

    //particle setup, (0, 0) is screen center, adjusted by drawing function

    std::vector<Particle> particles;
    particles.reserve(numParticles);
    for (int i = 0; i < numParticles; i++) {

        Vector2 startPos = {static_cast<float>(GetRandomValue(-screenWidth/2, screenWidth/2)), static_cast<float>(GetRandomValue(-screenHeight/2, screenHeight/2))};
        Vector2 startVelocity = {static_cast<float>(GetRandomValue(-30, 30)), static_cast<float>(GetRandomValue(-30, 30))};
        float mass = static_cast<float>(GetRandomValue(5, 50));

        Particle newParticle = {
            startPos,
            startVelocity,
            std::sqrt(mass),
            mass
        };
        particles.push_back(newParticle);
    }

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
        BeginDrawing();
        ClearBackground(BLACK);

        for (const Particle& p: particles) {

            DrawCircleV(p.position + offset, p.radius, WHITE);
        }

        DrawText(TextFormat("FPS: %d", GetFPS()), 20, 20, 20, RED);
        DrawText(TextFormat("ED: %.3f%%", driftPercent), 20, 50, 20, RED);
        EndDrawing();
    }

    CloseWindow();

    return 0;

}