#include <iostream>
#include <vector>
#include <chrono>
#include <cstdint>

int main() {

    for (size_t bytes = 4 * 1024; bytes <= 256ull * 1024 * 1024; bytes *= 2) {
        size_t n = bytes/ sizeof(uint32_t);
        std::vector<uint32_t> data(n, 1);
        uint32_t sum = 0;
        //warmup
        for (uint32_t d : data) {
            sum += d;
        }

        size_t reps = (1024ull * 1024 * 1024) / bytes; //1gb
        auto start = std::chrono::steady_clock::now();
        for (size_t i = 0; i < reps; i++) {
            
            for (uint32_t d : data) {
                sum += d;
            }
        }
        auto end = std::chrono::steady_clock::now();
        double seconds = std::chrono::duration<double>(end-start).count();
        
        double gbps = (bytes * reps) / (1024ull * 1024 * 1024) / seconds;

        std::cout << "------------------------------" << std::endl;
        std::cout << "Size: " << (bytes / 1024) << "KB, " << (bytes / 1024 / 1024) << "MB" << std::endl;
        std::cout << "GBPS: " << gbps << std::endl;
        std::cout << sum << std::endl;



    }

    return 0;
}