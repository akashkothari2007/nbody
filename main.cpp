#include "raylib.h"
#include <iostream>
#include <vector>

struct Particle {
    Vector2 position;
    Vector2 velocity;
    int radius;
};

int main() {

    //global variables
    int screenWidth = 800;
    int screenHeight = 450;
    int numParticles = 100;
    int minSpeed = -100;
    int maxSpeed = 100;
    int radius = 5;

    InitWindow(screenWidth, screenHeight, "N-Body Particle Sim");
    SetTargetFPS(60);

    //particle setup

    std::vector<Particle> particles;
    particles.reserve(numParticles);
    for (int i = 0; i < numParticles; i++) {
        Particle newParticle = {{static_cast<float>(GetRandomValue(0, screenWidth)), static_cast<float>(GetRandomValue(0, screenHeight))}, {static_cast<float>(GetRandomValue(minSpeed, maxSpeed)), static_cast<float>(GetRandomValue(minSpeed, maxSpeed))}, radius};
        particles.push_back(newParticle);
    }

    
    // running loop
    while (!WindowShouldClose()) {
        //update particle positions
        float dt = GetFrameTime();
        for (Particle& p: particles) {
            p.position = {p.position.x + dt*p.velocity.x, p.position.y + dt * p.velocity.y};

            //bounce off walls (reverse velocity)
            if (p.position.x > screenWidth || p.position.x < 0) {
                p.velocity.x *= -1;
            }
            if (p.position.y > screenHeight || p.position.y < 0) {
                p.velocity.y *= -1;
            }
        }


        //drawings
        BeginDrawing();
        ClearBackground(BLACK);
        
        for (const Particle& p: particles) {
            DrawCircleV(p.position, p.radius, WHITE);
        } 
        DrawText(TextFormat("FPS: %d", GetFPS()), 20, 20, 20, RED);
        EndDrawing();
    }

    CloseWindow();

    return 0;

}
