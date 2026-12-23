# Digital Communications - Modulation & OFDM Project (MATLAB)

Baseband simulation of single-carrier modulation schemes (Part 1: AWGN, Part 2: Rayleigh flat fading) and a 256-subcarrier OFDM system (Part 3: Flat & Frequency-Selective Rayleigh fading with optional repetition coding and block interleaving).

Cairo University, Faculty of Engineering, Electronics and Communications Dept. (3rd Year).

---

## Repository Structure

### Root Directory — Parts 1 & 2 (Single-Carrier Modulation)
| File(s) | Description |
|---|---|
| `main.m` | Entry point for Parts 1 & 2; runs all AWGN and Rayleigh simulations and saves figures to `results/` |
| `config.m` | Shared parameters (`N_BITS = 999996`, `EbN0_dB = 0:1:10`, `EbN0_ray_dB = 0:2:40`, `seed = 2026`, plot colors) |
| `gen_bits.m`, `calc_ber.m`, `qfn.m`, `plot_ber.m` | Bit generation, BER calculation, Q-function helper, and semilogy plotting |
| `add_awgn.m`, `rayleigh_channel.m` | Complex AWGN (`N0/2` per dimension) and flat Rayleigh fading (`h ~ CN(0,1)`) channel models |
| `map_bpsk.m`, `demap_bpsk.m` | BPSK mapper and demapper |
| `sim_generic.m`, `sim_rayleigh.m` | Generic single-carrier AWGN and Rayleigh simulation runners |
| `sim_bpsk.m`, `sim_qpsk.m`, `sim_qpsk_fig3.m`, `sim_8psk.m`, `sim_16qam.m`, `sim_bfsk.m` | Part 1 AWGN BER simulations |
| `theory_bpsk.m`, `theory_qpsk.m`, `theory_8psk.m`, `theory_16qam.m`, `theory_bfsk.m` | Part 1 theoretical BER expressions |
| `psd_bfsk.m` | Power spectral density plot for BFSK |
| `sim_bpsk_rayleigh.m`, `sim_qpsk_rayleigh.m`, `sim_16qam_rayleigh.m` | Part 2 Rayleigh flat-fading BER simulations |
| `theory_bpsk_rayleigh.m`, `theory_qpsk_rayleigh.m`, `theory_16qam_rayleigh.m` | Part 2 theoretical Rayleigh BER expressions |
| `bfsk_ber.png`, `bfsk_constellation.png`, `bfsk_psd.png`, `BFSK_Section.docx` | BFSK figures and report section |

### `part3_ofdm/` — Part 3 (OFDM System Simulation)
Full baseband OFDM chain:
`info bits -> [repetition encoder -> block interleaver] -> mapper -> 256-pt IFFT + CP -> channel -> CP removal + FFT -> 1-tap ZF equalizer -> demapper -> [block deinterleaver -> repetition decoder]`

| File(s) | Description |
|---|---|
| `ofdm_main.m` | Entry point for Part 3; simulates BPSK, QPSK, and 16QAM across 4 cases (`flat`/`freqsel` × `uncoded`/`coded`), plots vs theory, and saves figures to `part3_ofdm/results/` |
| `ofdm_config.m`, `ofdm_params.m` | Shared OFDM settings (`N = 256`, `Ncp = 64`, `rep = 5`, `nSym = 2000`, `EbN0_dB = 0:2:30`, `seed = 2026`) and per-modulation parameters |
| `ofdm_sim.m` | Full OFDM Monte Carlo simulation for one modulation, channel type (`'awgn'`, `'flat'`, `'freqsel'`), coding flag, and optional interleaver bypass |
| `ofdm_tx.m`, `ofdm_rx.m` | `N`-point `ifft` + cyclic prefix insertion, and cyclic prefix removal + `fft` |
| `ofdm_channel.m`, `ofdm_equalize.m` | AWGN, flat Rayleigh, and frequency-selective Rayleigh channel models + noise (`N0/N` per time sample), and 1-tap zero-forcing equalizer (`Y ./ H`) |
| `ofdm_map.m`, `ofdm_demap.m` | Gray-coded BPSK, QPSK, and 16QAM mappers/demappers normalized to `Ec = 1` per coded bit |
| `rep_encode.m`, `rep_decode.m` | Rate-1/5 repetition encoder (with zero-padding to `Ncoded`) and hard-decision majority-vote decoder |
| `block_interleave.m`, `block_deinterleave.m` | Row-in / column-out block interleaver (`16x16` BPSK, `32x16` QPSK, `32x32` 16QAM) and inverse |
| `theory_ofdm.m` | Theoretical BER for uncoded, hard-decision coded, and soft-decision MRC OFDM cases |
| `test_ofdm.m` | Staged self-check suite (`test_ofdm` or `test_ofdm(1:9)`) |
| `bitsPerSymbol.m`, `mapper.m`, `demapper.m`, `genNoise.m`, `simBER_rayleigh.m` | Single-carrier Rayleigh helper functions |
| `results/` | Generated OFDM BER plots (`ofdm_bpsk.png`, `ofdm_qpsk.png`, `ofdm_16qam.png`, `fig2_channel_gains.png`) |

---

## How to Run

### Parts 1 & 2 (Single-Carrier)
In MATLAB, from the repository root:
```matlab
main
```
Figures are saved to `results/`.

### Part 3 (OFDM)
In MATLAB, from `part3_ofdm/` (or with `part3_ofdm/` on the MATLAB path):
```matlab
test_ofdm      % run staged verification tests (stages 1-9)
ofdm_main      % run full OFDM simulations and save plots to part3_ofdm/results/
```

---

## Conventions
- **Bit energy normalization:** `Eb = 1` for uncoded single-carrier schemes (`mean(abs(s).^2) = k` bits/symbol). In coded OFDM (`rate = 1/5`), `Ec = 1` per coded bit so `Eb = 5 * Ec` per information bit (`N0 = 5 / 10^(EbN0_dB/10)`).
- **Channel & noise:** Complex Rayleigh fading `h = hr + j*hi` with `hr, hi ~ N(0, 1/2)` (`E[|h|^2] = 1`). Perfect CSI at the receiver.
