# N-body galaxy simulator (Apple Silicon, C++17, raylib)
OPT ?= -O2
CXX = clang++
CXXFLAGS = -std=c++17 $(OPT) -g
RAYLIB_CFLAGS = $(shell pkg-config --cflags raylib)
RAYLIB_LIBS = $(shell pkg-config --libs raylib)

nbody: src/main.cpp $(wildcard src/*.h)
	$(CXX) $(CXXFLAGS) src/main.cpp -o nbody $(RAYLIB_CFLAGS) $(RAYLIB_LIBS)

# assembly of the whole program (used by bench/kernels.sh to count hot-loop instructions)
asm:
	mkdir -p build
	$(CXX) -std=c++17 $(OPT) -S src/main.cpp -o build/main.s $(RAYLIB_CFLAGS)

# memory microbenchmarks: memory mountain + stride test
memtests:
	mkdir -p build
	$(CXX) -std=c++17 -O2 bench/mountain.cpp -o build/mountain
	$(CXX) -std=c++17 -O2 bench/stride.cpp -o build/stride

# quick headline benchmark: best brute-force kernel on all cores
bench: nbody
	./nbody --bench 15 pool rsqrt0x4gm

clean:
	rm -rf nbody nbody.dSYM build

.PHONY: asm memtests bench clean
