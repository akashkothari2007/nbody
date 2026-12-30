#pragma once
// thread pool + how the force loop is split across threads
#include "common.h"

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
