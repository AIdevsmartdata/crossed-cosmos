"""Do the checks see the errors? Introduces deliberate errors one at a time into a copy of the engine, recompiles, and
notes the checks of lancer.py that fail. Each line of the result must name at least one of them.

    python tests/mutants.py > tests/mutants.sortie.txt     all the errors, a quarter of an hour on one core
    python tests/mutants.py 3 7                            the third and the seventh
"""
import hashlib
from pathlib import Path
import re
import shutil
import subprocess
import sys

RACINE = Path(__file__).resolve().parents[1]
CONTROLES = ("T0", "T1", "T2", "T7", "T10")
# name, text of the engine, faulty text
ERREURS = [
    ('acceptation de Kennedy-Pendleton sans correction', 'pris = w.u[3] * w.u[3] <= fma_(REEL(-0.5), t, REEL(1));', 'pris = t <= REEL(2);'),
    ('rejet simple : exp(-z t) oublié', ' && -logarithme(w.u[2]) >= z * t;', ';'),
    ('agrafe : ordre inversé pour q', '{ br.a = -c; br.b = -b; br.c = -a; }', '{ br.a = -a; br.b = -b; br.c = -c; }'),
    ('tirages de la direction = premier essai', '4u * essai + 2u, tir.g0', '0u, tir.g0'),
    ('points de mêmes tirages', 'v.copie0 + (uint32_t)copie; t.lien = (uint32_t)e;', '(uint32_t)(copie % v.repliques); t.lien = (uint32_t)e;'),
    ('sommes partielles périmées après un pas complet', 'const bool tout = i == 0 || pas - m.mesure < complet;', 'const bool tout = i == 0;'),
    ('estimateur intégré : I2/I1 sans 1/|V|', 'rapport_sur_z(racine(x)))', 'rapport_i2_i1(racine(x)))'),
    ('pont : signe du décalage de droite', ': cote ? -pont[q] :', ': cote ? pont[q] :'),
    ('voisins : gauche et droite échangées', 'const int w = q + 2 * cote - 1;', 'const int w = q - 2 * cote + 1;'),
    ('voisins : plaquettes sans lien touché oubliées', 'x += d[c] * somme_lignes(v, 4 * c, copie);', 'x += 0 * d[c];'),
    ('classe 1 lue pour la classe 0', 'V = ajouter(V, K[b.cl >> 1], agrafe(v, b, copie));', 'V = ajouter(V, K[(b.cl >> 1) / 2 * 2], agrafe(v, b, copie));'),
    ('erreur-type : R au lieu de R(R-1)', '/= (double)R * (double)(R - 1);', '/= (double)R;'),
    ('moitiés échangées', 'a.demi = i >= m.nmesures / 2;', 'a.demi = i < m.nmesures / 2;'),
    ('pas locaux avec les mauvais liens', 'fin = pas == complet ? t.fin : t.fin_locale;', 'fin = t.fin;'),
    ('coloriage : voisins ignorés pour un lien', 'coul[e] = c;', 'coul[e] = e == 7 ? 0 : c;'),
]


def main():
    copie = RACINE / "tests/mutant"
    shutil.rmtree(copie, ignore_errors=True)
    for x in ("src", "tests", "outils"):
        shutil.copytree(RACINE / x, copie / x, ignore=shutil.ignore_patterns("__pycache__", "sorties", "mutant"))
    shutil.copy(RACINE / "Makefile", copie)
    source = (RACINE / "src/kvu3d.cpp").read_text()
    for f in ("src/kvu3d.cpp", "tests/lancer.py"):
        print(f"{hashlib.sha256((RACINE / f).read_bytes()).hexdigest()}  {f}")
    rien_vu = 0
    for i, (nom, juste, faux) in enumerate(ERREURS, 1):
        if len(sys.argv) > 1 and str(i) not in sys.argv[1:]:
            continue
        if source.count(juste) != 1:
            sys.exit(f"erreur {i}, {nom} : le moteur a changé, texte à adapter")
        (copie / "src/kvu3d.cpp").write_text(source.replace(juste, faux))
        subprocess.run(["make", "-s", "cpu", "essais", f"YM04={RACINE.parent / 'verifications'}"], cwd=copie, check=True)
        p = subprocess.run([sys.executable, "-B", "tests/lancer.py", *CONTROLES], cwd=copie, capture_output=True, text=True)
        vus = re.findall(r"^(T\d+) *ECHEC", p.stdout.split(" contrôles : ")[0], re.M)
        rien_vu += not vus
        print(f"{i:2d} {nom:55} " + (", ".join(f"{t} ({vus.count(t)})" for t in dict.fromkeys(vus)) or "RIEN VU"), flush=True)
    shutil.rmtree(copie)
    sys.exit(bool(rien_vu))


if __name__ == "__main__":
    main()
