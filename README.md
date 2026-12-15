# Swiss-PdbViewer (DeepView 4.10) Docker Desktop + `1FSV` Energy Minimization Study

A lightweight `linux/amd64` Dockerized **Swiss-PdbViewer (DeepView v4.10)** desktop environment running over **noVNC (`:3001`)** with software OpenGL (`Mesa` + `Wine32`), plus complete reproducible energy-minimization benchmarks, LibreOffice Calc convergence charts, and SPDBV automation scripts for **1FSV** (28-residue synthetic mini-protein FSD-1, **GROMOS96 43B1** in vacuo).

---

## Quick Start

1. Place your `.pdb` files (e.g., `1FSV.pdb`) inside `./data/`.
2. Build and start the container:
   ```bash
   docker compose up -d --build
   ```
3. Open **http://127.0.0.1:3001/vnc.html?autoconnect=1** in your browser.
4. Launch SPDBV inside the desktop (via terminal or `spdbv &`):
   ```bash
   docker exec -d spdbv bash -c "cd /opt/spdbv/SPDBV_4.10_PC && DISPLAY=:1 spdbv"
   ```
5. Stop when finished:
   ```bash
   docker compose stop
   ```

---

## Repository Contents

- [`Dockerfile`](Dockerfile) — Ubuntu 22.04 (`linux/amd64`) + Wine32 + `libgl1:i386` + `libgl1-mesa-dri:i386` (`LIBGL_ALWAYS_SOFTWARE=1`) + Xvfb + Openbox + tint2 + noVNC + official `SPDBV_4.10_PC.zip`
- [`docker-compose.yml`](docker-compose.yml) — Port `3001`, `./data` & `./results` mounts, `restart: "no"`
- [`entrypoint.sh`](entrypoint.sh) — Starts Xvfb (`1280x800x24`), Openbox, tint2, x11vnc, and websockify/noVNC
- [`scripts/`](scripts/) — Verified SPDBV scripting-language automation script (`q1_script_test.txt`)
- [`results/q1_spdbv_summary.csv`](results/q1_spdbv_summary.csv) — Observed GROMOS96 43B1 energy components across all runs
- [`results/Q1_SPDBV_1FSV_Graphs.ods`](results/Q1_SPDBV_1FSV_Graphs.ods) & [`results/Q1_SPDBV_1FSV_Graphs.pdf`](results/Q1_SPDBV_1FSV_Graphs.pdf) — LibreOffice Calc workbook & charts
- [`results/figures/`](results/figures/) — Step-by-step SPDBV GUI screenshots & LibreOffice Calc plots
- [`results/raw_energies/`](results/raw_energies/) — Raw SPDBV `energy.E1` per-residue & total energy reports

---

## Energy Minimization Results on `1FSV.pdb` (GROMOS96 43B1, in vacuo)

Every step-count run was executed from a **freshly reloaded, unmodified `1FSV.pdb`** (`Select -> All` enabled so all 28 Chain `A` residues `GLN1–ARG28` are active).

| Stage | Method | SD Steps | CG Steps | Bonds (kJ/mol) | Angles (kJ/mol) | Torsions (kJ/mol) | Improper (kJ/mol) | Non-Bonded (kJ/mol) | Electrostatic (kJ/mol) | **Total Energy (kJ/mol)** |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Part (a)** | Initial (Unminimized) | `0` | `0` | `123.426` | `159.179` | `297.115` | `54.949` | `-190.55` | `-1194.14` | **`-750.018`** |
| **Part (b)** | Steepest Descent | `100` | `0` | `23.197` | `110.624` | `210.133` | `31.159` | `-710.80` | `-1273.92` | **`-1609.613`** |
| **Part (b)** | **Steepest Descent (Elbow)** | **`1000`** | `0` | `26.676` | `127.954` | `155.740` | `32.221` | `-782.52` | `-1373.80` | **`-1813.734`** |
| **Part (b)** | Steepest Descent | `5000` | `0` | `25.326` | `126.185` | `118.786` | `33.831` | `-797.19` | `-1438.63` | **`-1931.694`** |
| **Part (c)** | Conjugate Gradient | `0` | `10` | `26.492` | `75.980` | `261.350` | `33.283` | `-477.02` | `-1204.79` | **`-1284.703`** |
| **Part (c)** | **Conjugate Gradient (Elbow)** | `0` | **`100`** | `23.197` | `110.624` | `210.133` | `31.159` | `-710.80` | `-1273.92` | **`-1609.613`** |
| **Part (c)** | Conjugate Gradient | `0` | `500` | `26.780` | `125.525` | `169.522` | `31.547` | `-776.00` | `-1348.31` | **`-1770.938`** |
| **Part (e)** | **Combined (`SD 1000 -> CG 100`)** | **`1000`** | **`100`** | `26.474` | `128.442` | `153.282` | `32.266` | `-783.30` | `-1376.93` | **`-1819.770`** |

### Convergence Plots (LibreOffice Calc)

| Steepest Descent Curve | Conjugate Gradient Curve |
| :---: | :---: |
| ![SD Curve](results/figures/fig10_sd_libreoffice_calc_graph.png) | ![CG Curve](results/figures/fig11_cg_libreoffice_calc_graph.png) |

### Elbow Selection & Combined Justification

- **Steepest Descent Elbow (`1000` steps):** Relieves major bond-length (`123.43 -> 26.68`), torsional (`297.12 -> 155.74`), and non-bonded clashes (`-190.55 -> -782.52`), capturing ~90% of the total `5000`-step energy reduction (`1000 -> 5000` improves by only `0.029 kJ/mol/step` due to orthogonal zigzagging).
- **Conjugate Gradient Elbow (`100` steps):** Uses prior gradient directions to converge smoothly toward a deeper local minimum without zigzagging, though CG is less robust on unrelaxed structures if run alone from step `0`.
- **Combined `SD(1000) -> CG(100)` (`-1819.770 kJ/mol`):** Achieves lower potential energy than `SD(1000)` (`-1813.734`) or `CG(500)` (`-1770.938`) alone in just `1,100` combined steps.

---

## SPDBV Scripting Example

Run inside SPDBV via **File → Open Text File...** (click line `1: please do`) or **File → Run Script...** with `1FSV.pdb` loaded:

```text
please do
$F = open file "q1_script_out.txt" in usrstuff for writing;
$E0 = compute in 0 energy;
print on $F "INITIAL_ENERGY=" + (string)$E0;
$SEL = select in 0 all;
$E100 = minimize $SEL with 100 cycles;
print on $F "SD_100=" + (string)$E100;
close file $F;
thank you
```

Verified script output (`results/raw_energies/q1_script_out.txt`):
```text
INITIAL_ENERGY=-750.017883
SD_100=-1612.579712
```
