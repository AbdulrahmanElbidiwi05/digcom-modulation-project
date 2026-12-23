# Part 3 - OFDM System Simulation (MATLAB)

Chain: **info bits -> [repetition coding -> block interleaver] -> mapper -> 256-point IFFT -> cyclic prefix -> channel -> receiver**.
Simulates BER vs `Eb/N0` for **BPSK**, **QPSK**, and **16QAM** across 4 cases:
2 channels (`flat` Rayleigh, `freqsel` frequency-selective Rayleigh) × 2 coding options (uncoded, rate-1/5 repetition).

## Folder Layout (`part3_ofdm/`)
| File | Role |
|---|---|
| `ofdm_config.m`, `ofdm_params.m` | Shared settings (`N = 256`, `Ncp = 64`, `rep = 5`, `EbN0_dB = 0:2:30`) and per-modulation parameters |
| `block_interleave.m`, `block_deinterleave.m` | Row-in / column-out block interleaver and deinterleaver |
| `rep_encode.m`, `rep_decode.m` | Rate-1/5 repetition encoder (with zero-padding) and majority-vote decoder |
| `ofdm_map.m`, `ofdm_demap.m` | Gray-coded BPSK, QPSK, and 16QAM mapper / hard-decision demapper (`Ec = 1` per coded bit) |
| `ofdm_tx.m`, `ofdm_rx.m` | 256-point `ifft` + cyclic prefix insertion, and cyclic prefix removal + `fft` |
| `ofdm_channel.m`, `ofdm_equalize.m` | `awgn`, `flat`, and `freqsel` channel models + noise (`N0/N` per time sample), and 1-tap ZF equalizer (`Y ./ H`) |
| `ofdm_sim.m` | Full simulation for one modulation, channel, coding option, and optional interleaver bypass |
| `ofdm_main.m` | Runs all 4 cases × 3 modulations, plots against theoretical curves, and saves figures to `results/` |
| `theory_ofdm.m` | Theoretical BER curves (`none`, `hard` majority vote, and `soft` MRC) |
| `test_ofdm.m` | Staged self-checks (`test_ofdm` or `test_ofdm(k)` for stages `1..9`) |
| `bitsPerSymbol.m`, `mapper.m`, `demapper.m`, `genNoise.m`, `simBER_rayleigh.m` | Standalone single-carrier Rayleigh helper functions |
| `results/` | Saved output plots (`ofdm_bpsk.png`, `ofdm_qpsk.png`, `ofdm_16qam.png`, `fig2_channel_gains.png`) |

## Design Decisions
| Topic | Decision |
|---|---|
| Subcarriers | All 256 subcarriers used. Coded bits per OFDM symbol: BPSK 256, QPSK 512, 16QAM 1024 |
| Coding | Rate-1/5 repetition, each bit repeated consecutively; info bits per OFDM symbol: BPSK 51 (+1 pad zero), QPSK 102 (+2 pad zeros), 16QAM 204 (+4 pad zeros) |
| Interleaver | Write rows, read columns: `16x16` (BPSK), `32x16` (QPSK), `32x32` (16QAM) |
| Cyclic prefix | `Ncp = 64` (`N/4`) |
| Flat channel | One `h ~ CN(0,1)` per OFDM symbol, shared across all subcarriers |
| Freq-selective channel | Independent `H_k ~ CN(0,1)` per subcarrier, applied in the frequency domain |
| Receiver | Perfect CSI, 1-tap ZF equalizer (`Y ./ H`), hard-decision demapper, majority-vote repetition decoder |
| SNR | `Eb/N0` per **information** bit. Coded: `Eb = 5 * Ec`, so `N0 = 5 / 10^(EbN0/10)` when `Ec = 1` (CP energy not counted) |
| FFT scaling | Standard MATLAB `ifft`/`fft` (`1/N` on IFFT, unscaled FFT); time-domain noise variance is `N0 / N` so post-FFT noise variance per subcarrier is `N0` |

## How to Run
In MATLAB, from `part3_ofdm/`:
```matlab
test_ofdm      % verify all 9 stages
ofdm_main      % generate BER curves and save to results/
```
