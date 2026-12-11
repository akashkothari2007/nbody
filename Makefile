nbody: main.cpp
	clang++ -std=c++17 -O2 main.cpp -o nbody $(shell pkg-config --cflags --libs raylib)