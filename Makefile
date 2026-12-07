nbody: main.cpp nbody.h setups.h
	clang++ -std=c++17 -O2 main.cpp -o nbody $(shell pkg-config --cflags --libs raylib)