# kvu3d: compilation and checks.
#   make cpu         bin/kvu3d_cpu_f32 and bin/kvu3d_cpu_f64 (g++, OpenMP)
#   make cuda        bin/kvu3d_cuda_f32 and bin/kvu3d_cuda_f64 (nvcc); ARCH=sm_89 for an RTX 4090
#   make test        compiles what is needed and runs all the checks on the processor, without a card
#   make test-cuda   the same checks on the card, compared with the processor bit by bit
#   make diagnostic-cuda   if T7 fails on the card: compares what the card computes with its definition
#   make clean
# Variables: CXX, NVCC, ARCH, PYTHON (with NumPy and mpmath), FILS (cores used by the checks, 1 by default).

CXX    ?= g++
NVCC   ?= nvcc
ARCH   ?= native
PYTHON ?= python3
FILS   ?= 1
YM04   ?= tests

# No implicit contraction a*b+c -> fma and no fast-math: the identity of the bits between processor and card depends on it.
OPT    := -march=native -std=c++17 -fopenmp -ffp-contract=off -Wall -Wextra -Wshadow
CUOPT  := -O3 -std=c++17 -arch=$(ARCH) -fmad=false -prec-div=true -prec-sqrt=true -ftz=false -Xcompiler -ffp-contract=off
SOURCE := src/kvu3d.cpp
ESSAIS := bin/kvu3d_simulee_f32 bin/unitaires_f32 bin/unitaires_f64 bin/unitaires_simulee $(if $(wildcard $(YM04)/ym04_moteur.h),bin/temoin_ym04)

.PHONY: aide cpu cuda essais test test-cuda diagnostic-cuda clean
aide:
	@sed -n '1,8p' Makefile

cpu: bin/kvu3d_cpu_f32 bin/kvu3d_cpu_f64
cuda: bin/kvu3d_cuda_f32 bin/kvu3d_cuda_f64
essais: $(ESSAIS)

bin/kvu3d_cpu_f32: $(SOURCE) | bin
	$(CXX) -O3 $(OPT) -DKVU3D_F32 -o $@ $<
bin/kvu3d_cpu_f64: $(SOURCE) | bin
	$(CXX) -O3 $(OPT) -o $@ $<
bin/kvu3d_cuda_f32: src/kvu3d.cu $(SOURCE) | bin
	$(NVCC) $(CUOPT) -DKVU3D_F32 -o $@ $<
bin/kvu3d_cuda_f64: src/kvu3d.cu $(SOURCE) | bin
	$(NVCC) $(CUOPT) -o $@ $<

bin/kvu3d_simulee_f32: $(SOURCE) tests/carte_simulee.h | bin
	$(CXX) -O2 $(OPT) -DKVU3D_F32 -DKVU3D_CARTE_SIMULEE -o $@ $<
bin/unitaires_f32: tests/unitaires.cpp $(SOURCE) | bin
	$(CXX) -O2 $(OPT) -Wno-unused-function -DKVU3D_F32 -o $@ $<
bin/unitaires_f64: tests/unitaires.cpp $(SOURCE) | bin
	$(CXX) -O2 $(OPT) -Wno-unused-function -o $@ $<
bin/unitaires_simulee: tests/unitaires.cpp $(SOURCE) tests/carte_simulee.h | bin
	$(CXX) -O2 $(OPT) -Wno-unused-function -DKVU3D_F32 -DKVU3D_CARTE_SIMULEE -o $@ $<
bin/unitaires_cuda: tests/unitaires.cpp $(SOURCE) | bin
	$(NVCC) -x cu $(CUOPT) -DKVU3D_F32 -o $@ $<
bin/temoin_ym04: tests/temoin_ym04.c $(YM04)/ym04_moteur.h | bin
	$(CC) -std=c11 -O3 -march=native -ffp-contract=off -Wall -I$(YM04) -o $@ $< -lm
bin:
	mkdir -p bin

test: cpu essais
	OMP_NUM_THREADS=$(FILS) $(PYTHON) -B tests/lancer.py
test-cuda: cuda cpu essais
	OMP_NUM_THREADS=$(FILS) $(PYTHON) -B tests/lancer.py --carte
diagnostic-cuda: bin/unitaires_cuda
	$(PYTHON) -B outils/plans_tests.py tests/sorties/exemples
	bin/unitaires_cuda noyaux tests/sorties/exemples/hasard.plan tests/sorties/exemples/tore_tordu.plan

clean:
	rm -rf bin tests/sorties
