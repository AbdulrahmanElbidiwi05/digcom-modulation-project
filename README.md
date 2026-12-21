# Digital Communications: Modulation Project



| Part | Topic | Owner |
|---|---|---|
| 1 | Single-carrier modulation over AWGN: BPSK, QPSK, 8PSK, 16QAM, BFSK (BER, constellations, PSD) | Ahmed Hassan |
| 2 | BPSK, QPSK and 16QAM over a Rayleigh flat-fading channel | Amin Mohammed |
| 3 | OFDM (256-point IFFT, coding, interleaver, two fading channels) | *(name)* |
| 4 | Channel coding over AWGN: BPSK + Hamming (7,4) and (15,11), 16QAM and QPSK + BCH (255,131) | Amin Mohammed |


---

## 1. Quick start

```matlab
% 1) Clone the repository and open MATLAB in the repo folder (all files live in one folder)
% 2) Check that the modem library works:
test_modem                      % every line must print: loopback OK = 1

% 3) Run all of Part 1:
main_part1                      % makes the figures and saves them as PNG files

% 4) Run all of Part 2:
main_part2                      % BER over Rayleigh fading, saved as PNG files

% 5) Run all of Part 4 (needs the Communications Toolbox):
main_part4                      % coded BER curves, saved as PNG files
```

All files are in one folder, so no `addpath` is needed. Keep any new script in the same folder as the modem files.

The BER simulations take the longest. For a quick test, lower the number of bits (last argument of `plotBER`, for example `2e5`).

---

## 2. The modem library

### 2.1 Supported modulations

| `modType` | Bits per symbol | Eb returned by `mapper` | Mapping |
|---|---|---|---|
| `'BPSK'` | 1 | 1 | bit 0 → -1, bit 1 → +1 |
| `'QPSK'` | 2 | 1 | b0 sets I, b1 sets Q (0 → -1, 1 → +1). Gray, as in the project figure |
| `'8PSK'` | 3 | 1/3 | Gray labels on a unit circle, as in the project figure |
| `'16QAM'` | 4 | 2.5 | (b0 b1) sets I and (b2 b3) sets Q, levels -3, -1, +1, +3 (Gray: 00, 01, 11, 10) |
| `'BFSK'` | 1 | 1 | Signal-space coordinates: bit 0 → `1`, bit 1 → `1j`. The two axes are φ1 and φ2, **not** I and Q |

### 2.2 `mapper`

```matlab
[s, Eb] = mapper(bits, modType)
```

| Argument | Meaning |
|---|---|
| `bits` | Vector of 0/1. Its length must be a multiple of the bits per symbol |
| `modType` | One of the names in the table above (not case sensitive) |
| `s` | Row vector of complex symbols |
| `Eb` | Average energy per bit of the constellation (see the table) |

### 2.3 `demapper`

```matlab
bits = demapper(r, modType)
```

Minimum-distance hard decisions. `r` is the received symbol vector, **already compensated for the channel**
and on the same scale as the output of `mapper`. BPSK uses only the real part of `r`.
The output is a row vector of 0/1.

### 2.4 `genNoise`

```matlab
n = genNoise(sz, No)
```

Complex white Gaussian noise with variance `No/2` on **each** of the real and imaginary parts.
`sz` is the output size, for example `size(s)` or `[1 N]`.

### 2.5 `bitsPerSymbol`

```matlab
kb = bitsPerSymbol(modType)
```

Returns 1, 2, 3 or 4 (see the table in 2.1).

---

## 3. Conventions (please follow them)

Most "my curve is wrong" problems come from one of these.

1. **Bits are 0/1 vectors**, and their length is a multiple of the bits per symbol.
2. **Set the noise level with `No = Eb / EbNo`**, where `Eb` is the value returned by `mapper` and `EbNo` is the **linear** ratio (`10^(EbNo_dB/10)`). Never hard-code `Eb`, because it differs per scheme.
3. **Noise is complex with variance `No/2` per dimension.** Use `genNoise`.
4. **Give `demapper` channel-compensated symbols** (for example `y ./ h` for a flat fading channel).
5. **`Eb` is the energy per bit at the mapper input.** If your system adds a repetition code or a cyclic prefix, convert to energy per *information* bit yourself before you set `No`.

## 4. Usage examples

### Part 2 pattern: Rayleigh flat fading

```matlab
N = 1e6;   EbNo_dB = 0:2:30;   mod = 'QPSK';

bits = randi([0 1], 1, N);
[s, Eb] = mapper(bits, mod);

BER = zeros(size(EbNo_dB));
for k = 1:numel(EbNo_dB)
    No = Eb / 10^(EbNo_dB(k)/10);
    h  = (randn(size(s)) + 1j*randn(size(s))) / sqrt(2);   % Rayleigh, E|h|^2 = 1
    y  = h .* s + genNoise(size(s), No);
    r  = y ./ h;                                           % channel is known at the receiver
    BER(k) = mean(demapper(r, mod) ~= bits);
end
```

### Part 3 pattern: OFDM

```matlab
X = mapper(bitsIn, '16QAM');        % frequency-domain symbols (one per subcarrier)
% ... IFFT, cyclic extension, channel, remove extension, FFT, per-subcarrier compensation ...
rxBits = demapper(Xeq, '16QAM');    % Xeq = compensated symbols after the FFT
```

---

## 5. Part 1 functions

| Function | What it does |
|---|---|
| `simBER(modType, EbNo_dB, N)` | Simulated BER over AWGN for one scheme. Returns a vector with one value per Eb/No |
| `theoryBER(modType, EbNo_dB)` | Theoretical BER (exact for BPSK, QPSK, BFSK; tight Gray-coded approximation for 8PSK and 16QAM) |
| `plotBER(modList, EbNo_dB, N)` | BER vs Eb/No, simulation (markers) and theory (dashed). `modList` is a cell array, for example `{'BPSK','QPSK'}`, or one name |
| `plotQPSKcompare(EbNo_dB, N)` | QPSK Figure 2 (Gray) vs Figure 3 (non-Gray) on one graph, both fed with the same noise |
| `plotConstellation(modType, EbNo_dB, nSym)` | Labeled ideal points and noisy received samples. `nSym` is optional (default 2000) |
| `plotPSD(modType, Nseg)` | Simulated PSD of the baseband equivalent signal, with theory. Frequency axis in units of 1/Tb. `Nseg` is optional (default 500) |
| `centerAxes(xName, yName)` | Moves the axes to the origin (used by the constellation plots) |
| `main_part1` | Runs everything required in the Part 1 PDF and saves the figures |

Examples:

```matlab
plotBER({'BPSK','QPSK','8PSK','16QAM'}, 0:12, 1.2e6);   % BER of the four schemes
plotBER('BFSK', 0:12, 2e6);                              % BFSK alone
plotConstellation('16QAM', 8);                           % at Eb/No = 8 dB
plotPSD('QPSK');
```

To get the constellation and PSD of another scheme, change the variable `chosen` at the top of `main_part1.m`.

### Figures produced by `main_part1`

| File | Content |
|---|---|
| `ber_all.png` | BER of BPSK, QPSK, 8PSK, 16QAM with theory |
| `ber_qpsk_compare.png` | QPSK Figure 2 vs Figure 3 |
| `ber_bfsk.png` | BFSK BER with theory |
| `psd_bfsk.png` | BFSK PSD |
| `const_<scheme>.png`, `psd_<scheme>.png` | Constellation and PSD of the chosen scheme |

---

## 5b. Part 2 functions (Rayleigh flat fading)

Model: `y = h.*s + n`, with `h = hr + j*hi`, `hr, hi ~ N(0, 1/2)` (so `|h|` is Rayleigh and `E|h|^2 = 1`),
a new `h` for every symbol, and complex AWGN from `genNoise`. The receiver knows `h` and compensates with `r = y ./ h`
before calling `demapper` (convention 4). Supported schemes: BPSK, QPSK, 16QAM.

| Function | What it does |
|---|---|
| `simBER_rayleigh(modType, EbNo_dB, N)` | Simulated BER over Rayleigh fading with channel inversion. Returns one value per Eb/No |
| `theoryBER_rayleigh(modType, EbNo_dB)` | Theoretical BER over Rayleigh fading, exact for BPSK, QPSK and Gray 16QAM (for 16QAM the nearest-neighbour term alone is 5 to 13 % too low under fading, so all three erfc terms are used) |
| `plotBER_rayleigh(modList, EbNo_dB, N)` | BER vs Eb/No: simulation (markers), Rayleigh theory (dashed), AWGN theory (dotted). `modList` is a cell array or one name |
| `main_part2` | Runs everything required in the Part 2 PDF and saves the figures |

`main_part2` needs `mapper`, `demapper`, `genNoise` and `theoryBER` (all in the same folder).

```matlab
plotBER_rayleigh({'BPSK','QPSK','16QAM'}, 0:2:30, 2e6);   % all three schemes
```

### Figures produced by `main_part2`

| File | Content |
|---|---|
| `ber_rayleigh_bpsk.png` | BPSK BER over Rayleigh fading with theory |
| `ber_rayleigh_all.png` | BPSK, QPSK and 16QAM BER over Rayleigh fading with theory |

---

## 5c. Part 4 functions (channel coding)

Chain: info bits -> `encode` / `bchenc` -> `mapper` -> AWGN -> `demapper` (hard decisions) -> `decode` / `bchdec` -> BER.
Eb/No is the energy per **information** bit (convention 5): the mapper's `Eb` is per *coded* bit, so
`No = Eb / (R * EbNo)` with `R = k/n`. A code is described by a struct with fields `type` (`'hamming'` or `'bch'`), `n`, `k`, `t`.
Needs the Communications Toolbox (`encode`, `decode`, `bchenc`, `bchdec`, `gf`).

| Function | What it does |
|---|---|
| `simBER_coded(modType, code, EbNo_dB, nBlocks)` | Simulated BER with a block code. `nBlocks` is the number of codewords per point |
| `theoryBER_coded(code, modType, EbNo_dB)` | Approximate post-decoding BER (hard decision, independent channel bit errors) |
| `plotBER_coded(runs, EbNo_dB, ttl)` | Coded simulation (markers), coded theory (dashed), uncoded theory (black). `runs` is a struct array with fields `name, mod, code, nBlocks` |
| `main_part4` | Prints the minimum distance of the Hamming codes and saves the three figures below |

The BCH decoder is slow. For a quick test lower `nInfo` and `nBlocksB` at the top of `main_part4.m`.

| File | Content |
|---|---|
| `ber_hamming74.png` | BPSK with Hamming (7,4) vs uncoded BPSK |
| `ber_hamming1511.png` | BPSK with Hamming (15,11) vs uncoded BPSK |
| `ber_bch255131.png` | 16QAM and QPSK with BCH (255,131) vs uncoded |

### Results (read from the figures; the full run took about 6 minutes)

Eb/No is per information bit. "Crossover" is the Eb/No above which the coded system beats the uncoded one with the same modulation.

| System | Crossover | BER at 8 dB, coded vs uncoded | Coding gain |
|---|---|---|---|
| BPSK + Hamming (7,4) | about 6 dB | 1.1e-4 vs 1.9e-4 | about 0.5 dB at BER 1e-5 |
| BPSK + Hamming (15,11) | about 4 dB | 2.8e-5 vs 1.9e-4 | about 1 dB at BER 1e-5 |
| QPSK + BCH (255,131) | about 3.5 dB | well below 1e-6 (at 5 dB: 1.2e-4 vs 6e-3) | about 3 dB at BER 1e-4 |
| 16QAM + BCH (255,131) | about 6.7 dB | 3.7e-4 vs 9e-3 | about 4 dB at BER 1e-4 |

The simulation markers follow the theory curves. The theory is an approximation (hard decisions, independent bit errors), so points with only a few errors, such as the last marker of each curve, differ slightly from it.

### Answers to the Part 4 questions

**(a) Minimum distance of the (7,4) Hamming code.** `main_part4` finds it by listing every non-zero codeword and taking the smallest weight: `dmin = 3`. The same holds for (15,11) and for every Hamming code. A code with `dmin = 3` corrects 1 error or detects 2. (For comparison, the BCH (255,131) code has t = 18, so `dmin >= 2t+1 = 37`.)

**(b) Is the (7,4) code recommended for a lower BER with the same energy, ignoring transmit time?** Only marginally. The code has rate 4/7, so each transmitted bit gets only 57 % of the energy (-2.4 dB). That raises the raw channel error rate, and correcting a single error per block is not enough to make up for it below about 6 dB, where the coded curve is *worse* than uncoded. Above 6 dB it is better, but the gain is small: about 0.5 dB at BER 1e-5, and at 8 dB the BER drops only from 1.9e-4 to 1.1e-4. It also needs 7/4 = 1.75 times as many transmitted bits. It is worth using only when the system works above about 6 dB and every fraction of a dB matters.

**(c) Is the (15,11) code recommended?** Yes, more clearly than (7,4). Its crossover is lower (about 4 dB) and its gain is larger: about 1 dB at BER 1e-5, and at 8 dB the BER drops from 1.9e-4 to 2.8e-5 (about 7 times lower). It has the same `dmin = 3`, but its rate is higher (11/15, so only a -1.35 dB energy penalty) and it needs only 15/11 = 1.36 times the transmit time. Below about 4 dB it is still worse than uncoded.

**16QAM vs QPSK with the (255,131) BCH code.** Both curves fall very steeply once the code can correct most errors, but QPSK gets there about 3 dB earlier (BER 1e-3 at about 4.6 dB for QPSK and about 7.7 dB for 16QAM). The reason is the energy margin: 16QAM points are closer together for the same energy per bit. In exchange, 16QAM sends 4 coded bits per symbol instead of 2, so it needs half the symbols (time or bandwidth) for the same message. A fair comparison at the same throughput is coded 16QAM against *uncoded* QPSK: both carry about 2 information bits per symbol (4 x 131/255 = 2.06), and coded 16QAM beats uncoded QPSK only above about 8 dB. Coding is useful for both, but 16QAM needs a higher operating point to benefit.


---

## 6. Testing

`test_modem.m` sends random bits through `mapper` and then `demapper` with **no noise** and checks:

- the bits come back unchanged (`loopback OK = 1`),
- the `Eb` returned by `mapper` equals the measured energy per bit (1, 1, 0.333, 2.5, 1 for BPSK, QPSK, 8PSK, 16QAM, BFSK).

Run it after **every** change to the modem files (`mapper.m`, `demapper.m`, `genNoise.m`, `bitsPerSymbol.m`).

## 7. Adding a new modulation

1. Add a `case` to `mapper.m` (symbols and `Eb`).
2. Add the matching `case` to `demapper.m`.
3. Add it to `bitsPerSymbol.m`.
4. Add its theory formula to `theoryBER.m` if it applies to AWGN.
5. Add it to the list in `test_modem.m` and run the test.

## 8. Common problems

| Symptom | Likely cause |
|---|---|
| BER stays near 0.5 | Wrong `No` (check convention 2) or `demapper` got symbols that were not compensated (convention 4) |
| Curve shifted left or right of theory | `Eb` hard-coded instead of taken from `mapper`, or a dB/linear mix-up |
| Error about `reshape` | Number of bits is not a multiple of the bits per symbol |
| "Undefined function mapper" | MATLAB's current folder is not the project folder |
| Points missing at high Eb/No | Zero errors cannot be drawn on a log axis. Increase the number of bits |
| Memory error in 8PSK | Reduce the number of bits `N` (the demapper builds an 8 × N distance matrix) |


