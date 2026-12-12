OPT ?= -O2
nbody: main.cpp
	clang++ -std=c++17 $(OPT) -g main.cpp -o nbody $(shell pkg-config --cflags --libs raylib)