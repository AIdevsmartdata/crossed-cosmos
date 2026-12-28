// carte_simulee.h (simulated card): the small part of CUDA used by src/kvu3d.cpp, played by the processor, to test the "card"
// code path without a card (grids and blocks, copies between memories, batches). It is stricter than a real card:
//   - the memory of the card is closed to the host: using it outside a kernel or a copy stops the program;
//   - each allocation ends right against a closed page: reading or writing beyond it stops the program;
//   - a new allocation is full of NaN: nothing is assumed to be zero;
//   - the kernels wait in a queue until the next synchronisation or copy;
//   - the threads of a kernel run in a shuffled order: a result that depended on it would differ from that of the processor.
#pragma once
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <functional>
#include <map>
#include <vector>
#include <sys/mman.h>
#include <unistd.h>

#define __host__
#define __device__
#define __global__ static
#define KV_BLOC 24     // small values, so that all the splittings are used
#define KV_GRILLE_Y 5
#define KV_LANCER_NOYAU(noyau, gx, gy, v, a) carte_simulee::lancer(noyau, gx, gy, v, a)

struct dim3 { unsigned x, y, z; };
static dim3 blockIdx, threadIdx;
static const dim3 blockDim = {KV_BLOC, 1, 1};
enum cudaError_t { cudaSuccess = 0, cudaErrorInvalidValue = 1, cudaErrorMemoryAllocation = 2 };
enum cudaMemcpyKind { cudaMemcpyHostToDevice = 1, cudaMemcpyDeviceToHost = 2 };
struct cudaDeviceProp { char name[256]; size_t totalGlobalMem; };

namespace carte_simulee {
struct Zone { char *base; size_t pages, octets; };
static std::map<const char *, Zone> zones;  // keyed by the address returned
static std::vector<std::function<void()>> file;
static uint64_t alea = 1;

[[noreturn]] inline void faute(const char *quoi) {
  fprintf(stderr, "carte simulée : %s\n", quoi);
  abort();
}
inline bool sur_la_carte(const void *p, size_t n) {
  auto z = zones.upper_bound((const char *)p);
  if (z == zones.begin()) return false;
  --z;
  return (const char *)p + n <= z->first + z->second.octets;
}
inline void droits(int d) {
  for (auto &z : zones)
    if (mprotect(z.second.base, z.second.pages, d)) faute("mprotect refusé");
}
inline void vider() {
  if (file.empty()) return;
  droits(PROT_READ | PROT_WRITE);
  for (auto &noyau : file) noyau();
  file.clear();
  droits(PROT_NONE);
}
inline size_t libre() {
  const char *s = getenv("KVU3D_SIMULEE_OCTETS");  // size of the simulated memory
  size_t total = s ? (size_t)strtoull(s, nullptr, 10) : (size_t)1 << 30, pris = 0;
  for (auto &z : zones) pris += z.second.octets;
  return total > pris ? total - pris : 0;
}
template <class V, class A> void lancer(void (*noyau)(V, A), int gx, int gy, const V &v, const A &a) {
  if (gx < 1 || gy < 1 || gy > KV_GRILLE_Y) faute("grille invalide");
  const void *p[] = {v.U, v.lien, v.bras_debut, v.bras, v.K, v.dK, v.dK64, v.decalage, v.plaq, v.brut, v.touches, v.groupe, v.seg,
                     v.partiel, v.partiel_t, v.cumul, v.cumul_pont, v.serie, v.serie_v, v.norme};
  for (const void *q : p)
    if (q && !sur_la_carte(q, 1)) faute("un noyau reçoit une adresse de l'hôte");
  file.push_back([=] {
    const uint64_t n = (uint64_t)gx * gy * KV_BLOC;
    uint64_t pas = 0, x, y;
    do {  // i -> pas i + pas (mod n), with pas coprime to n: a permutation of the threads
      alea = alea * 6364136223846793005u + 1442695040888963407u;
      pas = (alea >> 33) % n + 1;
      for (x = n, y = pas; y;) { const uint64_t r = x % y; x = y; y = r; }
    } while (x != 1);
    for (uint64_t i = 0, f = pas % n; i < n; ++i, f = (f + pas) % n) {
      threadIdx.x = (unsigned)(f % KV_BLOC);
      blockIdx.x = (unsigned)(f / KV_BLOC % gx);
      blockIdx.y = (unsigned)(f / KV_BLOC / gx);
      noyau(v, a);
    }
  });
}
}  // namespace carte_simulee

inline const char *cudaGetErrorString(cudaError_t e) { return e == cudaErrorMemoryAllocation ? "mémoire épuisée" : "valeur invalide"; }
inline cudaError_t cudaGetLastError() { return cudaSuccess; }
inline cudaError_t cudaDeviceSynchronize() { carte_simulee::vider(); return cudaSuccess; }
inline cudaError_t cudaMalloc(void **p, size_t n) {
  using namespace carte_simulee;
  if (n > libre()) return cudaErrorMemoryAllocation;
  const size_t page = (size_t)sysconf(_SC_PAGESIZE), pages = (n + page - 1) / page * page;
  char *b = (char *)mmap(nullptr, pages + page, PROT_NONE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
  if (b == MAP_FAILED) return cudaErrorMemoryAllocation;
  mprotect(b, pages, PROT_READ | PROT_WRITE);
  memset(b, 0xff, pages);
  mprotect(b, pages, PROT_NONE);
  char *adresse = b + pages - n;  // ends right against the closed page
  zones[adresse] = Zone{b, pages, n};
  *p = adresse;
  return cudaSuccess;
}
inline cudaError_t cudaFree(void *p) {
  using namespace carte_simulee;
  if (!file.empty()) faute("mémoire libérée avant la fin des noyaux");
  auto z = zones.find((const char *)p);
  if (z == zones.end()) return cudaErrorInvalidValue;
  munmap(z->second.base, z->second.pages + (size_t)sysconf(_SC_PAGESIZE));
  zones.erase(z);
  return cudaSuccess;
}
inline cudaError_t cudaMemset(void *p, int x, size_t n) {
  using namespace carte_simulee;
  if (!sur_la_carte(p, n)) return cudaErrorInvalidValue;
  vider();
  droits(PROT_READ | PROT_WRITE);
  memset(p, x, n);
  droits(PROT_NONE);
  return cudaSuccess;
}
inline cudaError_t cudaMemcpy(void *vers, const void *depuis, size_t n, cudaMemcpyKind sens) {
  using namespace carte_simulee;
  if (sur_la_carte(vers, n) != (sens == cudaMemcpyHostToDevice) || sur_la_carte(depuis, n) != (sens == cudaMemcpyDeviceToHost)) return cudaErrorInvalidValue;
  vider();
  droits(PROT_READ | PROT_WRITE);
  memcpy(vers, depuis, n);
  droits(PROT_NONE);
  return cudaSuccess;
}
inline cudaError_t cudaMemGetInfo(size_t *l, size_t *t) { *l = *t = carte_simulee::libre(); return cudaSuccess; }
inline cudaError_t cudaGetDevice(int *n) { *n = 0; return cudaSuccess; }
inline cudaError_t cudaGetDeviceProperties(cudaDeviceProp *d, int) {
  snprintf(d->name, sizeof d->name, "carte simulée");
  d->totalGlobalMem = carte_simulee::libre();
  return cudaSuccess;
}
inline cudaError_t cudaRuntimeGetVersion(int *v) { *v = 0; return cudaSuccess; }
