// N-body galaxy simulator: GUI + headless benchmark
#include "common.h"
#include "particles.h"
#include "scene.h"
#include "threading.h"
#include "kernels.h"
#include "barnes_hut.h"
#include "physics.h"
#include "bench.h"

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
        // optional 4th arg: exact (default) | neon | nodiv | rsqrt0 | rsqrt1 | rsqrt2 | <any of those>x4
        if (argc > 4 && !SetKernel(argv[4])) { std::cout << "unknown kernel " << argv[4] << std::endl; return 1; }
        // optional 5th arg: theta for Barnes-Hut (default 0.5)
        if (argc > 5) gTheta = std::stof(argv[5]);
        // particle counts: default 1000..16000, or set NB_NS="1000,4000,64000"
        std::vector<int> ns = {1000, 2000, 4000, 8000, 16000};
        if (const char* env = std::getenv("NB_NS")) {
            ns.clear();
            std::string str = env;
            size_t pos = 0;
            while (pos < str.size()) { size_t c = str.find(',', pos); if (c == std::string::npos) c = str.size(); ns.push_back(std::stoi(str.substr(pos, c - pos))); pos = c + 1; }
        }
        for (int n : ns) Bench(n, G, softening, dt, numThreads, mode);


        return 0;

    } else {
        // GUI: two galaxies colliding. Flags (all optional):
        //   --kernel NAME     force kernel (default exact; best brute force = rsqrt0x4gm, Barnes-Hut = bhsorted)
        //   --threads T       threads for the force loop (default 1; uses the thread pool + dynamic chunks)
        //   --particles N     total particles across both galaxies (default 4000)
        //   --theta X         Barnes-Hut opening angle (default 0.5)
        int numThreads = 1;
        int totalParticles = 4000;
        for (int a = 1; a + 1 < argc; a += 2) {
            std::string flag = argv[a], val = argv[a + 1];
            if (flag == "--kernel") { if (!SetKernel(val)) { std::cout << "unknown kernel " << val << std::endl; return 1; } }
            else if (flag == "--threads") numThreads = std::max(1, std::stoi(val));
            else if (flag == "--particles") totalParticles = std::max(2, std::stoi(val));
            else if (flag == "--theta") gTheta = std::stof(val);
            else { std::cout << "unknown flag " << flag << std::endl; return 1; }
        }
        std::unique_ptr<ThreadPool> pool;
        if (numThreads > 1) pool = std::make_unique<ThreadPool>(numThreads);
        Mode mode = numThreads > 1 ? Mode::Pool : Mode::Static;

        Particles ps;
        ps.reserve(totalParticles + 2);

        GalaxyConfig cfg1;
        cfg1.center = {-600, 0};
        cfg1.velocity = {30, 15};
        cfg1.count = totalParticles / 2;
        MakeGalaxy(ps, cfg1, G, softening);

        GalaxyConfig cfg2;
        cfg2.center = {600, 0};
        cfg2.velocity = {-60, -10};
        cfg2.count = totalParticles - totalParticles / 2;
        MakeGalaxy(ps, cfg2, G, softening);

        // total energy is an O(N^2) sum, too slow to recompute every second for huge N
        const bool trackEnergy = ps.size() <= 20000;
    

        //window setup
        InitWindow(screenWidth, screenHeight, "N-Body Particle Sim");
        SetTargetFPS(60);

        // offscreen buffer for trails: we fade it a little each frame instead of clearing it
        RenderTexture2D trails = LoadRenderTexture(screenWidth, screenHeight);
        BeginTextureMode(trails);
        ClearBackground(BLACK);
        EndTextureMode();


        // initial accelerations so the first half kick has something to use
        PrepareGm(ps, G);
        if (gPrepare) gPrepare(ps, G);
        gKernel(ps, G, softening, 0, ps.size());

        float startingEnergy = trackEnergy ? TotalEnergy(ps, G, softening) : 0;
        float driftPercent = 0;
        float simSeconds = 0;   // seconds elapsed, for the terminal drift log


        // running loop
        while (!WindowShouldClose()) {
            //update particle positions

            float frame_time = GetFrameTime();
            energyAccumulator += frame_time;

            frame_time = std::min(frame_time, 0.1f); //one really laggy frame, could build up the accumulator, run a bunch of physics steps and cause this frame to lag as well
            accumulator += frame_time;

            // however many physics steps passed compute for each one, decoupling frame and physics
            while (accumulator >= dt) {
                PhysicsStep(ps, G, softening, dt, numThreads, mode, pool.get());
                accumulator -= dt;
            }

            // check total energy every second to see drift
            if (trackEnergy && energyAccumulator > 1) {
                float newEnergy = TotalEnergy(ps, G, softening);
                driftPercent = ((newEnergy - startingEnergy) / std::fabs(startingEnergy)) * 100;
                simSeconds += 1;
                std::cout << TextFormat("t=%3.0fs kernel=%s drift=%.4f%%", simSeconds, gKernelName, driftPercent) << std::endl;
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
            if (trackEnergy) DrawText(TextFormat("ED: %.3f%%", driftPercent), 20, 50, 20, RED);
            else DrawText("ED: off (N > 20000)", 20, 50, 20, RED);
            DrawText(TextFormat("kernel: %s | %d particles | %d threads", gKernelName, (int)ps.size(), numThreads), 20, 80, 20, RED);
            EndDrawing();
        }

        UnloadRenderTexture(trails);
        CloseWindow();

        return 0;
    }

}
