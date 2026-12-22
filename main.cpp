#include "raylib.h"
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>
#include <cmath>
#include <chrono>
#include <thread>
#include <atomic>
#include <mutex>
#include <condition_variable>
#include <functional>
#include <queue>
#include <memory>

// Struct of Arrays: one array per field, so each array is packed with only that field
struct Particles {
    // physics
    std::vector<float> x, y;     // position
    std::vector<float> vx, vy;   // velocity
    std::vector<float> ax, ay;   // acceleration
    std::vector<float> mass;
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

// ---------------------------------------------------------------------------
// physics

float TotalEnergy(const Particles& ps, float G, float softening) {
    int n = ps.size();
    float kinetic = 0.0f;
    float potential = 0.0f;

    for (int i = 0; i < n; i++) {
        // kinetic: 1/2 m v^2
        kinetic += 0.5f * ps.mass[i] * (ps.vx[i] * ps.vx[i] + ps.vy[i] * ps.vy[i]);

        // potential: each pair once (j > i), softened to match the force
        for (int j = i + 1; j < n; j++) {
            float dx = ps.x[j] - ps.x[i];
            float dy = ps.y[j] - ps.y[i];
            float dist = std::sqrt(dx * dx + dy * dy + softening * softening);
            potential -= G * ps.mass[i] * ps.mass[j] / dist;
        }
    }

    return kinetic + potential;
}

// ---------------------------------------------------------------------------
// Thread pool (from Desktop/c++/thread.cpp) + waitAll() so a physics step can
// block until every task is done (the barrier before the second kick).
class ThreadPool {
public:
    ThreadPool(int n) {
        for (int i = 0; i < n; i++) threads.emplace_back([this] { worker(); });
    }

    void addTask(std::function<void()> task) {
        {
            std::lock_guard<std::mutex> lock(mtx);
            tasks.push(std::move(task));
            pending++;                       // one more task in flight
        }
        cv.notify_one();
    }

    // block until every task added so far has finished running
    void waitAll() {
        std::unique_lock<std::mutex> lock(mtx);
        doneCv.wait(lock, [this] { return pending == 0; });
    }

    ~ThreadPool() {
        {
            std::lock_guard<std::mutex> lock(mtx);
            done = true;
        }
        cv.notify_all();
        for (auto& t : threads) t.join();
    }

private:
    std::vector<std::thread> threads;
    std::queue<std::function<void()>> tasks;
    std::mutex mtx;
    std::condition_variable cv;       // wakes workers when there's a task
    std::condition_variable doneCv;   // wakes waitAll() when pending hits 0
    int pending = 0;
    bool done = false;

    void worker() {
        while (true) {
            std::function<void()> task;
            {
                std::unique_lock<std::mutex> lock(mtx);
                cv.wait(lock, [this] { return done || !tasks.empty(); });
                if (done && tasks.empty()) return;
                task = std::move(tasks.front());
                tasks.pop();
            }
            task();                          // run without holding the lock
            {
                std::lock_guard<std::mutex> lock(mtx);
                if (--pending == 0) doneCv.notify_all();
            }
        }
    }
};

// how the force loop is split across threads
enum class Mode { Static, Dynamic, Pool };
const int CHUNK = 64; // particles per grab in dynamic / pool modes

__attribute__((noinline))
void ComputeAccelerations(Particles& ps, float G, float softening, int start, int end) {
    #pragma clang fp reassociate(on)
    int n = ps.size();
    float eps2 = softening * softening; // hoisted: computed once, not N^2 times
    for (int i = start; i < end; i++) {
        float psx = ps.x[i]; // hoisted: p's position doesn't change inside the j loop
        float psy = ps.y[i];
        float ax = 0;
        float ay = 0;
        // no i == j check: with softening, the self-pair has dx = dy = 0, so it adds 0
        for (int j = 0; j < n; j++) {
            float dx = ps.x[j] - psx;
            float dy = ps.y[j] - psy;
            float distSq = dx * dx + dy * dy + eps2;
            float inv = 1.0f / (distSq * std::sqrt(distSq)); // ONE divide per pair
            float s = G * ps.mass[j] * inv;
            ax += dx * s;
            ay += dy * s;
        }
        ps.ax[i] = ax;
        ps.ay[i] = ay;
    }
}

void PhysicsStep(Particles& ps, float G, float softening, float dt, int numThreads=1,
                 Mode mode=Mode::Static, ThreadPool* pool=nullptr) {
    int n = ps.size();
    // leapfrog: half kick + drift (old acceleration)
    for (int i = 0; i < n; i++) {
        ps.vx[i] += ps.ax[i] * (dt/2);
        ps.vy[i] += ps.ay[i] * (dt/2);
        ps.x[i] += ps.vx[i] * dt;
        ps.y[i] += ps.vy[i] * dt;
    }

    // recompute accelerations at the new positions
    if (mode == Mode::Static) {
        // spawn per step, equal slices
        std::vector<std::thread> threads;
        for (int t = 0; t < numThreads; t++) {
            int start = (long long)t * n / numThreads;
            int end   = (long long)(t + 1) * n / numThreads;
            threads.emplace_back(ComputeAccelerations, std::ref(ps), G, softening, start, end);
        }
        for (std::thread& th : threads) th.join();   // join ALL before reading results
    } else {
        // dynamic chunks: every worker grabs the next CHUNK particles until none are left,
        // so fast cores just end up doing more chunks than slow ones
        std::atomic<int> next{0};
        auto work = [&ps, &next, G, softening, n] {
            while (true) {
                int start = next.fetch_add(CHUNK);
                if (start >= n) break;
                ComputeAccelerations(ps, G, softening, start, std::min(start + CHUNK, n));
            }
        };
        if (mode == Mode::Dynamic) {
            // spawn per step
            std::vector<std::thread> threads;
            for (int t = 0; t < numThreads; t++) threads.emplace_back(work);
            for (std::thread& th : threads) th.join();
        } else {
            // pool: threads already exist, just hand each one the same work loop
            for (int t = 0; t < numThreads; t++) pool->addTask(work);
            pool->waitAll();                          // barrier before the second kick
        }
    }

    // second half kick (new acceleration)
    for (int i = 0; i < n; i++) {
        ps.vx[i] += ps.ax[i] * (dt/2);
        ps.vy[i] += ps.ay[i] * (dt/2);
    }
}

void Bench(int numParticles, float G, float softening, float dt, int numThreads, Mode mode = Mode::Static) {
   
    Particles ps;
    std::cout << "--------------------------------------" << std::endl;
    std::cout << "N = " << numParticles << std::endl;
    //random repeatable seed
    SetRandomSeed(42);
    
    //particle setup (same random call order as the AoS version, so the starting state is identical)
    ps.reserve(numParticles);

    for (int i = 0; i < numParticles; i++) {
        Vector2 pos = {RandomFloat(-500, 500), RandomFloat(-500, 500)};
        Vector2 vel = {RandomFloat(-10, 10), RandomFloat(-10, 10)};
        float mass = RandomFloat(1, 2);
        ps.add(pos, vel, mass, 2, WHITE);
    }

    //benchmark setup
    ComputeAccelerations(ps, G, softening, 0, numParticles);

    // pool mode: create the threads once, outside the timed loop
    std::unique_ptr<ThreadPool> pool;
    if (mode == Mode::Pool) pool = std::make_unique<ThreadPool>(numThreads);

    auto start = std::chrono::steady_clock::now();
    // depends on N only (never threads) so every thread count runs the same steps -> same checksum
    int iterations = std::max(10, (int)(5.0e9 / ((double)numParticles * (numParticles - 1))));
    for (int i = 0; i < iterations; i++) {
        PhysicsStep(ps, G, softening, dt, numThreads, mode, pool.get());
    }

    auto end = std::chrono::steady_clock::now();
    double seconds = std::chrono::duration<double>(end - start).count();
    double secondsPerStep = seconds/iterations;
     

    
    std::cout << TextFormat("total time: %.9f", seconds) << std::endl;
    std::cout << TextFormat("ms per step: %.9f", (secondsPerStep * 1000)) << std::endl;
    std::cout << TextFormat("interactions per second: %.9f", ((double)numParticles * (numParticles - 1) / secondsPerStep)) << std::endl;

    // checksum: fingerprint of final positions, should match exactly across runs and optimizations
    double checksum = 0;
    for (size_t i = 0; i < ps.size(); i++) checksum += ps.x[i] + ps.y[i];
    std::cout << TextFormat("checksum: %.6f", checksum) << std::endl;

    // one machine-readable line per run, for run_s6.sh
    const char* modeName = mode == Mode::Static ? "static" : mode == Mode::Dynamic ? "dynamic" : "pool";
    std::cout << TextFormat("CSV,%s,%d,%d,%.6f,%.4f,%.6f", modeName, numThreads, numParticles,
                            secondsPerStep * 1000, (double)numParticles * (numParticles - 1) / secondsPerStep / 1e9, checksum) << std::endl;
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
        int numThreads = 1;
        if (argc > 2) {
            numThreads = std::stoi(*(argv + 2));
            std::cout << numThreads << std::endl;
        }
        // optional 3rd arg: static (default) | dynamic | pool
        Mode mode = Mode::Static;
        if (argc > 3) {
            std::string m = argv[3];
            if (m == "dynamic") mode = Mode::Dynamic;
            else if (m == "pool") mode = Mode::Pool;
        }
        for (int n : {1000, 2000, 4000, 8000, 16000}) Bench(n, G, softening, dt, numThreads, mode);


        return 0;

    } else {
        //normal drawing shit
        Particles ps;
        //partcle setup
        ps.reserve(5000);

        GalaxyConfig cfg1;
        cfg1.center = {-600, 0};
        cfg1.velocity = {30, 15};
        MakeGalaxy(ps, cfg1, G, softening);

        GalaxyConfig cfg2;
        cfg2.center = {600, 0};
        cfg2.velocity = {-60, -10};
        MakeGalaxy(ps, cfg2, G, softening);
    

        //window setup
        InitWindow(screenWidth, screenHeight, "N-Body Particle Sim");
        SetTargetFPS(60);

        // offscreen buffer for trails: we fade it a little each frame instead of clearing it
        RenderTexture2D trails = LoadRenderTexture(screenWidth, screenHeight);
        BeginTextureMode(trails);
        ClearBackground(BLACK);
        EndTextureMode();


        // initial accelerations so the first half kick has something to use
        ComputeAccelerations(ps, G, softening, 0, ps.size());

        float startingEnergy = TotalEnergy(ps, G, softening);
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
                PhysicsStep(ps, G, softening, dt);
                accumulator -= dt;
            }

            // check total energy every second to see drift
            if (energyAccumulator > 1) {
                float newEnergy = TotalEnergy(ps, G, softening);
                driftPercent = ((newEnergy - startingEnergy) / std::fabs(startingEnergy)) * 100;
                energyAccumulator = 0;
            }


            //drawings
            // 1) draw into the trail buffer: darken last frame a bit, then add particles with glow
            BeginTextureMode(trails);
            DrawRectangle(0, 0, screenWidth, screenHeight, Fade(BLACK, 0.25f)); // lower = longer trails

            BeginBlendMode(BLEND_ADDITIVE); // overlapping particles add up and glow
            for (size_t i = 0; i < ps.size(); i++) {
                // short line from last frame's spot to now: continuous trails instead of beads
                // (cores have no color, so they leave no trail)
                Vector2 screenPos = Vector2{ps.x[i], ps.y[i]} + offset;
                Vector2 tail = screenPos - Vector2{ps.vx[i], ps.vy[i]} * (1.0f / 60.0f);
                DrawLineEx(tail, screenPos, ps.radius[i], Fade(ps.color[i], 0.45f));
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
            for (size_t i = 0; i < ps.size(); i++) {
                if (ps.mass[i] <= 1000) continue;
                Vector2 screenPos = Vector2{ps.x[i], ps.y[i]} + offset;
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
