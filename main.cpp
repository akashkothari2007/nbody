#include "raylib.h"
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

float magnitude(const Vector2& v) {
    return std::sqrt(v.x * v.x + v.y * v.y);
}
Vector2 unitVector(const Vector2& original, float mag) {
    return original / mag;
}
Vector2 unitVector(const Vector2& original) {
    float mag = magnitude(original);
    return original / mag;
}


int main() {

    //global variables
    int screenWidth = 1280;
    int screenHeight = 720;
    Vector2 offset = {screenWidth/2.0f, screenHeight/2.0f};

    int numParticles = 10;
    float particleMass = 5;
    float particleRadius = 15;
    float G = 100;
    float softening = 5;
    float mainMass = 10000;
    float mainRadius = 50;



    InitWindow(screenWidth, screenHeight, "N-Body Particle Sim");
    SetTargetFPS(60);

    //particle setup, (0, 0) is screen center, adjusted by drawing function

    Particle centralParticle{{0.0f, 0.0f}, {0.0f, 0.0f}, mainRadius, mainMass};

    
    //make all particles randomly

    std::vector<Particle> particles;
    particles.reserve(numParticles + 1);
    for (int i = 0; i < numParticles; i++) {
        
        Vector2 startPos = {static_cast<float>(GetRandomValue(-screenWidth/2, screenWidth/2)), static_cast<float>(GetRandomValue(-screenHeight/2, screenHeight/2))};
        
        //take perpendicular vector of startPos (1,2) -> (2, -1)
        Vector2 tangentialVector = {startPos.y, -startPos.x};
        //find unit vector
        Vector2 tangentialUnitVector = unitVector(tangentialVector);
        float speed = std::sqrt(G * mainMass / magnitude(startPos));
        Vector2 startVelocity = tangentialUnitVector * speed;

        //circular motion velocity = sqrt(GM/r) tangential to the circle

        Particle newParticle = {
            startPos, 
            startVelocity,
            particleRadius,
            particleMass
        };
        particles.push_back(newParticle);
    }

    particles.push_back(centralParticle);

    

    
    // running loop
    while (!WindowShouldClose()) {
        //update particle positions

        
        float dt = GetFrameTime();
        for (Particle& p: particles) {
            // calculate acceleration due to each mass
            Vector2 totalAccel = {0, 0};
            for (Particle& p2: particles) {
                Vector2 r = p2.position - p.position;
                float distSq = r.x*r.x + r.y*r.y + softening * softening;
                Vector2 acceleration = (r * (G * p2.mass)) / (distSq * std::sqrt(distSq));
                totalAccel = totalAccel + acceleration;
            }
            p.acceleration = totalAccel;
            
            

        }
        for (Particle& p: particles) {
            p.velocity = p.velocity + (p.acceleration * dt);
            p.position = p.position + (p.velocity * dt);
        }
        

        //drawings
        BeginDrawing();
        ClearBackground(BLACK);
        
        for (const Particle& p: particles) {
            
            DrawCircleV(p.position + offset, p.radius, WHITE);
        } 
            
        DrawText(TextFormat("FPS: %d", GetFPS()), 20, 20, 20, RED);
        EndDrawing();
    }

    CloseWindow();

    return 0;

}
