# Task relevance of proportion compatibility effects on the posterior N2 (N2p)

Stimulus presentation code for the EEG experiment on the task relevance of proportion compatibility effects on the posterior N2 (N2p).

## Requirements

- Ubuntu 18.04.2 LTS
- GNU Octave 4.2.2
- Psychophysics Toolbox version 3 (Psychtoolbox-3; version 3.0.15)
- A USB-serial adapter at `/dev/ttyUSB0` for event triggers (DTR line)
- A USB keyboard. The program automatically selects a device whose name contains "USB" and excludes auxiliary devices whose names contain "Control", "Consumer", "System", or "Mouse".

## Files

| File | Description |
| --- | --- |
| `PerformExp.m` | Main program. Runs the practice session or the main session for a given counterbalancing order. |
| `Exp.m` | Runs a single block and writes the data file. |
| `randseq.m` | Generates the trial sequence of a block. |
| `makestim.m` | Creates the set of stimuli (including oddball targets) for a block. |
| `stimselection.m` | Selects the next stimulus under the sequence constraints. |
| `loadtex.m` | Loads the stimulus images of a letter set. |
| `TrigerOn.m` / `TrigerOff.m` | Opens / closes the serial port used for triggers. |
| `ExpClose.m` | Closes the screen when the program is interrupted. |
| `image/1/`, `image/2/` | Stimulus images and start screens for letter set 1 (E, P, N, G) and letter set 2 (F, H, M, J). `start1.JPG`: flanker task; `start2.JPG`: oddball task. |

## Running the experiment

Run the scripts in the folder containing the files.

```matlab
TrigerOn                       % opens the serial port (variable "com")
PerformExp(10 + order, com)    % long practice (order = 1-8)
PerformExp(order, com)         % main session (order = 1-8)
TrigerOff                      % closes the serial port
```

The data files are written to the current folder and should be moved to a participant-specific folder after each session. If the program stops unexpectedly, run `ExpClose`.

## Tasks

Each stimulus is a horizontal string of five letters (e.g., "EEEEE" or "PPEPP"). Two letter sets are used: set 1 (E, P, N, G) and set 2 (F, H, M, J). Within each set, letters are paired (E/P and N/G; F/H and M/J), and incompatible stimuli consist of a target and flankers from the same pair. Each participant performs the flanker task with one letter set and the oddball task with the other.

**Flanker task (task-relevant condition).** Participants respond to the central letter while ignoring the flankers:

| Letter (set 1 / set 2) | Key | Finger |
| --- | --- | --- |
| E / F | D | left index finger |
| P / H | K | right index finger |
| N / M | S | left middle finger |
| G / J | L | right middle finger |

Thus, the flankers of incompatible stimuli are always associated with the homologous finger of the opposite hand.

**Oddball task (task-irrelevant condition).** Participants press the B key with the index finger of their dominant hand only when the letter string is presented in red (target). Black strings (non-targets) require no response.

Each block starts when all four response keys (flanker task) or the B key (oddball task) have been pressed on the start screen. The fixation screen is then presented for 1.5 s before the first stimulus.

## Conditions

`PerformExp(conditionnum, com)`

- `conditionnum` = 1-8: main session for counterbalancing orders 1-8
- `conditionnum` = 11-18: long practice for orders 1-8 (10 + order)

Letter sets: orders 1-4 use set 1 for the flanker task and set 2 for the oddball task; orders 5-8 use the reverse assignment.

Block conditions (tens digit = task, ones digit = block type):

| Code | Task | Block type | Trials |
| --- | --- | --- | --- |
| 11 / 21 | flanker / oddball | MC (75% compatible) | 96 / 104 |
| 12 / 22 | flanker / oddball | MI (25% compatible) | 96 / 104 |
| 13 / 23 | flanker / oddball | short practice (50% compatible) | 16 / 18 |
| 19 / 29 | flanker / oddball | long practice (50% compatible) | 48 / 64 |

Block orders of the main session:

| Order | Part 1 | | Part 2 | Part 3 | | Part 4 |
| --- | --- | --- | --- | --- | --- | --- |
| 1, 5 | Flanker: MC-MI-MI-MC | short (oddball) | Oddball: MI-MC-MC-MI | Oddball: MC-MI-MI-MC | short (flanker) | Flanker: MI-MC-MC-MI |
| 2, 6 | Oddball: MC-MI-MI-MC | short (flanker) | Flanker: MI-MC-MC-MI | Flanker: MC-MI-MI-MC | short (oddball) | Oddball: MI-MC-MC-MI |
| 3, 7 | Flanker: MI-MC-MC-MI | short (oddball) | Oddball: MC-MI-MI-MC | Oddball: MI-MC-MC-MI | short (flanker) | Flanker: MC-MI-MI-MC |
| 4, 8 | Oddball: MI-MC-MC-MI | short (flanker) | Flanker: MC-MI-MI-MC | Flanker: MI-MC-MC-MI | short (oddball) | Oddball: MC-MI-MI-MC |

In the long practice, the practice for the task performed second is presented first, so that the first part of the main session immediately follows the practice for the same task (orders 1, 3, 5, and 7: oddball → flanker × 2; orders 2, 4, 6, and 8: flanker × 2 → oddball).

## Stimuli and trial sequences

Stimulus codes: color × 100 + target × 10 + flanker (color: 1 = black, 2 = red; target and flanker: 1-4 = E/F, P/H, N/M, G/J). Compatible stimuli: 11, 22, 33, 44. Incompatible stimuli: 12, 21, 34, 43. The codes correspond to the image file names (e.g., `112.JPG`).

| Block | Compatible | Incompatible | Oddball targets (red) |
| --- | --- | --- | --- |
| MC | 72 (18 per type) | 24 (6 per type) | 8 (6 compatible + 2 incompatible) |
| MI | 24 (6 per type) | 72 (18 per type) | 8 (2 compatible + 6 incompatible) |
| Long practice | 24 (6 per type) / 28 (7 per type) | 24 (6 per type) / 28 (7 per type) | 8 (1 per type) |
| Short practice | 8 (2 per type) | 8 (2 per type) | 2 (1 compatible + 1 incompatible, random) |

For the long practice, values are given for the flanker / oddball task. Targets are presented only in the oddball task. Across the four blocks of each block type in the oddball task, each stimulus serves as a target equally often (six times for each frequent stimulus and twice for each rare stimulus).

The trial sequence of each block is generated at the start of the block under the following constraints:

1. The same target letter is not presented on consecutive trials.
2. The same flanker letter is not presented on consecutive trials.
3. No more than five consecutive trials have the same compatibility.
4. The less frequent stimulus type (incompatible in MC blocks; compatible in MI blocks) is never presented on consecutive trials.
5. The first four trials of each block are of the frequent stimulus type and are not oddball targets.
6. Oddball targets are not presented on consecutive trials, and the trial following a target is of the frequent stimulus type.

Constraints 4-6 apply to the MC and MI blocks. In the practice blocks, constraints 1-3 apply, and oddball targets are not presented on consecutive trials. If the sequence cannot be completed under these constraints, it is generated again.

## Timing and triggers

- Stimulus duration: 100 ms
- Stimulus onset asynchrony (SOA): 1,700 or 1,800 ms. Each value is assigned to half of the trials in random order, where the SOA of the last trial is the interval until the end of the block. Thus, among the intervals between successive stimuli, the SOA that occurs one additional time is randomly determined for each block.
- A trigger (DTR pulse of 50 ms) is sent at the onset of every stimulus.
- Responses are recorded from stimulus onset until the onset of the next stimulus. The first key press after stimulus onset is used.

## Data files

`[block number]_[condition]_272.txt` (e.g., `01_11_272.txt`), comma-separated, one row per trial:

| Column | Content |
| --- | --- |
| 1 | Stimulus code (color × 100 + target × 10 + flanker) |
| 2 | Response (0 = no response; 1-4 = letter assigned to the pressed key in the flanker task; 5 = B key) |
| 3 | Response time (ms; NaN when no response) |
| 4 | Block condition (see Conditions) |
| 5 | Trial number within the block |
| 6 | SOA following the stimulus (s) |
| 7 | Target letter (1-4; the correct response in the flanker task) |

## License

This project is licensed under the MIT License. See `LICENSE` for details.